import 'captain_action.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'integrated_match_panels.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../core/apiServices/user_api.dart';
import '../home/providers/home_provider.dart';
import 'integrated_match_engagement.dart';
import 'tournament_fixtures_screen.dart';
import 'live_tab.dart';
// import 'ScorecardTab.dart';
// import 'scorecard_tab.dart';

/// Match screen shell: header, tab bar and data fetching. The tab bodies live
/// in `live_tab.dart` and `scorecard_tab.dart`.
class LiveMatchDetailScreen extends StatefulWidget {
  const LiveMatchDetailScreen({super.key, required this.matchId});

  final int matchId;

  @override
  State<LiveMatchDetailScreen> createState() => _LiveMatchDetailScreenState();
}

class _LiveMatchDetailScreenState extends State<LiveMatchDetailScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _tabs = [
    'Live',
    'Scorecard',
    'Info',
    'States',
    'Graph',
    'Commentary',
  ];

  late final TabController _tabController;

  bool _isLoading = false;
  String? _scoreError;
  bool _isLive = false;
  bool _appActive = true;
  Timer? _scorePoll;

  String _tournamentName = 'Live Match';
  int? _tournamentId;
  Map<String, dynamic> _matchData = {};
  String? _availability;
  String _location = '';
  String _roundLabel = 'Live';
  String _teamAName = 'Team A';
  int? _teamAId;
  String _teamAInitials = 'TA';
  final Color _teamAColor = const Color(0xFF2E9EE0);
  String _teamARole = 'Batting';
  String _teamBName = 'Team B';
  int? _teamBId;
  String _teamBRole = 'Bowling';
  String _battingScore = '—';
  String _overs = '—';
  String _baseRunRate = '—';
  String _currentRunRate = '—';
  String _currentBowler = 'No bowler';
  List<String> _thisOverBalls = [];
  List<Map<String, dynamic>> _batsmen = [];
  List<Map<String, dynamic>> _bowlers = [];
  Map<String, dynamic> _engagement = {};
  bool _engagementBusy = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: 0,
    );
    WidgetsBinding.instance.addObserver(this);
    _scorePoll = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted &&
          _appActive &&
          _isLive &&
          _tabController.index == 0 &&
          !_isLoading) {
        _fetchLiveScore();
      }
    });
    // Delay slightly so context.read works without error in initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchLiveScore();
      _fetchEngagement();
    });
  }

  @override
  void dispose() {
    _scorePoll?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
  }

  Future<void> _refreshCurrent() async {
    await Future.wait([_fetchLiveScore(), _fetchEngagement()]);
  }

  /// Converts one ball in `current_over_deliveries` (an object such as
  /// `{event_code: RUN, value: 4, display: "4"}` or a plain value) into the
  /// short label shown in the over strip.
  String _deliveryLabel(dynamic d) {
    if (d is! Map) return d.toString();
    final display = d['display']?.toString();
    if (display != null && display.isNotEmpty) return display;
    final code = (d['event_code'] ?? '').toString();
    final val = int.tryParse(d['value']?.toString() ?? '') ?? 0;
    if (code == 'WIDE') return 'WD';
    if (code == 'NO_BALL') return 'NB';
    if (code == 'WICKET') return 'W';
    if (val == 0) return '•';
    return '$val';
  }

  Future<void> _fetchLiveScore() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final provider = context.read<HomeProvider>();
      final response = await provider.fetchLiveScore(widget.matchId);

      if (response != null && response['success'] == true) {
        _scoreError = null;
        final data = response['data'] ?? {};
        final scoring = data['scoring'] as Map<String, dynamic>?;
        final availability = scoring?['data_availability'];
        final toss = data['toss'] as Map<String, dynamic>?;
        final teams = data['teams'] as List<dynamic>?;
        final tournament = data['tournament'] as Map<String, dynamic>?;
        final runtime = scoring?['runtime'] as Map<String, dynamic>?;
        final events = runtime?['events'] as List<dynamic>? ?? [];

        String newTournamentName = _tournamentName;
        if (tournament != null && tournament['name'] != null) {
          newTournamentName = tournament['name'].toString();
        }

        String newLocation = _location;
        if (data['venue'] != null && data['venue']['name'] != null) {
          newLocation = data['venue']['name'].toString();
        }

        String newRoundLabel = _roundLabel;
        if (data['round'] != null && data['round']['name'] != null) {
          newRoundLabel = data['round']['name'].toString();
        }

        String teamAName = _teamAName;
        String teamBName = _teamBName;
        int? teamAId;
        int? teamBId;

        // Runtime reflects the CURRENT innings (the toss only describes who
        // batted first), so it takes priority for the batting/bowling teams.
        if (runtime != null) {
          final battingTeam = runtime['current_batting_team'];
          final bowlingTeam = runtime['current_bowling_team'];
          if (battingTeam != null) {
            teamAName = (battingTeam['name'] ?? teamAName).toString();
            teamAId = runtime['current_batting_team_id'] ?? battingTeam['id'];
          }
          if (bowlingTeam != null) {
            teamBName = (bowlingTeam['name'] ?? teamBName).toString();
            teamBId = runtime['current_bowling_team_id'] ?? bowlingTeam['id'];
          }
        }

        if (teamAId == null && toss != null) {
          final battingTeam = toss['batting_team'];
          final bowlingTeam = toss['bowling_team'];
          if (battingTeam != null) {
            teamAName = (battingTeam['name'] ?? teamAName).toString();
            teamAId = toss['batting_team_id'] ?? battingTeam['id'];
          }
          if (bowlingTeam != null) {
            teamBName = (bowlingTeam['name'] ?? teamBName).toString();
            teamBId = toss['bowling_team_id'] ?? bowlingTeam['id'];
          }
        }

        if (teamAId == null && data['team_a'] != null) {
          teamAName = (data['team_a']['name'] ?? teamAName).toString();
          teamAId = data['team_a']['id'];
          if (data['team_b'] != null) {
            teamBName = (data['team_b']['name'] ?? teamBName).toString();
            teamBId = data['team_b']['id'];
          }
        }

        if (teamAId == null && teams != null && teams.length >= 2) {
          teamAName = (teams[0]['name'] ?? teamAName).toString();
          teamAId = teams[0]['id'];
          teamBName = (teams[1]['name'] ?? teamBName).toString();
          teamBId = teams[1]['id'];
        }

        // Live score & overs from scoring.score
        final scoreObj =
            (scoring?['score'] ?? data['score']) as Map<String, dynamic>?;
        String newScore = _battingScore;
        String newOvers = _overs;
        String currentRunRate = _baseRunRate;

        if (scoreObj != null) {
          final teamsScore = scoreObj['teams'] as Map<String, dynamic>?;
          if (teamsScore != null) {
            Map<String, dynamic>? activeScoreData;
            if (teamAId != null && teamsScore[teamAId.toString()] != null) {
              activeScoreData =
                  teamsScore[teamAId.toString()] as Map<String, dynamic>?;
            } else if (teamsScore.isNotEmpty) {
              activeScoreData =
                  teamsScore.values.firstWhere(
                        (t) =>
                            (t['legal_balls'] ?? 0) > 0 ||
                            (t['score'] ?? 0) > 0,
                        orElse: () => teamsScore.values.first,
                      )
                      as Map<String, dynamic>?;
            }

            if (activeScoreData != null) {
              final runs = activeScoreData['score']?.toString() ?? '0';
              final wickets = activeScoreData['wickets']?.toString() ?? '0';
              newScore = '$runs/$wickets';

              final oversVal = activeScoreData['overs'];
              if (oversVal != null) {
                newOvers = oversVal.toString();
              } else if (runtime != null) {
                final curOver = runtime['current_over'] ?? 0;
                final curBall = runtime['current_ball'] ?? 0;
                newOvers = '$curOver.$curBall';
              }

              final double runsNum = double.tryParse(runs) ?? 0.0;
              final int legalBalls = activeScoreData['legal_balls'] is int
                  ? activeScoreData['legal_balls'] as int
                  : int.tryParse(
                          activeScoreData['legal_balls']?.toString() ?? '',
                        ) ??
                        0;
              if (legalBalls > 0) {
                currentRunRate = (runsNum / (legalBalls / 6.0)).toStringAsFixed(
                  2,
                );
              } else {
                final parts = newOvers.split('.');
                final completedOvers = int.tryParse(parts.first) ?? 0;
                final ballsInOver = parts.length > 1
                    ? int.tryParse(parts[1]) ?? 0
                    : 0;
                final balls = completedOvers * 6 + ballsInOver;
                if (balls > 0) {
                  currentRunRate = (runsNum * 6 / balls).toStringAsFixed(2);
                }
              }
            }
          }
        }

        // --- Player Names & Captain Resolution ---
        final Map<int, String> playerNames = {};
        final Map<int, bool> playerIsCaptain = {};

        // 1. Check teams array in match response
        if (teams != null) {
          for (final t in teams) {
            final pList = t['players'] as List<dynamic>?;
            if (pList != null) {
              for (final p in pList) {
                final uid = p['user_id'] ?? p['id'];
                final pName =
                    p['full_name'] ??
                    p['name'] ??
                    p['player_name'] ??
                    p['display_name'];
                if (uid != null) {
                  final parsedUid = uid is int
                      ? uid
                      : int.tryParse(uid.toString()) ?? 0;
                  if (pName != null &&
                      pName.toString().trim().isNotEmpty &&
                      pName != 'Unknown') {
                    playerNames[parsedUid] = pName.toString().trim();
                  }
                  if (p['is_captain'] == true) {
                    playerIsCaptain[parsedUid] = true;
                  }
                }
              }
            }
          }
        }

        // 2. Fetch team players roster from API if striker/bowler name is null
        final strikerObj = runtime?['current_striker'] as Map<String, dynamic>?;
        final nonStrikerObj =
            runtime?['current_non_striker'] as Map<String, dynamic>?;
        final bowlerObj = runtime?['current_bowler'] as Map<String, dynamic>?;

        final strikerUid =
            runtime?['current_striker_user_id'] ?? strikerObj?['user_id'];
        final nonStrikerUid =
            runtime?['current_non_striker_user_id'] ??
            nonStrikerObj?['user_id'];
        final bowlerUid =
            runtime?['current_bowler_user_id'] ?? bowlerObj?['user_id'];

        bool needsPlayerLookup = false;
        if (strikerUid != null &&
            !playerNames.containsKey(
              strikerUid is int
                  ? strikerUid
                  : int.tryParse(strikerUid.toString()) ?? 0,
            )) {
          needsPlayerLookup = true;
        }
        if (nonStrikerUid != null &&
            !playerNames.containsKey(
              nonStrikerUid is int
                  ? nonStrikerUid
                  : int.tryParse(nonStrikerUid.toString()) ?? 0,
            )) {
          needsPlayerLookup = true;
        }
        if (bowlerUid != null &&
            !playerNames.containsKey(
              bowlerUid is int
                  ? bowlerUid
                  : int.tryParse(bowlerUid.toString()) ?? 0,
            )) {
          needsPlayerLookup = true;
        }

        if (needsPlayerLookup) {
          try {
            final futures = <Future<dynamic>>[];
            if (teamAId != null) {
              futures.add(UserApis().getTeamPlayers(teamAId));
            }
            if (teamBId != null && teamBId != teamAId) {
              futures.add(UserApis().getTeamPlayers(teamBId));
            }

            final results = await Future.wait(futures);
            for (final res in results) {
              if (res != null &&
                  res['success'] == true &&
                  res['data'] is List) {
                for (final p in res['data']) {
                  final uid = p['user_id'] ?? p['id'];
                  String pName = (p['player_name'] ?? '').toString().trim();
                  final user = p['user'];
                  if (user != null) {
                    final fullName =
                        user['profile']?['full_name'] ??
                        user['display_name'] ??
                        user['name'];
                    if (fullName != null &&
                        fullName.toString().trim().isNotEmpty) {
                      pName = fullName.toString().trim();
                    }
                  }
                  if (uid != null) {
                    final parsedUid = uid is int
                        ? uid
                        : int.tryParse(uid.toString()) ?? 0;
                    if (pName.isNotEmpty &&
                        pName != 'Captain' &&
                        pName != 'Unknown') {
                      playerNames[parsedUid] = pName;
                    }
                    if (p['is_captain'] == true) {
                      playerIsCaptain[parsedUid] = true;
                    }
                  }
                }
              }
            }
          } catch (e) {
            debugPrint('Error loading team players for names: $e');
          }
        }

        String resolvePlayerName(
          dynamic uid,
          dynamic inlineName,
          String fallback, [
          dynamic inlineFullName,
        ]) {
          if (inlineFullName != null &&
              inlineFullName.toString().trim().isNotEmpty &&
              inlineFullName != 'Unknown') {
            return inlineFullName.toString().trim();
          }
          if (inlineName != null &&
              inlineName.toString().trim().isNotEmpty &&
              inlineName != 'Unknown') {
            return inlineName.toString().trim();
          }
          if (uid != null) {
            final parsedUid = uid is int
                ? uid
                : int.tryParse(uid.toString()) ?? 0;
            if (playerNames.containsKey(parsedUid)) {
              return playerNames[parsedUid]!;
            }
            return '$fallback ($parsedUid)';
          }
          return fallback;
        }

        // --- Calculate Player Stats from Events ---
        final int currentInning = runtime?['current_inning'] is int
            ? runtime!['current_inning'] as int
            : int.tryParse(runtime?['current_inning']?.toString() ?? '1') ?? 1;

        final Map<int, int> batsmanRuns = {};
        final Map<int, int> batsmanBalls = {};
        final Map<int, int> batsmanFours = {};
        final Map<int, int> batsmanSixes = {};

        final Map<int, int> bowlerRuns = {};
        final Map<int, int> bowlerLegalBalls = {};
        final Map<int, int> bowlerWickets = {};
        final Map<int, List<String>> overBallsMap = {};
        final List<String> currentOverBallsList = [];

        int activeEventInning = 1;
        for (final ev in events) {
          final type = ev['type'];
          final evData = ev['data'];
          if (type == 'INNINGS_STARTED' && evData is Map) {
            activeEventInning = evData['inning'] is int
                ? evData['inning'] as int
                : int.tryParse(evData['inning']?.toString() ?? '1') ?? 1;
          }

          // Only process ball events for the CURRENT inning
          if (activeEventInning == currentInning &&
              type == 'BALL_RECORDED' &&
              evData is Map<String, dynamic>) {
            final sId = evData['striker_user_id'] is int
                ? evData['striker_user_id'] as int
                : int.tryParse(evData['striker_user_id']?.toString() ?? '') ??
                      0;
            final bId = evData['bowler_user_id'] is int
                ? evData['bowler_user_id'] as int
                : int.tryParse(evData['bowler_user_id']?.toString() ?? '') ?? 0;

            final int val = evData['value'] is int
                ? evData['value'] as int
                : int.tryParse(evData['value']?.toString() ?? '') ?? 0;
            final int delRuns = evData['delivery_runs'] is int
                ? evData['delivery_runs'] as int
                : int.tryParse(evData['delivery_runs']?.toString() ?? '') ??
                      val;

            final bool isLegal =
                evData['legal_delivery'] == true || evData['legal'] == true;
            final String eventCode = (evData['event_code'] ?? '').toString();
            final int overNum = evData['over_number'] is int
                ? evData['over_number'] as int
                : int.tryParse(evData['over_number']?.toString() ?? '') ?? 0;

            if (sId != 0) {
              if (eventCode != 'WIDE') {
                batsmanRuns[sId] = (batsmanRuns[sId] ?? 0) + val;
              }
              if (isLegal) {
                batsmanBalls[sId] = (batsmanBalls[sId] ?? 0) + 1;
              }
              if (val == 4) batsmanFours[sId] = (batsmanFours[sId] ?? 0) + 1;
              if (val == 6) batsmanSixes[sId] = (batsmanSixes[sId] ?? 0) + 1;
            }

            if (bId != 0) {
              bowlerRuns[bId] = (bowlerRuns[bId] ?? 0) + delRuns;
              if (isLegal) {
                bowlerLegalBalls[bId] = (bowlerLegalBalls[bId] ?? 0) + 1;
              }
              final int w = evData['wickets'] is int
                  ? evData['wickets'] as int
                  : int.tryParse(evData['wickets']?.toString() ?? '') ?? 0;
              if (eventCode == 'WICKET' || w > 0) {
                bowlerWickets[bId] =
                    (bowlerWickets[bId] ?? 0) + (w > 0 ? w : 1);
              }
            }

            final display = evData['display']?.toString();
            String ballLabel = '$val';
            if (display != null && display.isNotEmpty) {
              ballLabel = display;
            } else if (eventCode == 'WIDE') {
              ballLabel = 'WD';
            } else if (eventCode == 'NO_BALL') {
              ballLabel = 'NB';
            } else if (eventCode == 'WICKET') {
              ballLabel = 'W';
            } else if (val == 0) {
              ballLabel = '•';
            }
            currentOverBallsList.add(ballLabel);
            overBallsMap.putIfAbsent(overNum, () => []).add(ballLabel);
          }
        }

        // Build batsmen list
        final List<Map<String, dynamic>> newBatsmen = [];
        if (strikerUid != null) {
          final int sId = strikerUid is int
              ? strikerUid
              : int.tryParse(strikerUid.toString()) ?? 0;
          final r = batsmanRuns[sId] ?? 0;
          final b = batsmanBalls[sId] ?? 0;
          final f = batsmanFours[sId] ?? 0;
          final s = batsmanSixes[sId] ?? 0;
          final sr = b > 0 ? ((r / b) * 100).toStringAsFixed(1) : '0.0';
          final bool isCap =
              strikerObj?['is_captain'] == true ||
              (playerIsCaptain[sId] == true);
          newBatsmen.add({
            'name': resolvePlayerName(
              strikerUid,
              strikerObj?['name'],
              'Striker',
              strikerObj?['full_name'],
            ),
            'runs': r,
            'balls': b,
            'fours': f,
            'sixes': s,
            'strikeRate': sr,
            'isCaptain': isCap,
          });
        }

        if (nonStrikerUid != null && nonStrikerUid != strikerUid) {
          final int nsId = nonStrikerUid is int
              ? nonStrikerUid
              : int.tryParse(nonStrikerUid.toString()) ?? 0;
          final r = batsmanRuns[nsId] ?? 0;
          final b = batsmanBalls[nsId] ?? 0;
          final f = batsmanFours[nsId] ?? 0;
          final s = batsmanSixes[nsId] ?? 0;
          final sr = b > 0 ? ((r / b) * 100).toStringAsFixed(1) : '0.0';
          final bool isCap =
              nonStrikerObj?['is_captain'] == true ||
              (playerIsCaptain[nsId] == true);
          newBatsmen.add({
            'name': resolvePlayerName(
              nonStrikerUid,
              nonStrikerObj?['name'],
              'Non-Striker',
              nonStrikerObj?['full_name'],
            ),
            'runs': r,
            'balls': b,
            'fours': f,
            'sixes': s,
            'strikeRate': sr,
            'isCaptain': isCap,
          });
        }

        // Build bowler list (current bowler first, followed by other bowlers who bowled)
        final List<Map<String, dynamic>> newBowlers = [];
        String currentBowlerName = 'No bowler';
        final int currentBId = bowlerUid is int
            ? bowlerUid
            : int.tryParse(bowlerUid?.toString() ?? '') ?? 0;

        if (currentBId != 0 &&
            (bowlerObj != null &&
                (bowlerObj['name'] != null ||
                    bowlerObj['full_name'] != null))) {
          currentBowlerName = resolvePlayerName(
            bowlerUid,
            bowlerObj['name'],
            'Bowler',
            bowlerObj['full_name'],
          );
          int curBWickets = bowlerWickets[currentBId] ?? 0;
          int curBRuns = bowlerRuns[currentBId] ?? 0;
          String curBOvers = '0.0';
          String curBEcon = '0.0';

          final legalB = bowlerLegalBalls[currentBId] ?? 0;
          final o = legalB ~/ 6;
          final rem = legalB % 6;
          curBOvers = '$o.$rem';
          if (legalB > 0) {
            curBEcon = (curBRuns / (legalB / 6.0)).toStringAsFixed(1);
          }

          final bool curBowlerIsCap =
              bowlerObj['is_captain'] == true ||
              (playerIsCaptain[currentBId] == true);
          newBowlers.add({
            'name': currentBowlerName,
            'isCaptain': curBowlerIsCap,
            'wicketsRuns': '$curBWickets-$curBRuns',
            'overs': curBOvers,
            'strikeRate': curBEcon,
          });
        }

        // Add any other bowlers who bowled in this innings
        for (final entry in bowlerLegalBalls.entries) {
          final otherBId = entry.key;
          if (otherBId != currentBId && otherBId != 0) {
            final otherW = bowlerWickets[otherBId] ?? 0;
            final otherR = bowlerRuns[otherBId] ?? 0;
            final otherLegalB = entry.value;
            final o = otherLegalB ~/ 6;
            final rem = otherLegalB % 6;
            final otherOvers = '$o.$rem';
            final otherEcon = otherLegalB > 0
                ? (otherR / (otherLegalB / 6.0)).toStringAsFixed(1)
                : '0.0';
            final otherName = resolvePlayerName(otherBId, null, 'Bowler');
            final bool otherBowlerIsCap = playerIsCaptain[otherBId] == true;
            newBowlers.add({
              'name': otherName,
              'isCaptain': otherBowlerIsCap,
              'wicketsRuns': '$otherW-$otherR',
              'overs': otherOvers,
              'strikeRate': otherEcon,
            });
          }
        }

        // Prefer the server-computed innings scorecard for the current innings
        // (the event stream is truncated to the latest 50 events). Only used
        // when it actually has entries; otherwise the event-derived lists stand.
        Map<String, dynamic>? currentInningsData;
        final inningsList = scoring?['innings'] as List<dynamic>?;
        if (inningsList != null) {
          for (final inn in inningsList) {
            if (inn is Map &&
                inn['innings_number']?.toString() == currentInning.toString()) {
              currentInningsData = Map<String, dynamic>.from(inn);
            }
          }
        }
        final curInnObj = scoring?['current_innings'];
        if (curInnObj is Map &&
            curInnObj['innings_number']?.toString() ==
                currentInning.toString()) {
          final hasStats =
              ((curInnObj['batting'] as List?)?.isNotEmpty ?? false) ||
              ((curInnObj['bowling'] as List?)?.isNotEmpty ?? false);
          if (currentInningsData == null || hasStats) {
            currentInningsData = Map<String, dynamic>.from(curInnObj);
          }
        }

        final rates = currentInningsData?['rates'];
        if (rates is Map && rates['current_run_rate'] != null) {
          currentRunRate = rates['current_run_rate'].toString();
        }

        final List<dynamic> serverBatting =
            (currentInningsData?['batting'] as List<dynamic>?) ?? const [];
        final List<dynamic> serverBowling =
            (currentInningsData?['bowling'] as List<dynamic>?) ?? const [];

        if (serverBatting.isNotEmpty) {
          final atCrease = serverBatting
              .where((b) => b is Map && b['status'] == 'not_out')
              .toList();
          final shown = atCrease.isNotEmpty ? atCrease : serverBatting;
          newBatsmen.clear();
          for (final b in shown.whereType<Map>()) {
            final id = int.tryParse(b['player_id']?.toString() ?? '') ?? 0;
            final sr =
                double.tryParse(b['strike_rate']?.toString() ?? '') ?? 0.0;
            newBatsmen.add({
              'name': resolvePlayerName(id, b['name'], 'Batter'),
              'runs': b['runs'] ?? 0,
              'balls': b['balls_faced'] ?? 0,
              'fours': b['fours'] ?? 0,
              'sixes': b['sixes'] ?? 0,
              'strikeRate': sr.toStringAsFixed(1),
              'isCaptain': playerIsCaptain[id] == true,
            });
          }
        }

        if (serverBowling.isNotEmpty) {
          final List<Map<String, dynamic>> currentFirst = [];
          final List<Map<String, dynamic>> others = [];
          for (final b in serverBowling.whereType<Map>()) {
            final id = int.tryParse(b['player_id']?.toString() ?? '') ?? 0;
            final econ =
                double.tryParse(b['economy_rate']?.toString() ?? '') ?? 0.0;
            final name = resolvePlayerName(id, b['name'], 'Bowler');
            final entry = <String, dynamic>{
              'name': name,
              'isCaptain': playerIsCaptain[id] == true,
              'wicketsRuns': '${b['wickets'] ?? 0}-${b['runs_conceded'] ?? 0}',
              'overs': b['overs']?.toString() ?? '0.0',
              'strikeRate': econ.toStringAsFixed(1),
            };
            if (id != 0 && id == currentBId) {
              currentBowlerName = name;
              currentFirst.add(entry);
            } else {
              others.add(entry);
            }
          }
          newBowlers
            ..clear()
            ..addAll(currentFirst)
            ..addAll(others);
        }

        final rawCurDeliveries =
            runtime?['current_over_deliveries'] as List<dynamic>?;
        final int curOver = runtime?['current_over'] ?? 0;
        List<String> thisOverBalls = [];
        if (rawCurDeliveries != null && rawCurDeliveries.isNotEmpty) {
          thisOverBalls = rawCurDeliveries.map(_deliveryLabel).toList();
        } else if (overBallsMap.containsKey(curOver) &&
            overBallsMap[curOver]!.isNotEmpty) {
          thisOverBalls = overBallsMap[curOver]!;
        } else if (overBallsMap.containsKey(curOver - 1) &&
            overBallsMap[curOver - 1]!.isNotEmpty) {
          thisOverBalls = overBallsMap[curOver - 1]!;
        } else if (currentOverBallsList.isNotEmpty) {
          thisOverBalls = currentOverBallsList.length > 6
              ? currentOverBallsList.sublist(currentOverBallsList.length - 6)
              : currentOverBallsList;
        } else {
          thisOverBalls = [];
        }

        final targetVal = rates is Map ? rates['target'] : runtime?['target'];
        final runsRequiredVal = rates is Map
            ? rates['runs_required']
            : runtime?['runs_required'];
        String displayRunRate = currentRunRate;
        if (targetVal != null && runsRequiredVal != null) {
          displayRunRate =
              '$currentRunRate  •  Target: $targetVal (Need $runsRequiredVal)';
        }

        String initials = teamAName
            .trim()
            .split(RegExp(r'\s+'))
            .map((e) => e.isNotEmpty ? e[0] : '')
            .take(2)
            .join()
            .toUpperCase();
        if (initials.isEmpty) initials = 'TM';

        if (!mounted) return;
        setState(() {
          _tournamentName = newTournamentName;
          _tournamentId = int.tryParse(tournament?['id']?.toString() ?? '');
          _matchData = Map<String, dynamic>.from(data as Map);
          _isLive =
              data['status'] == 2 ||
              data['status']?.toString() == '2' ||
              data['status_key']?.toString().toUpperCase() == 'LIVE';
          _availability = availability is Map
              ? availability['status']?.toString()
              : null;
          _location = newLocation;
          _roundLabel = newRoundLabel;
          _teamAName = teamAName;
          _teamAId = int.tryParse(teamAId?.toString() ?? '');
          _teamAInitials = initials;
          _teamARole = 'Batting';
          _teamBName = teamBName;
          _teamBId = int.tryParse(teamBId?.toString() ?? '');
          _teamBRole = 'Bowling';
          _battingScore = newScore;
          _overs = newOvers;
          _baseRunRate = currentRunRate;
          _currentRunRate = displayRunRate;
          _currentBowler = currentBowlerName;
          _thisOverBalls = thisOverBalls;
          _batsmen = newBatsmen;
          _bowlers = newBowlers;
        });
      } else if (mounted) {
        setState(
          () => _scoreError =
              (response?['message'] ??
                      response?['error'] ??
                      'Match score unavailable.')
                  .toString(),
        );
      }
    } catch (e) {
      debugPrint('Error fetching live score: $e');
      if (mounted) setState(() => _scoreError = 'Match score unavailable.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : {};

  Future<void> _fetchEngagement() async {
    try {
      final response = _map(
        await UserApis().getMatchEngagement(widget.matchId),
      );
      if (mounted && response['success'] == true) {
        setState(() => _engagement = _map(response['data']));
      }
    } catch (_) {
      // The match score remains usable when engagement is unavailable.
    }
  }

  String _reactionCount(String type) =>
      (_map(_map(_engagement['reactions'])[type])['count'] ?? 0).toString();

  Future<void> _toggleReaction(String type) async {
    if (_engagementBusy) return;
    final mine = _map(_map(_engagement['reactions'])[type])['mine'] == true;
    setState(() => _engagementBusy = true);
    try {
      final response = _map(
        await UserApis().setMatchReaction(
          widget.matchId,
          type: type,
          enabled: !mine,
        ),
      );
      if (!mounted) return;
      if (response['success'] == true) {
        setState(() => _engagement = _map(response['data']));
      } else {
        _showActionError(response);
      }
    } catch (_) {
      if (mounted) _showActionError({'message': 'Could not update reaction.'});
    } finally {
      if (mounted) setState(() => _engagementBusy = false);
    }
  }

  int? _hypePercent(int? teamId) {
    final teams = _map(_engagement['hype'])['teams'];
    if (teamId == null || teams is! List) return null;
    for (final team in teams) {
      if (team is Map &&
          int.tryParse(team['team_id']?.toString() ?? '') == teamId) {
        return int.tryParse(team['percentage']?.toString() ?? '');
      }
    }
    return null;
  }

  void _showActionError(Map<String, dynamic> response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          (response['message'] ?? response['error'] ?? 'Action unavailable.')
              .toString(),
        ),
      ),
    );
  }

  Future<void> _cheer() async {
    final teams = _map(_engagement['hype'])['teams'];
    if (teams is! List || teams.isEmpty) return;
    final selected = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A2230),
        title: const Text(
          'Cheer for a team',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final team in teams)
              if (team is Map)
                ListTile(
                  title: Text(
                    (team['name'] ?? 'Team').toString(),
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () => Navigator.pop(
                    context,
                    int.tryParse(team['team_id']?.toString() ?? ''),
                  ),
                ),
          ],
        ),
      ),
    );
    if (selected == null || _engagementBusy) return;
    setState(() => _engagementBusy = true);
    try {
      final response = _map(
        await UserApis().cheerMatchTeam(widget.matchId, selected),
      );
      if (!mounted) return;
      if (response['success'] == true) {
        setState(() => _engagement = _map(response['data']));
      } else {
        _showActionError(response);
      }
    } catch (_) {
      if (mounted) _showActionError({'message': 'Could not record cheer.'});
    } finally {
      if (mounted) setState(() => _engagementBusy = false);
    }
  }

  Future<void> _openStadiumCheckIn(BuildContext context) async {
    final checkIn = _map(_engagement['check_in']);
    final venue = _map(checkIn['venue']);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A2230),
        title: const Text(
          'Stadium Check In',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '${venue['name'] ?? _location}\n${checkIn['mine'] == true ? 'You are checked in.' : 'Check in is self reported.'}',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Close'),
          ),
          if (checkIn['mine'] != true)
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Check in'),
            ),
        ],
      ),
    );
    if (confirmed != true || _engagementBusy) return;
    setState(() => _engagementBusy = true);
    try {
      final response = _map(await UserApis().checkInMatch(widget.matchId));
      if (!mounted) return;
      if (response['success'] == true) {
        setState(() => _engagement = _map(response['data']));
      } else {
        _showActionError(response);
      }
    } catch (_) {
      if (mounted) _showActionError({'message': 'Could not check in.'});
    } finally {
      if (mounted) setState(() => _engagementBusy = false);
    }
  }

  void _openPredictorLeaderboard(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => IntegratedPredictorLeaderboardScreen(
          matchId: widget.matchId,
          title: _tournamentName,
        ),
      ),
    );
  }

  void _openPredictorSheet(BuildContext context) {
    IntegratedPredictionSheet.show(context, widget.matchId);
  }

  // ───────────────────────── Header ─────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        children: [
          GlassBackButton(onTap: () => Navigator.of(context).pop()),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tournamentName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      _roundLabel,
                      style: const TextStyle(
                        color: Color(0xFF2ECC71),
                        fontSize: 12,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.circle, size: 5, color: Colors.white38),
                    ),
                    const Icon(
                      Icons.location_on_outlined,
                      color: Colors.white54,
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        _location,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      controller: _tabController,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      dividerColor: Colors.white12,
      indicatorSize: TabBarIndicatorSize.label,
      indicator: const UnderlineTabIndicator(
        borderSide: BorderSide(color: Color(0xFFF2A500), width: 3),
      ),
      labelColor: Colors.white,
      unselectedLabelColor: Colors.white54,
      labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      unselectedLabelStyle: const TextStyle(fontSize: 15),
      tabs: [
        Tab(
          child: Row(
            children: const [
              Icon(Icons.circle, color: Colors.red, size: 10),
              SizedBox(width: 8),
              Text('Live'),
            ],
          ),
        ),
        for (final t in _tabs.skip(1)) Tab(text: t),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authBackgroundBottom,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.authBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              if (!_isLive)
                CaptainAction(
                  key: ValueKey(widget.matchId),
                  matchId: widget.matchId,
                  score: _matchData,
                  refreshParent: _fetchLiveScore,
                ),
              const SizedBox(height: 8),
              _buildTabBar(),
              if (_isLoading)
                const LinearProgressIndicator(
                  color: AppColors.primary,
                  backgroundColor: Colors.transparent,
                  minHeight: 2,
                ),
              if (_scoreError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _scoreError!,
                          style: const TextStyle(
                            color: Colors.orangeAccent,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _fetchLiveScore,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshCurrent,
                  color: AppColors.primary,
                  backgroundColor: AppColors.authBackgroundBottom,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      LiveTab(
                        roundLabel: _roundLabel,
                        teamAName: _teamAName,
                        teamARole: _teamARole,
                        teamBName: _teamBName,
                        teamBRole: _teamBRole,
                        teamAInitials: _teamAInitials,
                        teamAColor: _teamAColor,
                        battingScore: _battingScore,
                        overs: _overs,
                        currentRunRate: _currentRunRate,
                        currentBowler: _currentBowler,
                        thisOverBalls: _thisOverBalls,
                        batsmen: _batsmen,
                        bowlers: _bowlers,
                        likeCount: _reactionCount('LIKE'),
                        fireCount: _reactionCount('FIRE'),
                        onLike: () => _toggleReaction('LIKE'),
                        onFire: () => _toggleReaction('FIRE'),
                        onCheer: _cheer,
                        onViewFixtures: _tournamentId == null
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => TournamentFixturesScreen(
                                      tournamentId: _tournamentId!,
                                      tournamentName: _tournamentName,
                                    ),
                                  ),
                                );
                              },
                        teamAPercent: _hypePercent(_teamAId),
                        teamBPercent: _hypePercent(_teamBId),
                        availability: _availability,
                        onStadiumCheckIn: () => _openStadiumCheckIn(context),
                        onPredictorLeaderboard: () =>
                            _openPredictorLeaderboard(context),
                        onPredictorSheet: () => _openPredictorSheet(context),
                      ),

                      MatchScorecardPanel(
                        matchId: widget.matchId,
                        scoreData: _matchData,
                      ),
                      MatchInfoPanel(matchData: _matchData),
                      MatchStatsPanel(
                        matchId: widget.matchId,
                        tournamentId: _tournamentId,
                      ),
                      MatchGraphPanel(
                        matchId: widget.matchId,
                        availability: _availability,
                      ),
                      MatchCommentaryPanel(
                        matchId: widget.matchId,
                        availability: _availability,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
