import 'dart:developer';

import 'package:sporto/core/apiServices/api_constants.dart';
import 'package:sporto/core/apiServices/api_helpers.dart';

class UserApis {
  //Login Apis

  getSendOtp(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(SEND_OTP, params);
    log(response.toString());
    return response;
  }

  getVerifyOtp(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(VERIFY_OTP, params);
    log(response.toString());
    return response;
  }

  getCheck() async {
    var response = await ApiHelper().getTypeGet(CHECK);
    log(response.toString());
    return response;
  }

  uploadProfileImage(String filePath) async {
    String url = 'https://app.spotoapp.in/api/v1/common/upload';
    Map<String, String> fields = {'folder': 'users/profile'};
    var response = await ApiHelper().uploadFile(url, fields, filePath);
    log(response.toString());
    return response;
  }

  completeProfile(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'complete-profile',
      params,
    );
    log(response.toString());
    return response;
  }

  updateLatLong(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePutJson('location', params);
    log(response.toString());
    return response;
  }

  // Home Apis
  getSports() async {
    var response = await ApiHelper().getTypeGet('sports');
    log(response.toString());
    return response;
  }

  getTournaments(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypeGet(
      _query('tournaments', Map<String, Object?>.from(params)),
    );
    log(response.toString());
    return response;
  }

  getTournamentDetail(int id) async {
    var response = await ApiHelper().getTypeGet('tournaments/$id');
    log(response.toString());
    return response;
  }

  getTeams() async {
    var response = await ApiHelper().getTypeGet('teams');
    log(response.toString());
    return response;
  }

  getTeamDetails(int id) async {
    var response = await ApiHelper().getTypeGet('teams/$id');
    log(response.toString());
    return response;
  }

  createTeam(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson('teams', params);
    log(response.toString());
    return response;
  }

  updateTeam(int id, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePutJson('teams/$id', params);
    log(response.toString());
    return response;
  }

  deleteTeam(int id) async {
    var response = await ApiHelper().getTypeDelete('teams/$id');
    log(response.toString());
    return response;
  }

  // --- Payment & Registration APIs ---
  registerTournament(int tournamentId, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'tournaments/$tournamentId/register',
      params,
    );
    log(response.toString());
    return response;
  }

  initiatePayment(int registrationId, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'registrations/$registrationId/payment',
      params,
    );
    log(response.toString());
    return response;
  }

  verifyPayment(int registrationId, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'registrations/$registrationId/payment/verify',
      params,
    );
    log(response.toString());
    return response;
  }

  addTeamPlayer(int teamId, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'teams/$teamId/players',
      params,
    );
    log(response.toString());
    return response;
  }

  inviteTeamPlayer(int teamId, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'teams/$teamId/invitations',
      params,
    );
    log(response.toString());
    return response;
  }

  inviteTeamPlayersList(int teamId, List<dynamic> params) async {
    var response = await ApiHelper().getTypePostListJson(
      'teams/$teamId/invitations',
      params,
    );
    log(response.toString());
    return response;
  }

  getInvitations(int page, int perPage, [String search = '']) async {
    String uri = 'invitations?page=$page&per_page=$perPage';
    if (search.trim().isNotEmpty) {
      uri += '&search=${Uri.encodeComponent(search.trim())}';
    }
    var response = await ApiHelper().getTypeGet(uri);
    log(response.toString());
    return response;
  }

  acceptInvitation(int id) async {
    var response = await ApiHelper().getTypePostJson(
      'invitations/$id/accept',
      {},
    );
    log(response.toString());
    return response;
  }

  rejectInvitation(int id) async {
    var response = await ApiHelper().getTypePostJson(
      'invitations/$id/reject',
      {},
    );
    log(response.toString());
    return response;
  }

  getTeamPlayers(int teamId) async {
    var response = await ApiHelper().getTypeGet('teams/$teamId/players');
    log(response.toString());
    return response;
  }

  Future<dynamic> createRefereeBooking(Map<String, dynamic> payload) async {
    var response = await ApiHelper().getTypePostJson(
      'referee-booking/create',
      payload,
    );
    log(response.toString());
    return response;
  }

  Future<dynamic> initiateRefereePayment(
    int bookingId,
    Map<String, dynamic> payload,
  ) async {
    var response = await ApiHelper().getTypePostJson(
      'referee-booking/$bookingId/payment/initiate',
      payload,
    );
    log(response.toString());
    return response;
  }

  Future<dynamic> verifyRefereePayment(
    int bookingId,
    Map<String, dynamic> payload,
  ) async {
    var response = await ApiHelper().getTypePostJson(
      'referee-booking/$bookingId/payment/verify',
      payload,
    );
    log(response.toString());
    return response;
  }

  /// `filter`: all | upcoming | ongoing | completed | cancelled.
  Future<dynamic> getRefereeBookings({
    String filter = 'all',
    int page = 1,
    int perPage = 20,
  }) async {
    final endpoint = page > 1
        ? 'referee-booking/list?page=$page'
        : 'referee-booking/list';
    final payload = <String, dynamic>{
      'filter': filter,
      'per_page': perPage,
      if (page > 1) 'page': page,
    };
    var response = await ApiHelper().getTypePostJson(endpoint, payload);
    log(response.toString());
    return response;
  }

  /// Referees assigned to the user's past bookings (paginated).
  Future<dynamic> getLastAssignedReferees({
    int page = 1,
    int perPage = 20,
  }) async {
    var response = await ApiHelper().getTypeGet(
      'referee-booking/last-assigned?page=$page&per_page=$perPage',
    );
    log(response.toString());
    return response;
  }

  /// Available referees for the selected sport, venue, and schedule (paginated).
  Future<dynamic> getAvailableReferees(
    Map<String, dynamic> payload, {
    int page = 1,
  }) async {
    final endpoint = page > 1
        ? 'referee-booking/referees?page=$page'
        : 'referee-booking/referees';
    var response = await ApiHelper().getTypePostJson(endpoint, payload);
    log(response.toString());
    return response;
  }

  /// Single referee details + slot pricing (`POST referee-booking/referees/$refereeId`).
  Future<dynamic> getRefereeDetail(
    int refereeId,
    Map<String, dynamic> payload,
  ) async {
    var response = await ApiHelper().getTypePostJson(
      'referee-booking/referees/$refereeId',
      payload,
    );
    log(response.toString());
    return response;
  }

  /// Single referee booking details (`GET referee-booking/$bookingId`).
  Future<dynamic> getRefereeBookingDetail(int bookingId) async {
    var response = await ApiHelper().getTypeGet('referee-booking/$bookingId');
    log(response.toString());
    return response;
  }

  /// Extend an existing referee booking (`POST referee-booking/$bookingId/extend`).
  Future<dynamic> extendRefereeBooking(
    int bookingId, {
    required int additionalHours,
  }) async {
    var response = await ApiHelper().getTypePostJson(
      'referee-booking/$bookingId/extend',
      {'additional_hours': additionalHours},
    );
    log(response.toString());
    return response;
  }

  removeTeamPlayer(int teamId, int playerId) async {
    var response = await ApiHelper().getTypeDelete(
      'teams/$teamId/players/$playerId',
    );
    log(response.toString());
    return response;
  }

  getAvailableTeams(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson('teams/available', params);
    log(response.toString());
    return response;
  }

  joinTeamRequest(int teamId) async {
    var response = await ApiHelper().getTypePostJson(
      'teams/$teamId/join-request',
      {},
    );
    log(response.toString());
    return response;
  }

  getMyTeams(int page, int perPage) async {
    var response = await ApiHelper().getTypeGet(
      'my-teams?page=$page&per_page=$perPage',
    );
    log(response.toString());
    return response;
  }

  getMyTeamDetails(int id) async {
    var response = await ApiHelper().getTypeGet('my-teams/$id');
    log(response.toString());
    return response;
  }

  getLiveMatches(
    dynamic sportId,
    int page,
    int perPage, [
    String search = '',
  ]) async {
    var response = await ApiHelper().getTypeGet(
      'matches/live?sport_id=$sportId&search=$search&page=$page&per_page=$perPage',
    );
    log(response.toString());
    return response;
  }

  getUpcomingMatches(dynamic sportId, int page, int perPage) async {
    var response = await ApiHelper().getTypeGet(
      'matches/upcoming?sport_id=$sportId&page=$page&per_page=$perPage',
    );
    log(response.toString());
    return response;
  }

  getAllMatches(dynamic sportId, int page, int perPage) async {
    var response = await ApiHelper().getTypeGet(
      'matches?sport_id=$sportId&page=$page&per_page=$perPage',
    );
    log(response.toString());
    return response;
  }

  getLiveScore(int matchId) async {
    var response = await ApiHelper().getTypeGet('matches/$matchId/score');
    log(response.toString());
    return response;
  }

  logout() async {
    var response = await ApiHelper().getTypePostJson('logout', {});
    log(response.toString());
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
    log(response.toString());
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
    log(response.toString());
    return response;
  }

  getTournamentPrizes(int tournamentId) async {
    var response = await ApiHelper().getTypeGet(
      'tournaments/$tournamentId/prizes',
    );
    log(response.toString());
    return response;
  }

  getPrizeDistribution(int tournamentId) async {
    var response = await ApiHelper().getTypeGet(
      'tournaments/$tournamentId/prize-distribution',
    );
    log(response.toString());
    return response;
  }

  getWallet() async {
    var response = await ApiHelper().getTypeGet('wallet');
    log(response.toString());
    return response;
  }

  getWalletTransactions(int page, int perPage) async {
    var response = await ApiHelper().getTypeGet(
      'wallet/transactions?page=$page&per_page=$perPage',
    );
    log(response.toString());
    return response;
  }

  getBankList({String type = 'BANK'}) async {
    var response = await ApiHelper().getTypeGet(
      'bank/list-bank-details?type=$type',
    );
    log(response.toString());
    return response;
  }

  addBankDetails(Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePostJson(
      'bank/add-bank-details',
      params,
    );
    log(response.toString());
    return response;
  }

  updateBankDetails(int id, Map<String, dynamic> params) async {
    var response = await ApiHelper().getTypePutJson(
      'bank/update-bank-details/$id',
      params,
    );
    log(response.toString());
    return response;
  }

  setDefaultBank(int id) async {
    var response = await ApiHelper().getTypePostJson(
      'bank/set-default-bank/$id',
      {},
    );
    log(response.toString());
    return response;
  }

  deleteBankDetails(int id) async {
    var response = await ApiHelper().getTypeDelete(
      'bank/delete-bank-details/$id',
    );
    log(response.toString());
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

  Future<dynamic> getProfile() => ApiHelper().getTypeGet('profile');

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

  Future<dynamic> getCaptainJoinRequests() =>
      ApiHelper().getTypeGet('team-join-requests');

  Future<dynamic> acceptCaptainJoinRequest(int requestId) =>
      ApiHelper().getTypePostJson('team-join-requests/$requestId/accept', {});

  Future<dynamic> rejectCaptainJoinRequest(int requestId) =>
      ApiHelper().getTypePostJson('team-join-requests/$requestId/reject', {});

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
      ApiHelper().getTypeGet('matches/$matchId');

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
