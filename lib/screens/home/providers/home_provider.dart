import 'package:flutter/material.dart';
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

  void clearMessages() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchSports() async {
    if (_sportsList.isNotEmpty) return; // Cache it

    _setLoading(true);
    _isFetchingSports = true;
    notifyListeners();
    clearMessages();

    try {
      final response = await UserApis().getSports();

      if (response != null && response['error'] != null) {
        _errorMessage = response['error'];
      } else if (response != null && response['success'] == true) {
        _sportsList = response['data'] ?? [];
      } else {
        _errorMessage = response?['message'] ?? 'Failed to fetch sports.';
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
      if (request == _tournamentRequest) _errorMessage = 'An error occurred: $e';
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
    String? role,
  }) async {
    if (isRefresh) {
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
    clearMessages();

    try {
      final params = <String, dynamic>{
        'page': _currentAvailableTeamsPage,
        'per_page': 20,
      };

      if (sportId != null) params['sport_id'] = sportId;
      if (latitude != null) params['latitude'] = latitude;
      if (longitude != null) params['longitude'] = longitude;
      params['radius_km'] = 10;
      if (role != null && role.isNotEmpty && role != 'All') {
        params['player_role'] = role.toUpperCase().replaceAll(' ', '_');
        // e.g. "Batter" -> "BATTER", "All Rounder" -> "ALL_ROUNDER"
      }

      final response = await UserApis().getAvailableTeams(params);

      if (response != null && response['error'] != null) {
        _errorMessage = response['error'];
      } else if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null) {
          // Check if data is paginated or list
          List<dynamic> newData = [];
          if (data is List) {
            newData = data;
            if (response.containsKey('meta') && response['meta'] is Map) {
              _lastAvailableTeamsPage = response['meta']['last_page'] ?? 1;
            }
          } else if (data is Map && data.containsKey('data')) {
            newData = data['data'] ?? [];
            _lastAvailableTeamsPage = data['last_page'] ?? 1;
          }

          final mappedData = newData
              .map((e) => e as Map<String, dynamic>)
              .toList();

          if (isRefresh) {
            _availableTeamsList = mappedData;
          } else {
            _availableTeamsList.addAll(mappedData);
          }
          _currentAvailableTeamsPage++;
        }
      } else {
        _errorMessage =
            response?['message'] ?? 'Failed to fetch available teams.';
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
    } finally {
      if (isRefresh) {
        _setFetchingAvailableTeams(false);
      } else {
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
    clearMessages();
    try {
      final response = await UserApis().joinTeamRequest(teamId);

      if (response != null && response['success'] == true) {
        _requestedTeamIds.add(teamId);
        notifyListeners();
      }

      return response;
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
      return null;
    }
  }

  // --- My Teams ---
  bool _isFetchingMyTeams = false;
  bool get isFetchingMyTeams => _isFetchingMyTeams;

  List<Map<String, dynamic>> _myTeamsList = [];
  List<Map<String, dynamic>> get myTeamsList => _myTeamsList;

  int _currentMyTeamsPage = 1;
  int _lastMyTeamsPage = 1;
  bool _isFetchingMoreMyTeams = false;
  bool get isFetchingMoreMyTeams => _isFetchingMoreMyTeams;

  void _setFetchingMyTeams(bool value) {
    _isFetchingMyTeams = value;
    notifyListeners();
  }

  void _setFetchingMoreMyTeams(bool value) {
    _isFetchingMoreMyTeams = value;
    notifyListeners();
  }

  Future<void> fetchMyTeams({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentMyTeamsPage = 1;
      _setFetchingMyTeams(true);
      _myTeamsList = [];
    } else {
      if (_currentMyTeamsPage > _lastMyTeamsPage || _isFetchingMoreMyTeams) {
        return;
      }
      _setFetchingMoreMyTeams(true);
    }
    clearMessages();

    try {
      final response = await UserApis().getMyTeams(_currentMyTeamsPage, 20);

      if (response != null && response['error'] != null) {
        _errorMessage = response['error'];
      } else if (response != null && response['success'] == true) {
        final data = response['data'] as List<dynamic>?;
        if (data != null) {
          final mappedData = data
              .map((e) => e as Map<String, dynamic>)
              .toList();

          if (isRefresh) {
            _myTeamsList = mappedData;
          } else {
            _myTeamsList.addAll(mappedData);
          }
          _currentMyTeamsPage++;

          final meta = response['meta'];
          if (meta != null) {
            _lastMyTeamsPage = meta['last_page'] ?? 1;
          }
        }
      } else {
        _errorMessage = response?['message'] ?? 'Failed to fetch my teams.';
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
    } finally {
      if (isRefresh) {
        _setFetchingMyTeams(false);
      } else {
        _setFetchingMoreMyTeams(false);
      }
    }
  }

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
    } catch (e) {
      debugPrint('Error fetching live score in provider: $e');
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
  int _pendingJoinRequestCount = 0;
  int get pendingJoinRequestCount => _pendingJoinRequestCount;
  int get attentionCount => _pendingInvitationsCount + _pendingJoinRequestCount;

  Future<void> fetchCaptainJoinRequests() async {
    try {
      final response = await UserApis().getCaptainJoinRequests();
      if (response is Map &&
          response['success'] == true &&
          response['data'] is List) {
        _pendingJoinRequestCount = (response['data'] as List).length;
        notifyListeners();
      }
    } catch (_) {
      // Keep the last known pending count on a transient failure.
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

    try {
      final response = await UserApis().getInvitations(
        _currentInvitationsPage,
        perPage,
        search,
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];
        List<TeamInvitation> mapped = [];
        if (data is List) {
          mapped = data
              .map(
                (json) => TeamInvitation.fromJson(json as Map<String, dynamic>),
              )
              .toList();
        }

        final meta = response['meta'];
        if (meta != null) {
          _lastInvitationsPage = meta['last_page'] ?? 1;
          if (meta['total'] != null) {
            _pendingInvitationsCount = (meta['total'] as num).toInt();
          } else if (isRefresh) {
            _pendingInvitationsCount = mapped.length;
          }
        } else if (response['total'] != null) {
          _pendingInvitationsCount = (response['total'] as num).toInt();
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
    } catch (e) {
      debugPrint('Error fetching invitations: $e');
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
      final response = await UserApis().acceptInvitation(id);
      if (response != null && response['success'] == true) {
        _invitations.removeWhere((item) => item.id == id);
        if (_pendingInvitationsCount > 0) {
          _pendingInvitationsCount--;
        }
        notifyListeners();
      }
      return response;
    } catch (e) {
      debugPrint('Error accepting invitation: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> rejectInvitation(int id) async {
    try {
      final response = await UserApis().rejectInvitation(id);
      if (response != null && response['success'] == true) {
        _invitations.removeWhere((item) => item.id == id);
        if (_pendingInvitationsCount > 0) {
          _pendingInvitationsCount--;
        }
        notifyListeners();
      }
      return response;
    } catch (e) {
      debugPrint('Error rejecting invitation: $e');
      return null;
    }
  }

  void clearInvitations() {
    _invitations.clear();
    _pendingInvitationsCount = 0;
    _currentInvitationsPage = 1;
    _lastInvitationsPage = 1;
    notifyListeners();
  }
}
