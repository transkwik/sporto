import '../../../core/providers/api_state.dart';
import 'package:flutter/material.dart';
import '../../playground/providers/marketplace_provider.dart'
    show BrowseResults;
import '../../playground/marketplace.dart' show Origin;
import 'package:sporto/core/apiServices/user_api.dart';
import 'package:sporto/core/apiServices/api_constants.dart';
import 'package:sporto/models/team_invitation.dart';

class HomeProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<dynamic> _sportsList = [];
  List<dynamic> get sportsList => _sportsList;

  bool _isFetchingSports = false;
  bool get isFetchingSports => _isFetchingSports;

  List<dynamic> _tournamentsList = [];
  List<dynamic> get tournamentsList => _tournamentsList;

  int _currentTournamentPage = 1;
  int _lastTournamentPage = 1;
  int _tournamentRequest = 0;
  bool _isFetchingMoreTournaments = false;
  bool get isFetchingMoreTournaments => _isFetchingMoreTournaments;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setFetchingMoreTournaments(bool value) {
    _isFetchingMoreTournaments = value;
    notifyListeners();
  }

  String? _successMessage;
  String? get successMessage => _successMessage;
  void clearMessages() {
    _successMessage = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchSports() async {
    if (_sportsList.isNotEmpty || _isFetchingSports) return; // Cache it

    _setLoading(true);
    _isFetchingSports = true;
    notifyListeners();
    clearMessages();

    try {
      final response = await UserApis().getSports();

      if (response != null && response['error'] != null) {
        _errorMessage = response['error'];
      } else if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is! List) {
          _errorMessage = 'Sports unavailable.';
          return;
        }
        _sportsList = data
            .whereType<Envelope>()
            .where(
              (row) =>
                  (int.tryParse('${row['id']}') ?? 0) > 0 &&
                  cleanText(row['name']) != null &&
                  row['is_active'] != false &&
                  row['is_active'] != 0,
            )
            .toList();
        _successMessage = cleanText(response['message']);
      } else {
        _errorMessage = responseError(response, 'Failed to fetch sports.');
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: $e';
    } finally {
      _isFetchingSports = false;
      notifyListeners();
      _setLoading(false);
    }
  }

  String? _selectedSportId;
  String? get selectedSportId => _selectedSportId;

  void setSelectedSportId(String? id) {
    _selectedSportId = id;
    notifyListeners();
  }

  Future<void> fetchTournaments({
    bool isRefresh = false,
    double? lat,
    double? lng,
    String? sportId,
    String search = '',
  }) async {
    if (sportId != null) {
      _selectedSportId = sportId;
    }

    if (isRefresh) {
      _tournamentRequest++;
      _currentTournamentPage = 1;
      _lastTournamentPage = 1;
      _isFetchingMoreTournaments = false;
      _tournamentsList.clear();
      _setLoading(true);
    } else {
      if (_currentTournamentPage > _lastTournamentPage ||
          _isFetchingMoreTournaments) {
        return;
      }
      _setFetchingMoreTournaments(true);
    }

    clearMessages();
    final request = _tournamentRequest;
    final page = _currentTournamentPage;

    try {
      final params = {
        'page': page,
        'per_page': 15,
        'search': search.trim(),
        'sport_id': _selectedSportId ?? '',
        'latitude': ENABLE_LOCATION_API_PARAMS ? (lat ?? '') : '',
        'longitude': ENABLE_LOCATION_API_PARAMS ? (lng ?? '') : '',
      };

      final response = await UserApis().getTournaments(params);
      if (request != _tournamentRequest) return;

      if (response != null && response['error'] != null) {
        _errorMessage = response['error'];
      } else if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null) {
          List<dynamic> newData = [];
          if (data is List) {
            newData = data;
          } else if (data is Map && data.containsKey('data')) {
            newData = data['data'] ?? [];
            _lastTournamentPage = data['last_page'] ?? 1;
          }
          if (isRefresh) {
            _tournamentsList = newData;
          } else {
            _tournamentsList.addAll(newData);
          }
          _currentTournamentPage = page + 1;
        }
      } else {
        _errorMessage = response?['message'] ?? 'Failed to fetch tournaments.';
      }
    } catch (e) {
      if (request == _tournamentRequest) {
        _errorMessage = 'An error occurred: $e';
      }
    } finally {
      if (request == _tournamentRequest) {
        if (isRefresh) {
          _setLoading(false);
        } else {
          _setFetchingMoreTournaments(false);
        }
      }
    }
  }

  // --- Tournament Details ---
  bool _isFetchingDetail = false;
  bool get isFetchingDetail => _isFetchingDetail;

  Map<String, dynamic>? _tournamentDetail;
  Map<String, dynamic>? get tournamentDetail => _tournamentDetail;

  void _setFetchingDetail(bool value) {
    _isFetchingDetail = value;
    notifyListeners();
  }

  Future<void> fetchTournamentDetail(int id) async {
    _setFetchingDetail(true);
    clearMessages();
    _tournamentDetail = null;

    try {
      final response = await UserApis().getTournamentDetail(id);

      if (response != null && response['error'] != null) {
        _errorMessage = response['error'];
      } else if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null) {
          _tournamentDetail = data is Map && data['tournament'] is Map
              ? Map<String, dynamic>.from(data['tournament'] as Map)
              : data is Map
              ? Map<String, dynamic>.from(data)
              : null;
        }
      } else {
        _errorMessage =
            response?['message'] ?? 'Failed to fetch tournament details.';
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
    } finally {
      _setFetchingDetail(false);
    }
  }

  // --- Teams ---
  bool _isFetchingTeams = false;
  bool get isFetchingTeams => _isFetchingTeams;

  List<Map<String, dynamic>> _teamsList = [];
  List<Map<String, dynamic>> get teamsList => _teamsList;

  void _setFetchingTeams(bool value) {
    _isFetchingTeams = value;
    notifyListeners();
  }

  Future<void> fetchTeams() async {
    _setFetchingTeams(true);
    clearMessages();
    _teamsList = [];

    try {
      final response = await UserApis().getTeams();

      if (response != null && response['error'] != null) {
        _errorMessage = response['error'];
      } else if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null) {
          List<dynamic> newData = [];
          if (data is List) {
            newData = data;
          } else if (data is Map) {
            newData = data['items'] ?? data['data'] ?? [];
          }
          _teamsList = newData.map((e) => e as Map<String, dynamic>).toList();
        }
      } else {
        _errorMessage = response?['message'] ?? 'Failed to fetch teams.';
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
    } finally {
      _setFetchingTeams(false);
    }
  }

  bool _isCreatingTeam = false;
  bool get isCreatingTeam => _isCreatingTeam;

  Future<Map<String, dynamic>?> createTeam(Map<String, dynamic> params) async {
    _isCreatingTeam = true;
    notifyListeners();
    clearMessages();

    try {
      final response = await UserApis().createTeam(params);

      if (response != null && response['success'] == true) {
        // Automatically fetch the latest teams after creation
        await fetchTeams();
        return response;
      } else {
        _errorMessage = response?['message'] ?? 'Failed to create team.';
        return null;
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
      return null;
    } finally {
      _isCreatingTeam = false;
      notifyListeners();
    }
  }

  bool _isUpdatingTeam = false;
  bool get isUpdatingTeam => _isUpdatingTeam;

  Future<bool> updateTeam(int id, Map<String, dynamic> params) async {
    _isUpdatingTeam = true;
    notifyListeners();
    clearMessages();

    try {
      final response = await UserApis().updateTeam(id, params);
      if (response != null && response['success'] == true) {
        await fetchTeams();
        return true;
      } else {
        _errorMessage = response?['message'] ?? 'Failed to update team.';
        return false;
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
      return false;
    } finally {
      _isUpdatingTeam = false;
      notifyListeners();
    }
  }

  bool _isDeletingTeam = false;
  bool get isDeletingTeam => _isDeletingTeam;

  Future<bool> deleteTeam(int id) async {
    _isDeletingTeam = true;
    notifyListeners();
    clearMessages();

    try {
      final response = await UserApis().deleteTeam(id);
      if (response != null && response['success'] == true) {
        await fetchTeams();
        return true;
      } else {
        _errorMessage = response?['message'] ?? 'Failed to delete team.';
        return false;
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
      return false;
    } finally {
      _isDeletingTeam = false;
      notifyListeners();
    }
  }

  // --- Available Teams (Playground) ---
  String? _availableTeamsError;
  String? get availableTeamsError => _availableTeamsError;
  int _browseVersion = 0;
  bool _isFetchingAvailableTeams = false;
  bool get isFetchingAvailableTeams => _isFetchingAvailableTeams;

  List<Map<String, dynamic>> _availableTeamsList = [];
  List<Map<String, dynamic>> get availableTeamsList => _availableTeamsList;

  void _setFetchingAvailableTeams(bool value) {
    _isFetchingAvailableTeams = value;
    notifyListeners();
  }

  int _currentAvailableTeamsPage = 1;
  int _lastAvailableTeamsPage = 1;
  bool _isFetchingMoreAvailableTeams = false;
  bool get isFetchingMoreAvailableTeams => _isFetchingMoreAvailableTeams;

  void _setFetchingMoreAvailableTeams(bool value) {
    _isFetchingMoreAvailableTeams = value;
    notifyListeners();
  }

  Future<void> fetchAvailableTeams({
    bool isRefresh = false,
    int? sportId,
    double? latitude,
    double? longitude,
  }) async {
    if (isRefresh) {
      _browseVersion++;
      _isFetchingMoreAvailableTeams = false;
      _currentAvailableTeamsPage = 1;
      _setFetchingAvailableTeams(true);
      _availableTeamsList = [];
    } else {
      if (_currentAvailableTeamsPage > _lastAvailableTeamsPage ||
          _isFetchingMoreAvailableTeams) {
        return;
      }
      _setFetchingMoreAvailableTeams(true);
    }
    _availableTeamsError = null;
    final version = _browseVersion;
    clearMessages();

    try {
      final params = <String, dynamic>{
        'page': _currentAvailableTeamsPage,
        'per_page': 20,
      };

      if (sportId != null) params['sport_id'] = sportId;
      if (latitude != null && longitude != null) {
        params.addAll({'latitude': latitude, 'longitude': longitude});
      }

      final response = await UserApis().getAvailableTeams(params);
      if (version != _browseVersion) return;
      final data = response['data'];
      final list = data is Map ? data['data'] : data;
      if (response['error'] != null ||
          response['success'] != true ||
          list is! List) {
        _availableTeamsError = response['success'] != true
            ? responseError(response, 'Could not load teams.')
            : 'Could not load teams.';
        return;
      }
      final meta = response['meta'] ?? data;
      _lastAvailableTeamsPage = meta is Map
          ? int.tryParse('${meta['last_page']}') ?? 1
          : 1;
      final seen = _availableTeamsList.map((row) => row['id']).toSet();
      for (final row in list.whereType<Envelope>()) {
        final id = int.tryParse('${row['id']}');
        if (id != null && id > 0 && seen.add(id)) {
          _availableTeamsList.add({...row, 'id': id});
        }
      }
      _currentAvailableTeamsPage++;
    } catch (_) {
      if (version == _browseVersion) {
        _availableTeamsError = 'Could not load teams.';
      }
    } finally {
      if (version == _browseVersion && isRefresh) {
        _setFetchingAvailableTeams(false);
      } else if (version == _browseVersion) {
        _setFetchingMoreAvailableTeams(false);
      }
    }
  }

  // Track which teams the user has requested to join in this session
  final Set<int> _requestedTeamIds = {};

  bool hasRequestedToJoin(int teamId) {
    return _requestedTeamIds.contains(teamId);
  }

  Future<Map<String, dynamic>?> joinTeamRequest(int teamId) async {
    if (teamId <= 0 || !_joining.add(teamId)) return null;
    try {
      final response = await _teamRequest(
        () => UserApis().joinTeamRequest(teamId),
        created: true,
      );
      if (response['success'] == true) {
        _requestedTeamIds.add(teamId);
        notifyListeners();
      }
      return response;
    } finally {
      _joining.remove(teamId);
    }
  }

  final _joining = <int>{};

  // --- My Teams ---
  ApiPage<Envelope> teamResults() => ApiPage(
    notifyListeners,
    (page) async {
      final response = await teamsPage(page, 20);
      if (response['success'] != true) {
        throw FormatException(responseError(response, 'Could not load teams.'));
      }
      final meta = response['meta'];
      return {if (meta is Envelope) ...meta, 'data': response['data']};
    },
    (row) {
      final id = int.tryParse('${row['id']}');
      if (id == null || id <= 0) return null;
      return {
        ...row,
        'id': id,
        for (final key in [
          'sport',
          'completion',
          'players',
          'members',
          'captain',
        ])
          if (row[key] != null && row[key] is! Envelope) key: null,
      };
    },
    (row) => row['id'],
  );
  late final _teamResults = teamResults();
  bool get isFetchingMyTeams => _teamResults.isLoading;
  bool get isFetchingMoreMyTeams => _teamResults.isFetchingMore;
  List<Envelope> get myTeamsList => _teamResults.items;
  bool get hasMoreMyTeams => _teamResults.hasMore;
  String? get myTeamsError => _teamResults.error;
  Future<void> fetchMyTeams({bool isRefresh = false}) =>
      _teamResults.fetch(isRefresh: isRefresh);

  // --- Live Matches ---
  bool _isFetchingLiveMatches = false;
  bool get isFetchingLiveMatches => _isFetchingLiveMatches;

  List<Map<String, dynamic>> _liveMatchesList = [];
  List<Map<String, dynamic>> get liveMatchesList => _liveMatchesList;

  int _currentLiveMatchesPage = 1;
  int _lastLiveMatchesPage = 1;
  bool _isFetchingMoreLiveMatches = false;
  bool get isFetchingMoreLiveMatches => _isFetchingMoreLiveMatches;

  void _setFetchingLiveMatches(bool value) {
    _isFetchingLiveMatches = value;
    notifyListeners();
  }

  void _setFetchingMoreLiveMatches(bool value) {
    _isFetchingMoreLiveMatches = value;
    notifyListeners();
  }

  int _liveRequest = 0;
  int _upcomingRequest = 0;
  int _completedRequest = 0;
  int _liveTotal = 0;
  int _upcomingTotal = 0;
  int _completedTotal = 0;
  int get liveMatchesTotal => _liveTotal;
  int get upcomingMatchesTotal => _upcomingTotal;
  int get completedMatchesTotal => _completedTotal;

  int? _sportId(dynamic value) => int.tryParse(value?.toString() ?? '');
  int _number(dynamic value, int fallback) =>
      int.tryParse(value?.toString() ?? '') ?? fallback;

  List<Map<String, dynamic>> _matchItems(dynamic data) {
    if (data is! Map || data['items'] is! List) return [];
    return [
      for (final item in data['items'])
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  void _mergeMatches(
    List<Map<String, dynamic>> target,
    List<Map<String, dynamic>> incoming,
  ) {
    final ids = target.map((m) => m['id']?.toString()).toSet();
    for (final item in incoming) {
      if (ids.add(item['id']?.toString())) target.add(item);
    }
  }

  Future<void> fetchLiveMatches(
    dynamic sportId, {
    bool isRefresh = false,
    String search = '',
  }) async {
    if (isRefresh) {
      _liveRequest++;
      _currentLiveMatchesPage = 1;
      _lastLiveMatchesPage = 1;
      _liveMatchesList = [];
      _liveTotal = 0;
      _isFetchingMoreLiveMatches = false;
      _errorMessage = null;
      _setFetchingLiveMatches(true);
    } else {
      if (_currentLiveMatchesPage > _lastLiveMatchesPage ||
          _isFetchingMoreLiveMatches ||
          _isFetchingLiveMatches) {
        return;
      }
      _setFetchingMoreLiveMatches(true);
    }
    final request = _liveRequest;
    final page = _currentLiveMatchesPage;
    try {
      final response = await UserApis().getMatchList(
        endpoint: 'matches/live',
        sportId: _sportId(sportId),
        search: search,
        page: page,
        perPage: 20,
      );
      if (request != _liveRequest) return;
      if (response is Map &&
          response['success'] == true &&
          response['data'] is Map) {
        final data = response['data'] as Map;
        _mergeMatches(_liveMatchesList, _matchItems(data));
        _liveTotal = _number(data['total'], _liveMatchesList.length);
        _lastLiveMatchesPage = _number(data['last_page'], page);
        _currentLiveMatchesPage = page + 1;
      } else {
        _errorMessage = response is Map
            ? (response['message'] ?? response['error'])?.toString()
            : 'Could not load live matches.';
      }
    } catch (_) {
      if (request == _liveRequest) {
        _errorMessage = 'Could not load live matches.';
      }
    } finally {
      if (request == _liveRequest) {
        if (isRefresh) {
          _setFetchingLiveMatches(false);
        } else {
          _setFetchingMoreLiveMatches(false);
        }
      }
    }
  }

  // --- Upcoming Matches ---
  bool _isFetchingUpcomingMatches = false;
  bool get isFetchingUpcomingMatches => _isFetchingUpcomingMatches;
  List<Map<String, dynamic>> _upcomingMatchesList = [];
  List<Map<String, dynamic>> get upcomingMatchesList => _upcomingMatchesList;
  int _currentUpcomingMatchesPage = 1;
  int _lastUpcomingMatchesPage = 1;
  bool _isFetchingMoreUpcomingMatches = false;
  bool get isFetchingMoreUpcomingMatches => _isFetchingMoreUpcomingMatches;
  void _setFetchingUpcomingMatches(bool value) {
    _isFetchingUpcomingMatches = value;
    notifyListeners();
  }

  void _setFetchingMoreUpcomingMatches(bool value) {
    _isFetchingMoreUpcomingMatches = value;
    notifyListeners();
  }

  Future<void> fetchUpcomingMatches(
    dynamic sportId, {
    bool isRefresh = false,
    String search = '',
  }) async {
    if (isRefresh) {
      _upcomingRequest++;
      _currentUpcomingMatchesPage = 1;
      _lastUpcomingMatchesPage = 1;
      _upcomingMatchesList = [];
      _upcomingTotal = 0;
      _isFetchingMoreUpcomingMatches = false;
      _errorMessage = null;
      _setFetchingUpcomingMatches(true);
    } else {
      if (_currentUpcomingMatchesPage > _lastUpcomingMatchesPage ||
          _isFetchingMoreUpcomingMatches ||
          _isFetchingUpcomingMatches) {
        return;
      }
      _setFetchingMoreUpcomingMatches(true);
    }
    final request = _upcomingRequest;
    final page = _currentUpcomingMatchesPage;
    try {
      final response = await UserApis().getMatchList(
        endpoint: 'matches/upcoming',
        sportId: _sportId(sportId),
        search: search,
        page: page,
        perPage: 20,
      );
      if (request != _upcomingRequest) return;
      if (response is Map &&
          response['success'] == true &&
          response['data'] is Map) {
        final data = response['data'] as Map;
        _mergeMatches(_upcomingMatchesList, _matchItems(data));
        _upcomingTotal = _number(data['total'], _upcomingMatchesList.length);
        _lastUpcomingMatchesPage = _number(data['last_page'], page);
        _currentUpcomingMatchesPage = page + 1;
      } else {
        _errorMessage = response is Map
            ? (response['message'] ?? response['error'])?.toString()
            : 'Could not load upcoming matches.';
      }
    } catch (_) {
      if (request == _upcomingRequest) {
        _errorMessage = 'Could not load upcoming matches.';
      }
    } finally {
      if (request == _upcomingRequest) {
        if (isRefresh) {
          _setFetchingUpcomingMatches(false);
        } else {
          _setFetchingMoreUpcomingMatches(false);
        }
      }
    }
  }

  // --- Completed Matches ---
  bool _isFetchingAllMatches = false;
  bool get isFetchingAllMatches => _isFetchingAllMatches;
  List<Map<String, dynamic>> _allMatchesList = [];
  List<Map<String, dynamic>> get allMatchesList => _allMatchesList;
  int _currentAllMatchesPage = 1;
  int _lastAllMatchesPage = 1;
  bool _isFetchingMoreAllMatches = false;
  bool get isFetchingMoreAllMatches => _isFetchingMoreAllMatches;
  void _setFetchingAllMatches(bool value) {
    _isFetchingAllMatches = value;
    notifyListeners();
  }

  void _setFetchingMoreAllMatches(bool value) {
    _isFetchingMoreAllMatches = value;
    notifyListeners();
  }

  Future<void> fetchAllMatches(
    dynamic sportId, {
    bool isRefresh = false,
    String search = '',
  }) async {
    if (isRefresh) {
      _completedRequest++;
      _currentAllMatchesPage = 1;
      _lastAllMatchesPage = 1;
      _allMatchesList = [];
      _completedTotal = 0;
      _isFetchingMoreAllMatches = false;
      _errorMessage = null;
      _setFetchingAllMatches(true);
    } else {
      if (_currentAllMatchesPage > _lastAllMatchesPage ||
          _isFetchingMoreAllMatches ||
          _isFetchingAllMatches) {
        return;
      }
      _setFetchingMoreAllMatches(true);
    }
    final request = _completedRequest;
    final page = _currentAllMatchesPage;
    try {
      final response = await UserApis().getMatchList(
        status: 3,
        sportId: _sportId(sportId),
        search: search,
        page: page,
        perPage: 20,
      );
      if (request != _completedRequest) return;
      if (response is Map &&
          response['success'] == true &&
          response['data'] is Map) {
        final data = response['data'] as Map;
        _mergeMatches(_allMatchesList, _matchItems(data));
        _completedTotal = _number(data['total'], _allMatchesList.length);
        _lastAllMatchesPage = _number(data['last_page'], page);
        _currentAllMatchesPage = page + 1;
      } else {
        _errorMessage = response is Map
            ? (response['message'] ?? response['error'])?.toString()
            : 'Could not load completed matches.';
      }
    } catch (_) {
      if (request == _completedRequest) {
        _errorMessage = 'Could not load completed matches.';
      }
    } finally {
      if (request == _completedRequest) {
        if (isRefresh) {
          _setFetchingAllMatches(false);
        } else {
          _setFetchingMoreAllMatches(false);
        }
      }
    }
  }

  Future<Map<String, dynamic>?> fetchLiveScore(int matchId) async {
    try {
      final response = await UserApis().getLiveScore(matchId);
      if (response != null && response['success'] == true) {
        return response; // Return the full response so we can use response['data']
      }
    } catch (_) {
      _errorMessage = 'Could not load data. Please retry.';
    }
    return null;
  }

  // --- Invitations ---
  bool _isFetchingInvitations = false;
  bool get isFetchingInvitations => _isFetchingInvitations;

  bool _isFetchingMoreInvitations = false;
  bool get isFetchingMoreInvitations => _isFetchingMoreInvitations;

  int _pendingInvitationsCount = 0;
  int get pendingInvitationsCount => _pendingInvitationsCount;
  final playerPreview = BrowseResults();

  Future<void> refreshPlayerPreview(int? sportId, Origin? origin) async {
    playerPreview.reset();
    if (sportId == null) {
      notifyListeners();
      return;
    }
    final request = playerPreview.fetch(
      sport: sportId,
      players: true,
      origin: origin,
    );
    notifyListeners();
    await request;
    notifyListeners();
  }

  int _teamToken = 0, _teamPending = 0;
  Future<Envelope> _teamRequest(
    Future<dynamic> Function() send, {
    bool created = false,
  }) async {
    final token = ++_teamToken;
    _teamPending++;
    clearMessages();
    _setLoading(true);
    try {
      final response = await send();
      if (response is Map && response['error'] != null) {
        if (token == _teamToken) {
          _errorMessage = responseError(response, 'Request failed.');
        }
      } else if (response is Envelope &&
          response['success'] == true &&
          (!created || response['httpStatus'] == 201)) {
        if (token == _teamToken) {
          _successMessage = cleanText(response['message']);
        }
        return response;
      } else if (token == _teamToken) {
        _errorMessage = responseError(response, 'Request failed.');
      }
      return {
        'success': false,
        'message': responseError(response, 'Request failed.'),
        if (response is Map) ...{
          'errors': response['errors'],
          'httpStatus': response['httpStatus'],
        },
      };
    } catch (_) {
      const message = 'An unexpected error occurred. Please retry.';
      if (token == _teamToken) _errorMessage = message;
      return {'success': false, 'message': message};
    } finally {
      _setLoading(--_teamPending > 0);
    }
  }

  Future<dynamic> getProfile() => _teamRequest(() => UserApis().getProfile());
  Future<dynamic> teamsPage(int page, int perPage) =>
      _teamRequest(() => UserApis().getMyTeams(page, perPage));
  Future<dynamic> inviteTeamPlayer(int id, Map<String, dynamic> body) =>
      _teamRequest(() => UserApis().inviteTeamPlayer(id, body), created: true);
  Future<dynamic> getTeamDetails(int id) =>
      _teamRequest(() => UserApis().getMyTeamDetails(id));
  Future<dynamic> teamRoster(int id) =>
      _teamRequest(() => UserApis().getTeamDetails(id));
  Future<dynamic> teamPlayers(int id) =>
      _teamRequest(() => UserApis().getTeamPlayers(id));
  Future<dynamic> removeTeamPlayer(int id, int player) =>
      _teamRequest(() => UserApis().removeTeamPlayer(id, player));
  Future<dynamic> inviteTeamPlayersList(int id, List<dynamic> body) =>
      _teamRequest(() => UserApis().inviteTeamPlayersList(id, body));
  Future<dynamic> uploadTeamLogo(String path) =>
      _teamRequest(() => UserApis().uploadProfileImage(path));
  Future<dynamic> teamSports() => _teamRequest(() => UserApis().getSports());
  Future<dynamic> invitationPage(int page, int perPage, String search) =>
      UserApis().getInvitations(page, perPage, search);

  int _inboxVersion = 0;
  ApiPage<TeamInvitation> invitationResults(String Function() search) =>
      ApiPage(
        notifyListeners,
        (page) async {
          final query = search().trim();
          final version = query.isEmpty ? ++_inboxVersion : _inboxVersion;
          final response = await _teamRequest(
            () => invitationPage(page, 10, query),
          );
          if (response['success'] != true) {
            throw FormatException(
              responseError(response, 'Could not load invitations.'),
            );
          }
          final meta = response['meta'];
          final data = response['data'];
          final total = int.tryParse(
            '${(meta is Map ? meta['total'] : null) ?? response['total']}',
          );
          if (query.isEmpty && version == _inboxVersion && data is List) {
            if (total != null && total >= 0) {
              _pendingInvitationsCount = total;
            } else if (page == 1) {
              _pendingInvitationsCount = data
                  .whereType<Envelope>()
                  .where((e) => (int.tryParse('${e['id']}') ?? 0) > 0)
                  .length;
            }
          }
          return {
            if (meta is Envelope) ...meta,
            if (total != null && total >= 0) 'total': total,
            'data': data,
          };
        },
        (row) {
          final item = TeamInvitation.fromJson(row);
          return item.id > 0 ? item : null;
        },
        (invite) => invite.id,
      );

  Future<dynamic> respondToJoinRequest(int id, bool accept) async {
    if (id <= 0) return {'success': false, 'message': 'Invalid request.'};
    return _teamRequest(
      () => accept
          ? UserApis().acceptCaptainJoinRequest(id)
          : UserApis().rejectCaptainJoinRequest(id),
    );
  }

  int _pendingJoinRequestCount = 0;
  int get pendingJoinRequestCount => _pendingJoinRequestCount;
  int get attentionCount => _pendingInvitationsCount + _pendingJoinRequestCount;
  late final _requests = ApiPage<Envelope>(
    notifyListeners,
    (page) async {
      final response = await _teamRequest(
        () => UserApis().getCaptainJoinRequests(page: page == 1 ? null : page),
      );
      if (response['success'] != true) {
        throw FormatException(
          responseError(response, 'Could not load requests.'),
        );
      }
      final data = response['data'];
      final nested = data is Envelope ? data : <String, dynamic>{};
      final list = data is List ? data : nested['data'] ?? nested['requests'];
      final meta = {
        for (final source in [
          response,
          nested,
          response['meta'],
          nested['meta'],
          nested['pagination'],
        ])
          if (source is Envelope)
            for (final key in [
              'current_page',
              'last_page',
              'total',
              'next_page_url',
            ])
              if (source[key] != null) key: source[key],
      };
      return {...meta, 'data': list};
    },
    (row) {
      if ((int.tryParse('${row['id']}') ?? 0) <= 0) return null;
      return {
        ...row,
        'team': row['team'] is Envelope ? row['team'] : null,
        'user': row['user'] is Envelope
            ? {
                ...row['user'] as Envelope,
                'profile': row['user']['profile'] is Envelope
                    ? row['user']['profile']
                    : null,
              }
            : null,
      };
    },
    (row) => row['id'].toString(),
  );
  bool get captainLoading => _requests.isLoading;
  bool get captainLoadingMore => _requests.isFetchingMore;
  bool get captainHasMore => _requests.loaded && _requests.hasMore;
  String? get captainError => _requests.error;
  List<Envelope> get captainRequests => _requests.items;
  Future<void> fetchCaptainJoinRequests({bool isRefresh = true}) async {
    await _requests.fetch(isRefresh: isRefresh);
    if (_requests.error == null && !_requests.loading) {
      _pendingJoinRequestCount = _requests.total ?? _requests.items.length;
      notifyListeners();
    }
  }

  List<TeamInvitation> _invitations = [];
  List<TeamInvitation> get invitations => _invitations;

  int _currentInvitationsPage = 1;
  int _lastInvitationsPage = 1;

  void _setFetchingInvitations(bool value) {
    _isFetchingInvitations = value;
    notifyListeners();
  }

  void _setFetchingMoreInvitations(bool value) {
    _isFetchingMoreInvitations = value;
    notifyListeners();
  }

  Future<void> fetchInvitations({
    bool isRefresh = false,
    String search = '',
    int perPage = 20,
  }) async {
    if (isRefresh) {
      _currentInvitationsPage = 1;
      _setFetchingInvitations(true);
    } else {
      if (_currentInvitationsPage > _lastInvitationsPage ||
          _isFetchingMoreInvitations) {
        return;
      }
      _setFetchingMoreInvitations(true);
    }

    final version = ++_inboxVersion;
    try {
      final response = await invitationPage(
        _currentInvitationsPage,
        perPage,
        search,
      );
      if (version != _inboxVersion) return;
      if (response != null && response['success'] == true) {
        final data = response['data'];
        List<TeamInvitation> mapped = [];
        if (data is List) {
          mapped = data
              .whereType<Envelope>()
              .map(TeamInvitation.fromJson)
              .where((item) => item.id > 0)
              .toList();
        }

        final meta = response['meta'];
        if (meta is Map) {
          _lastInvitationsPage = int.tryParse('${meta['last_page']}') ?? 1;
          if (meta['total'] != null) {
            _pendingInvitationsCount =
                int.tryParse('${meta['total']}') ?? mapped.length;
          } else if (isRefresh) {
            _pendingInvitationsCount = mapped.length;
          }
        } else if (response['total'] != null) {
          _pendingInvitationsCount =
              int.tryParse('${response['total']}') ?? mapped.length;
        } else if (isRefresh) {
          _pendingInvitationsCount = mapped.length;
        }

        if (isRefresh) {
          _invitations = mapped;
        } else {
          _invitations.addAll(mapped);
        }
        _currentInvitationsPage++;
      }
    } catch (_) {
      _errorMessage = 'Could not load data. Please retry.';
    } finally {
      if (isRefresh) {
        _setFetchingInvitations(false);
      } else {
        _setFetchingMoreInvitations(false);
      }
    }
  }

  Future<Map<String, dynamic>?> acceptInvitation(int id) async {
    try {
      final response = await _teamRequest(
        () => UserApis().acceptInvitation(id),
      );
      if (response['success'] == true) {
        _inboxVersion++;
        _invitations.removeWhere((item) => item.id == id);
        if (_pendingInvitationsCount > 0) {
          _pendingInvitationsCount--;
        }
        notifyListeners();
      }
      return response;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> rejectInvitation(int id) async {
    try {
      final response = await _teamRequest(
        () => UserApis().rejectInvitation(id),
      );
      if (response['success'] == true) {
        _inboxVersion++;
        _invitations.removeWhere((item) => item.id == id);
        if (_pendingInvitationsCount > 0) {
          _pendingInvitationsCount--;
        }
        notifyListeners();
      }
      return response;
    } catch (e) {
      return null;
    }
  }

  void clearInvitations() {
    _inboxVersion++;
    _invitations.clear();
    _pendingInvitationsCount = 0;
    _currentInvitationsPage = 1;
    _lastInvitationsPage = 1;
    notifyListeners();
  }
}
