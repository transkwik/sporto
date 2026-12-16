import 'package:sporto/core/apiServices/api_constants.dart';
import 'package:sporto/core/apiServices/api_helpers.dart';

class UserApis {
  Future<Map<String, dynamic>> lookupLocation(
    MapLookup lookup,
    Map<String, String> query,
  ) => ApiHelper().mapLookup(lookup, query);

  //Login Apis

  getSendOtp(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(SEND_OTP, params);
    return response;
  }

  getVerifyOtp(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(VERIFY_OTP, params);
    return response;
  }

  getCheck() async {
    var response = await ApiHelper().getTypeGet(CHECK);
    return response;
  }

  uploadProfileImage(String filePath) async {
    String url = 'https://app.spotoapp.in/api/v1/common/upload';
    Map<String, String> fields = {'folder': 'users/profile'};
    var response = await ApiHelper().uploadFile(url, fields, filePath);
    return response;
  }

  completeProfile(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'complete-profile',
      params,
    );
    return response;
  }

  // Marketplace requests keep the HTTP status for creation and validation checks.
  Future<Map<String, dynamic>> updateLatLong(
    Map<String, dynamic> params,
  ) async => await ApiHelper().getTypePutJson(
    UPDATE_LOCATION,
    params,
    withStatus: true,
  );

  Future<Map<String, dynamic>> getPlayerAvailability() async =>
      await ApiHelper().getTypeGet(PLAYER_AVAILABILITY, withStatus: true);

  Future<Map<String, dynamic>> updatePlayerAvailability(
    int sportId,
    bool available, {
    int? roleId,
    bool changeRole = false,
  }) async => await ApiHelper().getTypePutJson(PLAYER_AVAILABILITY, {
    'sport_id': sportId,
    'is_available': available,
    // Only a position edit should set or explicitly clear the saved role.
    if (changeRole) 'sport_player_role_id': roleId,
  }, withStatus: true);

  Future<dynamic> getSports() =>
      ApiHelper().getTypeGet(GET_SPORTS, withStatus: true);

  Future<Map<String, dynamic>> searchPlayers(
    Map<String, dynamic> params,
  ) async => await ApiHelper().getTypePostJson(
    SEARCH_PLAYERS,
    params,
    withStatus: true,
  );

  getTournaments(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypeGet(
      _query('tournaments', Map<String, Object?>.from(params)),
    );
    return response;
  }

  getTournamentDetail(int id) async {
    var response = await ApiHelper().getTypeGet('tournaments/$id');
    return response;
  }

  getTeams() async {
    var response = await ApiHelper().getTypeGet('teams');
    return response;
  }

  getTeamDetails(int id) async {
    var response = await ApiHelper().getTypeGet('teams/$id');
    return response;
  }

  createTeam(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson('teams', params);
    return response;
  }

  updateTeam(int id, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePutJson('teams/$id', params);
    return response;
  }

  deleteTeam(int id) async {
    var response = await ApiHelper().getTypeDelete('teams/$id');
    return response;
  }

  // --- Payment & Registration APIs ---
  registerTournament(int tournamentId, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'tournaments/$tournamentId/register',
      params,
    );
    return response;
  }

  initiatePayment(int registrationId, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'registrations/$registrationId/payment',
      params,
    );
    return response;
  }

  verifyPayment(int registrationId, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'registrations/$registrationId/payment/verify',
      params,
    );
    return response;
  }

  addTeamPlayer(int teamId, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      teamPlayersPath(teamId),
      params,
    );
    return response;
  }

  Future<dynamic> inviteTeamPlayer(int teamId, Map<String, dynamic> params) =>
      ApiHelper().getTypePostJson(
        teamInvitationsPath(teamId),
        params,
        withStatus: true,
      );

  Future<dynamic> inviteTeamPlayersList(int teamId, List<dynamic> params) =>
      ApiHelper().getTypePostListJson(
        teamInvitationsPath(teamId),
        params,
        withStatus: true,
      );

  Future<dynamic> getInvitations(int page, int perPage, [String search = '']) =>
      ApiHelper().getTypeGet(
        _query(INVITATIONS, {
          'page': page,
          'per_page': perPage,
          'search': search.trim(),
        }),
        withStatus: true,
      );

  Future<dynamic> acceptInvitation(int id) => ApiHelper().getTypePostJson(
    invitationResponsePath(id, true),
    {},
    withStatus: true,
  );

  Future<dynamic> rejectInvitation(int id) => ApiHelper().getTypePostJson(
    invitationResponsePath(id, false),
    {},
    withStatus: true,
  );

  Future<dynamic> getTeamPlayers(int teamId) =>
      ApiHelper().userRequest(teamPlayersPath(teamId));

  Future<dynamic> requestCaptainOtp(int matchId) =>
      ApiHelper().userRequest(RefereePaths.captainOtp(matchId), body: {});
  Future<dynamic> quoteBooking(Map<String, dynamic> payload) =>
      ApiHelper().userRequest(RefereePaths.quote, body: payload);
  Future<dynamic> createRefereeBooking(Map<String, dynamic> payload) =>
      ApiHelper().userRequest(RefereePaths.create, body: payload);
  Future<dynamic> getRefereeBookings({
    String filter = 'all',
    int page = 1,
    int perPage = 20,
  }) => ApiHelper().userRequest(
    RefereePaths.list,
    body: {'filter': filter, 'page': page, 'per_page': perPage},
  );
  Future<dynamic> getLastAssignedReferees({int page = 1, int perPage = 20}) =>
      ApiHelper().userRequest(
        _query(RefereePaths.lastAssigned, {'page': page, 'per_page': perPage}),
      );
  Future<dynamic> getAvailableReferees(
    Map<String, dynamic> payload, {
    int page = 1,
  }) => ApiHelper().userRequest(
    _query(RefereePaths.catalog, {if (page > 1) 'page': page}),
    body: payload,
  );
  Future<dynamic> getRefereeDetail(
    int refereeId,
    Map<String, dynamic> payload,
  ) => ApiHelper().userRequest(RefereePaths.referee(refereeId), body: payload);
  Future<dynamic> getRefereeBookingDetail(int id) =>
      ApiHelper().userRequest(RefereePaths.booking(id));
  Future<dynamic> extendRefereeBooking(
    int id, {
    required int additionalHours,
  }) => ApiHelper().userRequest(
    RefereePaths.extend(id),
    body: {'additional_hours': additionalHours},
  );
  Future<dynamic> getBookingSession(int id) =>
      ApiHelper().userRequest(RefereePaths.session(id));
  Future<dynamic> requestStartOtp(int id) => ApiHelper().userRequest(
    RefereePaths.startOtp(id),
    body: {'phase': 'start'},
  );
  Future<dynamic> endBookingSession(int id) =>
      ApiHelper().userRequest(RefereePaths.end(id), body: {});
  Future<dynamic> cancelBooking(int id) =>
      ApiHelper().userRequest(RefereePaths.cancel(id), body: {});
  Future<dynamic> bookingPayments(int id, int page) => ApiHelper().userRequest(
    _query(RefereePaths.payments(id), {'page': page, 'per_page': 20}),
  );
  Future<dynamic> initiateBookingPayment(int id, String method, String key) =>
      ApiHelper().userRequest(
        method == 'WALLET'
            ? RefereePaths.wallet(id)
            : RefereePaths.initiate(id),
        body: {
          if (method != 'WALLET') 'payment_method': method,
          'idempotency_key': key,
        },
      );
  Future<dynamic> verifyBookingPayment(
    int id,
    String paymentId,
    String transactionId,
  ) => ApiHelper().userRequest(
    RefereePaths.verify(id),
    body: {'payment_id': paymentId, 'transaction_id': transactionId},
  );

  removeTeamPlayer(int teamId, int playerId) async {
    var response = await ApiHelper().getTypeDelete(
      '${teamPlayersPath(teamId)}/$playerId',
    );
    return response;
  }

  Future<Map<String, dynamic>> getAvailableTeams(
    Map<String, dynamic> params,
  ) async => await ApiHelper().getTypePostJson(
    AVAILABLE_TEAMS,
    params,
    withStatus: true,
  );

  Future<Map<String, dynamic>> joinTeamRequest(int teamId) async =>
      await ApiHelper().getTypePostJson(
        joinTeamPath(teamId),
        {},
        withStatus: true,
      );

  Future<dynamic> getMyTeams(
    int page,
    int perPage, {
    int? sportId,
    String? role,
  }) => ApiHelper().getTypeGet(
    _query(MY_TEAMS, {
      'role': role,
      'sport_id': sportId,
      'page': page,
      'per_page': perPage,
    }),
    withStatus: true,
  );

  Future<dynamic> getMyTeamDetails(int id) =>
      ApiHelper().getTypeGet('$MY_TEAMS/$id', withStatus: true);

  getLiveMatches(
    dynamic sportId,
    int page,
    int perPage, [
    String search = '',
  ]) async {
    var response = await ApiHelper().getTypeGet(
      'matches/live?sport_id=$sportId&search=$search&page=$page&per_page=$perPage',
    );
    return response;
  }

  getUpcomingMatches(dynamic sportId, int page, int perPage) async {
    var response = await ApiHelper().getTypeGet(
      'matches/upcoming?sport_id=$sportId&page=$page&per_page=$perPage',
    );
    return response;
  }

  getAllMatches(dynamic sportId, int page, int perPage) async {
    var response = await ApiHelper().getTypeGet(
      'matches?sport_id=$sportId&page=$page&per_page=$perPage',
    );
    return response;
  }

  getLiveScore(int matchId) async {
    var response = await ApiHelper().getTypeGet('matches/$matchId/score');
    return response;
  }

  logout() async {
    var response = await ApiHelper().getTypePostJson('logout', {});
    return response;
  }

  getMyTournaments(
    int page,
    int perPage, {
    String? sportId,
    String? status,
    String? scope,
  }) async {
    var response = await ApiHelper().getTypeGet(
      _query('tournaments/my', {
        'page': page,
        'per_page': perPage,
        'sport_id': sportId,
        'status': status,
        'scope': scope,
      }),
    );
    return response;
  }

  getMyPrizes(int page, int perPage, {int? tournamentId}) async {
    var response = await ApiHelper().getTypeGet(
      _query('prizes/my-prizes', {
        'page': page,
        'per_page': perPage,
        'tournament_id': tournamentId,
      }),
    );
    return response;
  }

  getTournamentPrizes(int tournamentId) async {
    var response = await ApiHelper().getTypeGet(
      'tournaments/$tournamentId/prizes',
    );
    return response;
  }

  getPrizeDistribution(int tournamentId) async {
    var response = await ApiHelper().getTypeGet(
      'tournaments/$tournamentId/prize-distribution',
    );
    return response;
  }

  getWallet() async {
    var response = await ApiHelper().getTypeGet('wallet');
    return response;
  }

  getWalletTransactions(int page, int perPage) async {
    var response = await ApiHelper().getTypeGet(
      'wallet/transactions?page=$page&per_page=$perPage',
    );
    return response;
  }

  getBankList({String type = 'BANK'}) async {
    var response = await ApiHelper().getTypeGet(
      'bank/list-bank-details?type=$type',
    );
    return response;
  }

  addBankDetails(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'bank/add-bank-details',
      params,
    );
    return response;
  }

  updateBankDetails(int id, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePutJson(
      'bank/update-bank-details/$id',
      params,
    );
    return response;
  }

  setDefaultBank(int id) async {
    var response = await ApiHelper().getTypePostJson(
      'bank/set-default-bank/$id',
      {},
    );
    return response;
  }

  deleteBankDetails(int id) async {
    var response = await ApiHelper().getTypeDelete(
      'bank/delete-bank-details/$id',
    );
    return response;
  }

  // User screen contracts documented in the frontend integration guide.
  // Keep query construction here so screens pass values, not URL fragments.
  String _query(String path, Map<String, Object?> values) {
    final params = <String, String>{
      for (final entry in values.entries)
        if (entry.value != null && entry.value.toString().isNotEmpty)
          entry.key: entry.value.toString(),
    };
    if (params.isEmpty) return path;
    return '$path?${Uri(queryParameters: params).query}';
  }

  Future<dynamic> getNotificationUnreadCount() =>
      ApiHelper().getTypeGet('notifications/unread-count');

  Future<dynamic> getProfile() =>
      ApiHelper().getTypeGet(CHECK, withStatus: true);

  Future<dynamic> getCompletedMyTournaments({int page = 1, int perPage = 15}) =>
      ApiHelper().getTypeGet(
        _query('tournaments/my', {
          'scope': 'completed',
          'page': page,
          'per_page': perPage,
        }),
      );

  Future<dynamic> getTournamentDiscovery({
    int page = 1,
    int perPage = 15,
    String? search,
  }) => ApiHelper().getTypeGet(
    _query('tournaments', {
      'page': page,
      'per_page': perPage,
      'search': search,
    }),
  );

  Future<dynamic> getNotifications({int page = 1, int perPage = 25}) =>
      ApiHelper().getTypeGet(
        _query('notifications', {'page': page, 'per_page': perPage}),
      );

  Future<dynamic> markNotificationRead(String notificationId) =>
      ApiHelper().getTypePutJson(
        'notifications/${Uri.encodeComponent(notificationId)}/read',
        {},
      );

  Future<dynamic> getCaptainJoinRequests({int? page}) => ApiHelper().getTypeGet(
    _query(TEAM_JOIN_REQUESTS, {'page': page}),
    withStatus: true,
  );

  Future<dynamic> acceptCaptainJoinRequest(int requestId) => ApiHelper()
      .getTypePostJson(joinResponsePath(requestId, true), {}, withStatus: true);

  Future<dynamic> rejectCaptainJoinRequest(int requestId) =>
      ApiHelper().getTypePostJson(
        joinResponsePath(requestId, false),
        {},
        withStatus: true,
      );

  Future<dynamic> getRegistrations() => ApiHelper().getTypeGet('registrations');

  Future<dynamic> getRegistrationDetail(int registrationId) =>
      ApiHelper().getTypeGet('registrations/$registrationId');

  Future<dynamic> getRegistrationRoster(int tournamentId, int teamId) =>
      ApiHelper().getTypeGet(
        'tournaments/$tournamentId/registration-roster/$teamId',
      );

  Future<dynamic> getTournamentPrizeRules(int tournamentId) =>
      ApiHelper().getTypeGet('tournaments/$tournamentId/prize-rules');

  Future<dynamic> getMatchList({
    String? endpoint,
    int? status,
    int? sportId,
    int? tournamentId,
    String? search,
    int page = 1,
    int perPage = 20,
  }) => ApiHelper().getTypeGet(
    _query(endpoint ?? 'matches', {
      'status': status,
      'sport_id': sportId,
      'tournament_id': tournamentId,
      'search': search?.trim(),
      'page': page,
      'per_page': perPage,
    }),
  );

  Future<dynamic> getMatchDetail(int matchId) =>
      ApiHelper().userRequest(RefereePaths.match(matchId));

  Future<dynamic> getMatchScorecard(int matchId) =>
      ApiHelper().getTypeGet('matches/$matchId/scorecard');

  Future<dynamic> getMatchCommentary(
    int matchId, {
    int? innings,
    String? inningsType,
    String order = 'desc',
    int page = 1,
    int perPage = 30,
  }) => ApiHelper().getTypeGet(
    _query('matches/$matchId/commentary', {
      'innings': innings,
      'innings_type': inningsType,
      'order': order,
      'page': page,
      'per_page': perPage,
    }),
  );

  Future<dynamic> getMatchGraphs(
    int matchId, {
    bool includeSuperOvers = false,
  }) => ApiHelper().getTypeGet(
    _query('matches/$matchId/graphs', {
      'include_super_overs': includeSuperOvers ? 1 : 0,
    }),
  );

  Future<dynamic> getMatchEngagement(int matchId) =>
      ApiHelper().getTypeGet('matches/$matchId/engagement');

  Future<dynamic> setMatchReaction(
    int matchId, {
    required String type,
    required bool enabled,
  }) => ApiHelper().getTypePostJson('matches/$matchId/reactions', {
    'type': type,
    'enabled': enabled,
  });

  Future<dynamic> cheerMatchTeam(int matchId, int teamId) => ApiHelper()
      .getTypePostJson('matches/$matchId/cheer', {'team_id': teamId});

  Future<dynamic> checkInMatch(int matchId) =>
      ApiHelper().getTypePostJson('matches/$matchId/check-in', {});

  Future<dynamic> getMatchPredictions(int matchId) =>
      ApiHelper().getTypeGet('matches/$matchId/predictions');

  Future<dynamic> submitMatchPrediction(
    int matchId,
    int questionId, {
    required int teamId,
    required String idempotencyKey,
  }) => ApiHelper().getTypePostJson(
    'matches/$matchId/predictions/$questionId/submit',
    {'team_id': teamId, 'idempotency_key': idempotencyKey},
  );

  Future<dynamic> getPredictorLeaderboard(
    int matchId, {
    int page = 1,
    int perPage = 25,
  }) => ApiHelper().getTypeGet(
    _query('matches/$matchId/predictor-leaderboard', {
      'page': page,
      'per_page': perPage,
    }),
  );

  Future<dynamic> getLeaderboardCategories() =>
      ApiHelper().getTypeGet('statistics/leaderboard-categories');

  Future<dynamic> getTournamentLeaderboard(
    int tournamentId,
    String category, {
    int? limit,
    int? page,
    int? perPage,
    bool includeSuperOvers = false,
  }) => ApiHelper().getTypeGet(
    _query(
      'tournaments/$tournamentId/leaderboards/${Uri.encodeComponent(category)}',
      {
        'limit': limit,
        'page': page,
        'per_page': perPage,
        'include_super_overs': includeSuperOvers ? 1 : 0,
      },
    ),
  );

  Future<dynamic> getMatchLeaderboard(
    int matchId,
    String category, {
    int? limit,
    int? page,
    int? perPage,
  }) => ApiHelper().getTypeGet(
    _query('matches/$matchId/leaderboards/${Uri.encodeComponent(category)}', {
      'limit': limit,
      'page': page,
      'per_page': perPage,
    }),
  );

  Future<dynamic> getTournamentPlayerStatistics(
    int tournamentId, {
    required int playerId,
    bool includeMatches = true,
    bool includeSuperOvers = false,
  }) => ApiHelper().getTypeGet(
    _query('tournaments/$tournamentId/statistics/players', {
      'player_id': playerId,
      'include_matches': includeMatches ? 1 : 0,
      'include_super_overs': includeSuperOvers ? 1 : 0,
    }),
  );

  Future<dynamic> getOwnCareerStatistics({
    int? tournamentId,
    int? sportId,
    bool includeSuperOvers = false,
  }) => ApiHelper().getTypePostJson('statistics/career', {
    if (tournamentId != null) 'tournament_id': tournamentId,
    if (sportId != null) 'sport_id': sportId,
    'include_super_overs': includeSuperOvers,
  });

  Future<dynamic> getOwnPlayerStatistics({String? sport}) =>
      ApiHelper().getTypeGet(_query('player-stats', {'sport': sport}));
}
