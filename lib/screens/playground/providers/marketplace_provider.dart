import 'dart:async';
import '../../../core/providers/api_state.dart';
import 'package:flutter/foundation.dart';
import '../../../core/apiServices/user_api.dart';
import '../marketplace.dart';
import '../player_availability.dart';

/// One instance per browse route so filters and requests cannot leak across screens.
class MarketplaceProvider extends ApiState {
  MarketplaceProvider({
    bool players = false,
    this.initialSport,
    this.initialTeam,
    int? user,
    UserApis? api,
  }) : _players = players,
       _user = user,
       _api = api ?? UserApis();
  MarketplaceProvider forRoute({
    required bool players,
    int? initialSport,
    int? initialTeam,
    int? user,
  }) => MarketplaceProvider(
    players: players,
    initialSport: initialSport,
    initialTeam: initialTeam,
    user: user,
    api: _api,
  );

  final int? initialSport;
  final int? initialTeam;
  final UserApis _api;
  late final availability = PlayerAvailability(
    () => request(() => _api.getPlayerAvailability(), (res) {
      if (res['data'] is! List) {
        throw const FormatException('Could not load availability.');
      }
      return res;
    }, fallback: 'Could not load availability.'),
    (id, value, changeRole, roleId) => request(
      () => _api.updatePlayerAvailability(
        id,
        value,
        changeRole: changeRole,
        roleId: roleId,
      ),
      (res) {
        final row = fields(res['data']);
        if (positiveId(row['sport_id']) != id || row['is_available'] != value) {
          throw const FormatException(
            'Could not confirm availability. Refresh to check.',
          );
        }
        return res;
      },
      fallback: 'Could not save availability.',
    ),
  );
  late final results = BrowseResults(_api);
  String get query => _query;
  bool get players => _players;
  Timer? get debounce => _debounce;
  List<Sport> get sports => List.unmodifiable(_sports);
  Sport? get sport => _sport;
  int? get role => _role;
  int? get user => _user;
  BrowseFilters get filters => _filters;
  Map<int, String> get teams => Map.unmodifiable(_teams);
  int? get team => _team;
  bool get gettingTeams => _gettingTeams;
  bool get loading => _loading;
  String? get loadError => _loadError;
  String? get teamError => _teamError;
  Set<(int, int)> get sending => Set.unmodifiable(_sending);
  Set<(int, int)> get invited => Set.unmodifiable(_invited);
  String _query = '';
  bool _players;
  bool _disposed = false;
  bool get mounted => !_disposed;
  void _emit() {
    if (mounted) notifyListeners();
  }

  void _change(VoidCallback update) {
    update();
    _emit();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _teamVersion++;
    super.dispose();
  }

  RowData checked(RowData res) {
    if (res['success'] != true) {
      throw FormatException(apiError(res, 'Request failed. Please retry.'));
    }
    return res;
  }

  Future<void> refreshAvailability() async {
    final pending = availability.refresh();
    _emit();
    await pending;
    _emit();
  }

  Future<void> updateAvailability(
    int id,
    bool value, {
    bool changeRole = false,
    int? roleId,
  }) async {
    final pending = availability.save(
      id,
      value,
      changeRole: changeRole,
      roleId: roleId,
    );
    _emit();
    await pending;
    _emit();
  }

  void selectTeam(int? id) {
    _team = id;
    _emit();
  }

  Future<bool> sendInvite(int player) async {
    final selected = _team;
    if (selected == null || !_teams.containsKey(selected)) return false;
    final key = (selected, player);
    if (_invited.contains(key) || !_sending.add(key)) return false;
    _emit();
    try {
      await invite(selected, player);
      if (!mounted) return false;
      _invited.add(key);

      return true;
    } finally {
      _sending.remove(key);
      _emit();
    }
  }

  final _sending = <(int, int)>{};
  final _invited = <(int, int)>{};
  Timer? _debounce;
  List<Sport> _sports = [];
  Sport? _sport;
  int? _role;
  int? _user;
  BrowseFilters _filters = noFilters;
  Map<int, String> _teams = {};
  int? _team;
  int _teamVersion = 0;
  bool _gettingTeams = false;
  bool _loading = true;
  String? _loadError;
  String? _teamError;

  void changeSport(Sport next) {
    _sport = next;
    reload(changed: true);
  }

  void changeMode(bool next) {
    _players = next;
    reload(changed: true);
  }

  void applyRole(int? next) {
    _role = next;
    resetResults();
  }

  void applyFilters(BrowseFilters next) {
    _filters = next;
    resetResults();
  }

  int _refreshToken = 0;
  Future<void> refresh() async {
    if (availability.busy) return;
    final token = ++_refreshToken;
    _debounce?.cancel();
    results.reset();
    _teamVersion++;
    _change(() {
      _loading = true;
      _loadError = null;
    });
    final settings = refreshAvailability();
    try {
      final list = await request(
        () => _api.getSports(),
        (res) => Sport.parse(res['data']),
      );
      if (!mounted || token != _refreshToken) return;
      final preferred = _sport?.id ?? initialSport;
      _sports = list;
      _sport =
          list.where((s) => s.id == preferred).firstOrNull ??
          list.where((s) => s.name.toLowerCase() == 'cricket').firstOrNull ??
          list.firstOrNull;
      if (_sport == null) _loadError = 'No sports available.';
      if (_sport?.id != preferred || _sport?.roles.containsKey(_role) != true) {
        _role = null;
      }
    } catch (e) {
      if (token == _refreshToken) _loadError = message(e);
    } finally {
      if (mounted && token == _refreshToken) {
        _change(() => _loading = false);
        if (_loadError == null) reload();
      }
    }
    await settings;
    if (mounted) _emit();
  }

  String message(Object e) => e is FormatException
      ? e.message
      : 'Could not complete request. Please retry.';
  void reload({bool changed = false}) {
    if (changed) {
      _role = null;
      _team = null;
      _query = '';
      _filters = (city: '', origin: _filters.origin, radius: _filters.radius);
    }
    _teamVersion++;
    if (_players) loadTeams();
    resetResults();
  }

  Future<void> loadTeams() async {
    final version = ++_teamVersion;
    final id = _sport?.id;
    if (id == null) return;
    final previous = _team ?? initialTeam;
    _change(() {
      _gettingTeams = true;
      _teamError = null;
      _teams = {};
      _team = null;
    });
    try {
      if (_user == null) {
        final profile = await request(() => _api.getProfile(), checked);
        if (!mounted || version != _teamVersion) return;
        _user = profileUserId(fields(profile['data']));
      }
      final owned = await ownedTeams(id, _user);
      if (!mounted || version != _teamVersion) return;
      _teams = owned;
      _team = owned.containsKey(previous)
          ? previous
          : owned.length == 1
          ? owned.keys.first
          : null;
    } catch (e) {
      if (mounted && version == _teamVersion) _teamError = message(e);
    } finally {
      if (mounted && version == _teamVersion) {
        _change(() => _gettingTeams = false);
      }
    }
  }

  void searchByName(String text) {
    _query = text;
    resetResults(delay: true);
  }

  void resetResults({bool delay = false}) {
    _debounce?.cancel();
    _change(results.reset);
    if (delay) {
      _debounce = Timer(const Duration(milliseconds: 350), fetch);
    } else {
      fetch();
    }
  }

  Future<void> fetch() async {
    if (!mounted ||
        _loading ||
        _sport == null ||
        results.loading ||
        !results.more ||
        _debounce?.isActive == true) {
      return;
    }
    final future = results.fetch(
      sport: _sport!.id,
      players: _players,
      role: _role,
      name: _query,
      city: _filters.city,
      origin: _filters.origin,
      radius: _filters.radius,
      self: _user,
    );
    _emit();
    await future;
    if (mounted) _emit();
  }

  Future<Map<int, String>> ownedTeams(int sport, int? user) async {
    final teams = <int, String>{};
    int page = 1;
    final version = _teamVersion;
    while (mounted && version == _teamVersion) {
      final res = await request(
        () => _api.getMyTeams(page, 20, role: 'CAPTAIN', sportId: sport),
        checked,
      );
      final list = rows(res['data']);
      for (final team in list) {
        final id = positiveId(team['id']);
        if (id != null && canInvite(team, sport, user)) {
          teams[id] = label(team['team_name'] ?? team['name']) ?? 'Team #$id';
        }
      }
      if (page >= (positiveId(fields(res['meta'])['last_page']) ?? 1)) {
        break;
      }
      page++;
    }
    return teams;
  }

  Future<void> invite(int team, int user) async {
    final res = await request(
      () => _api.inviteTeamPlayer(team, {'user_id': user}),
      checked,
    );
    if (res['httpStatus'] != 201) {
      throw const FormatException('Invitation was not confirmed.');
    }
  }
}

class BrowseResults {
  BrowseResults([UserApis? api]) : _api = api ?? UserApis();
  final UserApis _api;
  final _items = <RowData>[];
  List<RowData> get items => List.unmodifiable(_items);
  int get currentPage => _page;
  int _lastPage = 1;
  int get lastPage => _lastPage;
  bool get hasMore => more;
  bool get isFetchingMore => loading && _page > 0;
  int _version = 0;
  int _page = 0;
  bool more = true;
  bool loading = false;
  String? error;

  void reset() {
    _version++;
    _items.clear();
    _lastPage = 1;
    _page = 0;
    more = true;
    loading = false;
    error = null;
  }

  Future<void> fetch({
    required int sport,
    required bool players,
    int? role,
    String name = '',
    String city = '',
    Origin? origin,
    double? radius,
    int? self,
  }) async {
    if (loading || !more) return;
    final version = _version;
    loading = true;
    error = null;
    final body = {
      'sport_id': sport,
      'page': _page + 1,
      'per_page': 20,
      if (players && role != null) 'sport_player_role_id': role,
      if (players && name.trim().isNotEmpty) 'search': name.trim(),
      if (players && city.trim().isNotEmpty) 'city': city.trim(),
      if (origin != null) ...{
        'latitude': origin.latitude,
        'longitude': origin.longitude,
        if (radius != null) 'radius_km': radius,
      },
    };
    try {
      final response = players
          ? await _api.searchPlayers(body)
          : await _api.getAvailableTeams(body);
      if (version != _version) return;
      if (response['error'] != null || response['success'] != true) {
        throw FormatException(apiError(response, 'Could not load results.'));
      }
      final data = response['data'];
      final list = rows(players ? fields(data)['players'] : data);
      final meta = fields(
        players ? fields(data)['pagination'] : response['meta'],
      );
      final key = players ? 'user_id' : 'id';
      final seen = items.map((item) => positiveId(item[key])).toSet();
      for (final item in list) {
        final id = positiveId(item[key]);
        final itemSport = positiveId(
          item['sport_id'] ?? fields(item['sport'])['id'],
        );
        if (id == null ||
            (itemSport != null && itemSport != sport) ||
            (players && (item['is_available'] != true || id == self)) ||
            !seen.add(id)) {
          continue;
        }
        _items.add(item);
      }
      _page++;
      _lastPage =
          positiveId(meta['last_page']) ??
          (label(meta['next_page_url']) != null ? _page + 1 : _page);
      more = _page < _lastPage;
    } on FormatException catch (e) {
      if (version == _version) error = e.message;
    } catch (_) {
      if (version == _version) error = 'Could not load results.';
    } finally {
      if (version == _version) loading = false;
    }
  }
}
