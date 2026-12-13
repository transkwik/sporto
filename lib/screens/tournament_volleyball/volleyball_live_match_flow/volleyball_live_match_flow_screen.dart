import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import '../../Matches/predictor_leaderboard_screen.dart';
import '../../Matches/stadium_check_in_screen.dart';
import '../../Matches/widgets/fan_reactions_row.dart';
import '../../Matches/widgets/outline_action_button.dart';
import '../../Matches/widgets/predict_earn_card.dart';
import '../dummy_volleyball_data.dart';
import '../live_match_volleyball/volleyball_scorecard_tab.dart';
import '../live_match_volleyball/volleyball_states_tab.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';
import '../tournament_overview_volleyball/volleyball_tournament_overview_screen.dart';
import 'volleyball_commentary_tab.dart';
import 'volleyball_graph_tab.dart';
import 'volleyball_match_player_detail_screen.dart';
import 'volleyball_predict_win_screen.dart';

/// Volleyball Live Match Flow screen opened from [VolleyballLiveMatchFlowCard]
/// in the Matches bottom-navigation tab.
///
/// Reuses [VolleyballScorecardTab], [VolleyballStatesTab], [GraphPage],
/// [CommentaryPage], [FanReactionsRow], [PredictEarnCard],
/// [OutlineActionButton], [StadiumCheckInScreen], and
/// [PredictorLeaderboardScreen].
class VolleyballLiveMatchFlowScreen extends StatefulWidget {
  const VolleyballLiveMatchFlowScreen({
    super.key,
    required this.item,
    this.initialTab = 1,
  });

  final VolleyballMatchItem item;

  /// 0 = Info, 1 = Live (default), 2 = Scorecard, 3 = States, 4 = Graph, 5 = Commentary
  final int initialTab;

  @override
  State<VolleyballLiveMatchFlowScreen> createState() =>
      _VolleyballLiveMatchFlowScreenState();
}

class _VolleyballLiveMatchFlowScreenState
    extends State<VolleyballLiveMatchFlowScreen> {
  static const List<String> _tabs = [
    'Info',
    'Live',
    'Scorecard',
    'States',
    'Graph',
    'Commentary',
  ];

  late int _selectedTab = widget.initialTab;
  int _selectedRosterTeam = 0; // 0 = Teams 1, 1 = Teams 2
  bool _liked = false;
  bool _fired = false;
  int _likeCount = 1200;
  int _fireCount = 543;

  late final List<VolleyballMatchPlayerData> _team1Roster = [
    VolleyballMatchPlayerData(
      fullName: 'Shravan Prajapati',
      shortName: 'Shravan P. (C)',
      playerId: '#P-0101',
      teamName: widget.item.teamA,
      role: 'Captain · Outside Hitter',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Rohit Sharma',
      shortName: 'Rohit S.',
      playerId: '#P-0102',
      teamName: widget.item.teamA,
      role: 'Setter',
      matches: 6,
      mvpPts: 172,
      wins: 6,
      points: '4',
      kills: '3/7',
      attackEff: '42.9%',
      aces: '2',
      serveErrors: '0',
      blocks: '1',
      digs: '8',
      assists: '28',
      recAccuracy: '94.0%',
      mvpTotal: '64.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Kiran Babu',
      shortName: 'Kiran B.',
      playerId: '#P-0103',
      teamName: widget.item.teamA,
      role: 'Middle Blocker',
      matches: 5,
      mvpPts: 158,
      wins: 5,
      points: '6',
      kills: '4/8',
      attackEff: '50.0%',
      aces: '1',
      serveErrors: '1',
      blocks: '3',
      digs: '4',
      assists: '6',
      recAccuracy: '88.0%',
      mvpTotal: '58.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Suresh M.',
      shortName: 'Suresh M.',
      playerId: '#P-0104',
      teamName: widget.item.teamA,
      role: 'Opposite Hitter',
      matches: 6,
      mvpPts: 141,
      wins: 6,
      points: '5',
      kills: '4/9',
      attackEff: '44.4%',
      aces: '1',
      serveErrors: '1',
      blocks: '2',
      digs: '5',
      assists: '9',
      recAccuracy: '91.0%',
      mvpTotal: '52.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Vamsi T.',
      shortName: 'Vamsi T.',
      playerId: '#P-0105',
      teamName: widget.item.teamA,
      role: 'Libero',
      matches: 6,
      mvpPts: 134,
      wins: 6,
      points: '2',
      kills: '1/3',
      attackEff: '33.3%',
      aces: '0',
      serveErrors: '0',
      blocks: '0',
      digs: '14',
      assists: '12',
      recAccuracy: '97.5%',
      mvpTotal: '49.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Naveen R.',
      shortName: 'Naveen R.',
      playerId: '#P-0106',
      teamName: widget.item.teamA,
      role: 'Outside Hitter',
      matches: 5,
      mvpPts: 120,
      wins: 5,
      points: '3',
      kills: '2/6',
      attackEff: '33.3%',
      aces: '1',
      serveErrors: '1',
      blocks: '1',
      digs: '7',
      assists: '5',
      recAccuracy: '90.0%',
      mvpTotal: '41.0',
    ),
  ];

  late final List<VolleyballMatchPlayerData> _team2Roster = [
    VolleyballMatchPlayerData(
      fullName: 'Arjun Kumar',
      shortName: 'Arjun K. (C)',
      playerId: '#P-0201',
      teamName: widget.item.teamB,
      role: 'Captain · Outside Hitter',
      matches: 6,
      mvpPts: 186,
      wins: 5,
      points: '7',
      kills: '5/11',
      attackEff: '45.5%',
      aces: '2',
      serveErrors: '1',
      blocks: '2',
      digs: '6',
      assists: '14',
      recAccuracy: '92.0%',
      mvpTotal: '68.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Nikhil Rao',
      shortName: 'Nikhil R.',
      playerId: '#P-0202',
      teamName: widget.item.teamB,
      role: 'Setter',
      matches: 6,
      mvpPts: 160,
      wins: 5,
      points: '3',
      kills: '2/5',
      attackEff: '40.0%',
      aces: '1',
      serveErrors: '1',
      blocks: '1',
      digs: '9',
      assists: '24',
      recAccuracy: '93.5%',
      mvpTotal: '59.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Pradeep Goud',
      shortName: 'Pradeep G.',
      playerId: '#P-0203',
      teamName: widget.item.teamB,
      role: 'Middle Blocker',
      matches: 5,
      mvpPts: 138,
      wins: 4,
      points: '4',
      kills: '3/7',
      attackEff: '42.9%',
      aces: '0',
      serveErrors: '1',
      blocks: '3',
      digs: '4',
      assists: '4',
      recAccuracy: '86.0%',
      mvpTotal: '47.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Mahesh Reddy',
      shortName: 'Mahesh R.',
      playerId: '#P-0204',
      teamName: widget.item.teamB,
      role: 'Opposite Hitter',
      matches: 5,
      mvpPts: 129,
      wins: 4,
      points: '4',
      kills: '3/8',
      attackEff: '37.5%',
      aces: '1',
      serveErrors: '2',
      blocks: '1',
      digs: '5',
      assists: '6',
      recAccuracy: '88.0%',
      mvpTotal: '44.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Deepak Verma',
      shortName: 'Deepak V.',
      playerId: '#P-0205',
      teamName: widget.item.teamB,
      role: 'Libero',
      matches: 6,
      mvpPts: 118,
      wins: 5,
      points: '1',
      kills: '0/2',
      attackEff: '0.0%',
      aces: '0',
      serveErrors: '0',
      blocks: '0',
      digs: '13',
      assists: '10',
      recAccuracy: '95.0%',
      mvpTotal: '42.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Teja Naidu',
      shortName: 'Teja N.',
      playerId: '#P-0206',
      teamName: widget.item.teamB,
      role: 'Outside Hitter',
      matches: 4,
      mvpPts: 105,
      wins: 3,
      points: '2',
      kills: '2/6',
      attackEff: '33.3%',
      aces: '0',
      serveErrors: '1',
      blocks: '1',
      digs: '5',
      assists: '4',
      recAccuracy: '89.0%',
      mvpTotal: '36.0',
    ),
  ];

  late final List<Map<String, String>> _rallyLog = [
    {
      'title': 'Shravan Prajapati (C) scores',
      'subtitle': '${widget.item.teamB}  ·  6:00 PM',
      'score': '2 - 0',
    },
    {
      'title': 'Arjun K. (C) scores',
      'subtitle': '${widget.item.teamA}  ·  6:00 PM',
      'score': '1 - 0',
    },
    {
      'title': 'Timeout',
      'subtitle': '${widget.item.teamA}  ·  6:00 PM',
      'score': '0 - 0',
    },
    {
      'title': 'Timeout',
      'subtitle': '${widget.item.teamB}  ·  6:00 PM',
      'score': '0 - 0',
    },
  ];

  String _formatCount(int value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}k';
    }
    return '$value';
  }

  void _showNotice(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF232833),
        ),
      );
  }

  void _openPlayerDetail(VolleyballMatchPlayerData player) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballMatchPlayerDetailScreen(
          player: player,
          match: widget.item,
        ),
      ),
    );
  }

  void _openStadiumCheckIn() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StadiumCheckInScreen(
          tournamentName: widget.item.tournamentTitle,
          location: widget.item.venue,
          roundLabel: widget.item.roundLabel,
          teamAName: widget.item.teamA,
          teamBName: widget.item.teamB,
          teamARole: 'Sets Won: ${widget.item.setsWonA}',
          teamBRole: 'Sets Won: ${widget.item.setsWonB}',
        ),
      ),
    );
  }

  void _openLeaderboard() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PredictorLeaderboardScreen(
          tournamentName: widget.item.tournamentTitle,
          location: widget.item.venue,
        ),
      ),
    );
  }

  void _openFullBracket() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballTournamentOverviewScreen(item: widget.item),
      ),
    );
  }

  void _openPredictAndWin({int initialTab = 0}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballPredictWinScreen(
          item: widget.item,
          scoreboardCard: _buildScoreboardCard(showFooter: true),
          initialTab: initialTab,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VbColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 12),
            _buildTabBar(),
            const Divider(color: Color(0xFF1E232D), height: 1),
            Expanded(child: _buildActiveTab()),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveTab() {
    switch (_selectedTab) {
      case 0:
        return _buildInfoTab();
      case 1:
        return _buildLiveTab();
      case 2:
        return VolleyballScorecardTab(
          item: widget.item,
          scoreboardCard: _buildScoreboardCard(showFooter: true),
        );
      case 3:
        return VolleyballStatesTab(
          item: widget.item,
          scoreboardCard: _buildScoreboardCard(showFooter: true),
        );
      case 4:
        return VolleyballGraphTab(
          item: widget.item,
          scoreboardCard: _buildScoreboardCard(showFooter: true),
        );
      case 5:
        return VolleyballCommentaryTab(
          item: widget.item,
          scoreboardCard: _buildScoreboardCard(showFooter: true),
        );
      default:
        return _buildLiveTab();
    }
  }

  // ---------------------------------------------------------------------------
  // HEADER & TAB BAR
  // ---------------------------------------------------------------------------

  Widget _buildHeader() {
    final m = widget.item;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          GlassBackButton(onTap: () => Navigator.of(context).pop()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Live Match',
                  style: vbText(17, weight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${m.matchCode} · ',
                        style: vbText(11.5, color: Colors.white54),
                      ),
                      TextSpan(
                        text: m.roundLabel,
                        style: vbText(
                          11.5,
                          color: VbColors.green,
                          weight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: ' · ${m.tournamentTitle}',
                        style: vbText(11.5, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 22),
        itemBuilder: (context, index) {
          final selected = _selectedTab == index;
          final isLiveTab = index == 1;
          return GestureDetector(
            onTap: () => setState(() => _selectedTab = index),
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLiveTab) ...[
                      const VbLiveDot(size: 7),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      _tabs[index],
                      style: vbText(
                        13.5,
                        color: selected ? Colors.white : Colors.white54,
                        weight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 2.5,
                  width: selected ? 44 : 0,
                  decoration: BoxDecoration(
                    color: AppColors.amberAccent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SHARED SCOREBOARD CARD
  // ---------------------------------------------------------------------------

  Widget _buildScoreboardCard({required bool showFooter}) {
    final m = widget.item;
    final statusBanner = m.statusNote.isNotEmpty
        ? m.statusNote
        : '${vbShortName(m.teamA)} score ${m.currentSetScoreA}';

    return Container(
      decoration: BoxDecoration(
        color: VbColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF432A20),
                  Color(0xFF1D3122),
                  Color(0xFF162D20),
                ],
              ),
              borderRadius: showFooter
                  ? const BorderRadius.vertical(top: Radius.circular(19))
                  : BorderRadius.circular(19),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Team A
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.teamA,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: vbText(
                          13.5,
                          color: VbColors.green,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${m.currentSetScoreA} / ${m.targetSetPoints} Sets',
                        style: vbText(11, color: Colors.white60),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${m.setsWonA}',
                        style: vbText(
                          34,
                          color: VbColors.green,
                          weight: FontWeight.w800,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    'Vs',
                    style: vbText(12.5, color: Colors.white60),
                  ),
                ),
                // Team B
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        m.teamB,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: vbText(
                          13.5,
                          color: AppColors.amberAccent,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${m.currentSetScoreB} / ${m.targetSetPoints} Sets',
                        style: vbText(11, color: Colors.white60),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (m.servingTeamB) ...[
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: VbColors.magenta
                                        .withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.sports_volleyball_rounded,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        'Serving',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: vbText(
                                          10.5,
                                          color: VbColors.magenta,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Text(
                            '${m.setsWonB}',
                            style: vbText(
                              34,
                              color: AppColors.amberAccent,
                              weight: FontWeight.w800,
                              height: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (showFooter) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: Text(
                statusBanner,
                textAlign: TextAlign.center,
                style: vbText(
                  12,
                  color: AppColors.amberAccent,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Row(
                children: [
                  Text(
                    'Rfr: ',
                    style: vbText(11.5, color: Colors.white54),
                  ),
                  Text(
                    m.refereeName,
                    style: vbText(11.5, weight: FontWeight.w700),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (int i = 0; i < m.setScores.length; i++) ...[
                            if (i > 0) const SizedBox(width: 6),
                            _buildSetScorePill(
                              m.setScores[i],
                              completed: i < m.completedSetsCount,
                              active: i == m.completedSetsCount,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSetScorePill(
    String label, {
    required bool completed,
    required bool active,
  }) {
    final bg = completed
        ? const Color(0xFF1EB96A)
        : active
            ? const Color(0xFF2B3448)
            : const Color(0xFF1A202D);
    final fg = completed
        ? Colors.white
        : active
            ? Colors.white
            : Colors.white38;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: vbText(10.5, color: fg, weight: FontWeight.w700),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // LIVE TAB (Screenshot 3)
  // ---------------------------------------------------------------------------

  Widget _buildLiveTab() {
    final m = widget.item;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        _buildScoreboardCard(showFooter: true),
        const SizedBox(height: 16),
        _buildRallyLogCard(),
        const SizedBox(height: 18),
        Text(
          'Fan Reactions',
          style: vbText(14, color: Colors.white70, weight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        FanReactionsRow(
          likeCount: _formatCount(_likeCount),
          fireCount: _formatCount(_fireCount),
          onLike: () => setState(() {
            _liked = !_liked;
            _likeCount += _liked ? 1 : -1;
          }),
          onFire: () => setState(() {
            _fired = !_fired;
            _fireCount += _fired ? 1 : -1;
          }),
          onShare: () => _showNotice('Shared ${m.teamA} vs ${m.teamB}'),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => _openPredictAndWin(),
          child: PredictEarnCard(
            teamAName: m.teamA,
            teamBName: m.teamB,
            points: '+25 pts',
            onPickTeamA: () => _openPredictAndWin(),
            onPickTeamB: () => _openPredictAndWin(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlineActionButton(
                label: 'Stadium & Check In',
                onTap: _openStadiumCheckIn,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlineActionButton(
                label: 'Predictor Leaderboard',
                onTap: _openLeaderboard,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: _openFullBracket,
          child: Container(
            width: double.infinity,
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: vbCardDecoration(radius: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'View full bracket',
                  style: vbText(14, color: Colors.white70),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.amberAccent,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRallyLogCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Rally Log',
                style: vbText(
                  14.5,
                  color: VbColors.blue,
                  weight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '3 points',
                style: vbText(12.5, color: Colors.white60),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < _rallyLog.length; i++) ...[
            if (i > 0)
              Divider(
                color: Colors.white.withValues(alpha: 0.06),
                height: 18,
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _rallyLog[i]['title']!,
                        style: vbText(13.5, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _rallyLog[i]['subtitle']!,
                        style: vbText(11.5, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _rallyLog[i]['score']!,
                  style: vbText(
                    13.5,
                    color: i < 2 ? Colors.white : Colors.white54,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // INFO TAB (Screenshot 4)
  // ---------------------------------------------------------------------------

  Widget _buildInfoTab() {
    final m = widget.item;
    final activeRoster =
        _selectedRosterTeam == 0 ? _team1Roster : _team2Roster;
    final activeTeamName = _selectedRosterTeam == 0 ? m.teamA : m.teamB;

    final checklist = [
      'Match-start OTP verified by ${m.refereeName}',
      'Both rosters confirmed present',
      'Toss: ${m.teamB} called Heads, coin landed Tails · ${m.teamA} won',
      '${m.teamA} chose to serve first · Left court',
      'Lineup confirmed · scoring started',
      'Result confirmed & submitted (scoring locked)',
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        _buildScoreboardCard(showFooter: false),
        const SizedBox(height: 14),
        _buildPredictAndWinButton(),
        const SizedBox(height: 14),
        _buildInfoHeroCard(m),
        const SizedBox(height: 14),
        _buildScheduleFormatCard(),
        const SizedBox(height: 14),
        _buildRefereeCard(),
        const SizedBox(height: 14),
        _buildTeamRosterCard(activeTeamName, activeRoster),
        const SizedBox(height: 14),
        _buildTournamentDetailsCard(),
        const SizedBox(height: 14),
        _buildSponsoredByCard(),
        const SizedBox(height: 14),
        _buildRefereeChecklistCard(checklist),
      ],
    );
  }

  Widget _buildPredictAndWinButton() {
    return GestureDetector(
      onTap: () => _openPredictAndWin(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: AppColors.predictCardGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.amberAccent.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.amberAccent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                color: AppColors.amberAccent,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Predict & Win',
                    style: vbText(14.5, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Predict live rallies, sets & match winner to earn points',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(11.5, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppColors.bannerGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Play',
                style: vbText(12, weight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoHeroCard(VolleyballMatchItem m) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF23192D), Color(0xFF171622)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Community Tournament',
                  style: vbText(
                    11.5,
                    color: AppColors.amberAccent,
                    weight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: '  ·  LOCAL QUALIFIER',
                  style: vbText(11, color: Colors.white54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            m.tournamentTitle.toUpperCase(),
            style: vbText(17, weight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Presented by: ',
                  style: vbText(12, color: Colors.white54),
                ),
                TextSpan(
                  text: 'CoolBreeze Beverages',
                  style: vbText(
                    12,
                    color: VbColors.blue,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'KPHB Indoor Stadium',
            style: vbText(13.5, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: VbColors.green,
                size: 14,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'ABC Sports Arena, Madhapur, ${m.venue}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: vbText(11.5, color: Colors.white60),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.amberAccent.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: VbColors.green,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '8.4 km',
                      style: vbText(11, weight: FontWeight.w700),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.near_me_rounded,
                      size: 12,
                      color: AppColors.amberAccent,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleFormatCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF15161B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.amberAccent.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ScheduleMetaCol(value: 'Mon, 13 Oct', label: 'Date'),
          ),
          Expanded(
            child: _ScheduleMetaCol(value: '5:00 PM', label: 'Start Time'),
          ),
          Expanded(
            child: _ScheduleMetaCol(value: '6-A-Side', label: 'Format'),
          ),
        ],
      ),
    );
  }

  Widget _buildRefereeCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF251727), Color(0xFF1B1420)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          const VbLogoBox(initials: 'SR', size: 42, radius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Referee',
                  style: vbText(11.5, color: Colors.white54),
                ),
                const SizedBox(height: 2),
                Text(
                  'Suresh Reddy',
                  style: vbText(
                    14.5,
                    color: VbColors.magenta,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamRosterCard(
    String teamName,
    List<VolleyballMatchPlayerData> roster,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _RosterTabChip(
                label: 'Teams 1',
                selected: _selectedRosterTeam == 0,
                onTap: () => setState(() => _selectedRosterTeam = 0),
              ),
              const SizedBox(width: 18),
              _RosterTabChip(
                label: 'Teams 2',
                selected: _selectedRosterTeam == 1,
                onTap: () => setState(() => _selectedRosterTeam = 1),
              ),
            ],
          ),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 18),
          Text(
            teamName,
            style: vbText(
              14.5,
              color: VbColors.magenta,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < roster.length; i++)
            GestureDetector(
              onTap: () => _openPlayerDetail(roster[i]),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF171C27),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: vbText(11.5, color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 10),
                    VbLogoBox(
                      initials: vbInitials(roster[i].fullName),
                      size: 34,
                      radius: 8,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        roster[i].shortName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: vbText(13.5, weight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '· · ·',
                      style: vbText(12, color: Colors.white38),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: VbColors.blue,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTournamentDetailsCard() {
    final divider = Divider(
      color: Colors.white.withValues(alpha: 0.06),
      height: 18,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tournament Details',
            style: vbText(13, color: Colors.white60, weight: FontWeight.w600),
          ),
          divider,
          const _InfoKvRow(label: 'Ball Type', value: 'Natural Leather'),
          const _InfoKvRow(label: 'Sets Per Match', value: '3 Sets'),
          const _InfoKvRow(label: 'Points Per Set', value: '25 Points'),
          const _InfoKvRow(label: 'Players Per Team', value: '6 Players'),
          const _InfoKvRow(label: 'Number of Teams', value: '16 Teams'),
          divider,
          const _InfoKvRow(label: 'Match Duration (mins)', value: '30 mins'),
          const _InfoKvRow(
            label: 'Break Between Matches (mins)',
            value: '5 mins',
          ),
          const _InfoKvRow(label: 'Lunch Break', value: '05:30 - 05:45'),
          divider,
          const _InfoKvRow(label: 'Registration Fee', value: '₹400'),
        ],
      ),
    );
  }

  Widget _buildSponsoredByCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sponsored by:',
            style: vbText(13, color: Colors.white60, weight: FontWeight.w600),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 18),
          Text('Presented by', style: vbText(11, color: Colors.white54)),
          const SizedBox(height: 2),
          Text(
            'CoolBreeze Beverages',
            style: vbText(13.5, weight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text('Co-Sponsored by', style: vbText(11, color: Colors.white54)),
          const SizedBox(height: 2),
          Text(
            'Apex Indoor Sports',
            style: vbText(13.5, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildRefereeChecklistCard(List<String> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Referee checklist',
            style: vbText(13, color: Colors.white60, weight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          for (final line in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_rounded,
                      color: VbColors.green,
                      size: 15,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line,
                      style: vbText(12.5, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ScheduleMetaCol extends StatelessWidget {
  const _ScheduleMetaCol({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: vbText(
            13,
            color: AppColors.amberAccent,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: vbText(11, color: Colors.white54),
        ),
      ],
    );
  }
}

class _RosterTabChip extends StatelessWidget {
  const _RosterTabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: vbText(
              13,
              color: selected ? VbColors.blue : Colors.white54,
              weight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 2,
            width: selected ? 44 : 0,
            color: VbColors.blue,
          ),
        ],
      ),
    );
  }
}

class _InfoKvRow extends StatelessWidget {
  const _InfoKvRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: vbText(12.5, color: Colors.white60),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: vbText(12.5, color: Colors.white, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
