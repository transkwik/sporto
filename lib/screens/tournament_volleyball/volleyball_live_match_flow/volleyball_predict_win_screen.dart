import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import '../../Matches/predictor_leaderboard_screen.dart';
import '../../Matches/stadium_check_in_screen.dart';
import '../../Matches/widgets/outline_action_button.dart';
import '../dummy_volleyball_data.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';
import '../tournament_overview_volleyball/volleyball_tournament_overview_screen.dart';
import 'volleyball_predict_win_tabs.dart';

/// Full "Predict & Win" screen for Volleyball Live Matches, opened from the
/// Predict & Win button in the Live Info tab (or Predict & Earn card in Live).
///
/// Tabs: Live, Match, Leaderboard, My Picks.
class VolleyballPredictWinScreen extends StatefulWidget {
  const VolleyballPredictWinScreen({
    super.key,
    required this.item,
    required this.scoreboardCard,
    this.initialTab = 0,
  });

  final VolleyballMatchItem item;
  final Widget scoreboardCard;
  final int initialTab;

  @override
  State<VolleyballPredictWinScreen> createState() =>
      _VolleyballPredictWinScreenState();
}

class _VolleyballPredictWinScreenState
    extends State<VolleyballPredictWinScreen> {
  static const List<String> _tabs = [
    'Live',
    'Match',
    'Leaderboard',
    'My Picks',
  ];

  static const List<String> _playerChoices = [
    'Shravan Prajapati (HH)',
    'Rohit S. (HH)',
    'Kiran B. (HH)',
    'Suresh M. (HH)',
    'Arjun K. (WW)',
    'Nikhil Rao (WW)',
  ];

  late int _selectedTab = widget.initialTab.clamp(0, _tabs.length - 1);
  int _pointsEarned = 0;

  // Live tab selections
  int _tossPick = 0;
  int _matchWinnerPick = 1;
  int? _totalSetsPick;
  int _firstSetA = 25;
  int _firstSetB = 23;
  String? _highestScorerPick;
  String? _mostRallyPick;
  String? _mostServesPick;
  String? _matchMvpPick;

  // Match tab selections
  int _nextPointWinnerPick = 0;
  int _nextPointTypeTeamPick = 0;
  String? _nextPointScorerPick;
  int _typeOfNextPointPick = 0;
  int _selectedSetChip = 1; // G2 Open
  int _setWinnerPick = 0;
  int? _setDeucePick;

  final Set<String> _submittedCards = {};

  final List<VbPredictPick> _myPicks = [
    const VbPredictPick(
      title: 'Set Deuce · G1',
      subtitle: 'Pick No · G1 not played',
      status: 'Cancelled',
      points: 0,
      codeAndTime: 'VVP-108833 · 22 Nov 3:39 pm',
      isDeuce: true,
    ),
    const VbPredictPick(
      title: 'Set Winner · G1',
      subtitle: 'Pick HH · G1 not played',
      status: 'Cancelled',
      points: 0,
      codeAndTime: 'VVP-108833 · 22 Nov 3:39 pm',
    ),
    const VbPredictPick(
      title: 'Set Deuce · G5',
      subtitle: 'Pick HH · No (20-25)',
      status: 'Lost',
      points: 0,
      codeAndTime: 'VVP-108833 · 22 Nov 3:39 pm',
      isDeuce: true,
      canDispute: true,
    ),
    const VbPredictPick(
      title: 'Set Winner · G5',
      subtitle: 'Pick HH · No (20-25)',
      status: 'Lost',
      points: 0,
      codeAndTime: 'VVP-108833 · 22 Nov 3:39 pm',
      canDispute: true,
    ),
  ];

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

  void _submitPick({
    required String cardId,
    required String title,
    required String pickSummary,
    required int pts,
    bool isDeuce = false,
  }) {
    setState(() {
      _submittedCards.add(cardId);
      _pointsEarned += pts;
      _myPicks.insert(
        0,
        VbPredictPick(
          title: title,
          subtitle: 'Pick $pickSummary',
          status: 'Pending',
          points: pts,
          codeAndTime: 'VVP-108901 · Just now',
          isDeuce: isDeuce,
        ),
      );
    });
    _showNotice('$title submitted (+$pts pts potential)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VbColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Column(
                        children: [
                          widget.scoreboardCard,
                          const SizedBox(height: 12),
                          _buildStatsSummaryStrip(),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: _buildTabBar()),
                ],
                body: _buildTabBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBody() {
    switch (_selectedTab) {
      case 0:
        return _buildLivePredictionsTab();
      case 1:
        return _buildMatchPredictionsTab();
      case 2:
        return VbPredictLeaderboardTab(item: widget.item);
      case 3:
        return VbPredictMyPicksTab(
          picks: _myPicks,
          pointsEarned: _pointsEarned,
          onRaiseDispute: (pick) =>
              _showNotice('Dispute submitted for ${pick.title}'),
        );
      default:
        return _buildLivePredictionsTab();
    }
  }

  // ---------------------------------------------------------------------------
  // HEADER, SUMMARY STRIP & TAB BAR
  // ---------------------------------------------------------------------------

  Widget _buildHeader() {
    final m = widget.item;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          GlassBackButton(onTap: () => Navigator.of(context).pop()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Predict & Win',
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

  Widget _buildStatsSummaryStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF101918),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VbColors.green.withValues(alpha: 0.14)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _SummaryMetric(
                value: '$_pointsEarned',
                label: 'Points Earned',
                color: VbColors.green,
              ),
            ),
            VerticalDivider(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
            Expanded(
              child: _SummaryMetric(
                value: _pointsEarned > 0 ? '#4' : '-',
                label: 'Match Rank of 0',
                color: AppColors.amberAccent,
              ),
            ),
            VerticalDivider(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
            Expanded(
              child: _SummaryMetric(
                value: '${373 + _pointsEarned}',
                label: 'Tournament Pts',
                color: VbColors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Column(
      children: [
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _tabs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 24),
            itemBuilder: (context, index) {
              final selected = _selectedTab == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedTab = index),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (index == 0) ...[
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
        ),
        const Divider(color: Color(0xFF1E232D), height: 1),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 0: LIVE PREDICTIONS (Image 5)
  // ---------------------------------------------------------------------------

  Widget _buildLivePredictionsTab() {
    final m = widget.item;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        VbPredictionCard(
          icon: Icons.bolt_rounded,
          iconColor: AppColors.amberAccent,
          title: 'Toss Winner',
          subtitle: 'Which team will win the toss?',
          pointsLabel: '+5 pts',
          canSubmit: true,
          submitted: _submittedCards.contains('toss'),
          onSkip: () => _showNotice('Skipped Toss Winner'),
          onSubmit: () => _submitPick(
            cardId: 'toss',
            title: 'Toss Winner',
            pickSummary: _tossPick == 0 ? m.teamA : m.teamB,
            pts: 5,
          ),
          child: _buildTeamChoiceRow(
            selected: _tossPick,
            accentA: VbColors.green,
            accentB: AppColors.amberAccent,
            onSelect: (v) => setState(() => _tossPick = v),
          ),
        ),
        VbPredictionCard(
          icon: Icons.emoji_events_rounded,
          iconColor: AppColors.amberAccent,
          title: 'Match Winner',
          subtitle: 'Which team will win the match?',
          pointsLabel: '+20 pts',
          canSubmit: true,
          submitted: _submittedCards.contains('match_winner'),
          onSkip: () => _showNotice('Skipped Match Winner'),
          onSubmit: () => _submitPick(
            cardId: 'match_winner',
            title: 'Match Winner',
            pickSummary: _matchWinnerPick == 0 ? m.teamA : m.teamB,
            pts: 20,
          ),
          child: _buildTeamChoiceRow(
            selected: _matchWinnerPick,
            accentA: VbColors.green,
            accentB: AppColors.amberAccent,
            onSelect: (v) => setState(() => _matchWinnerPick = v),
          ),
        ),
        VbPredictionCard(
          icon: Icons.grid_view_rounded,
          iconColor: VbColors.blue,
          title: 'Total Sets',
          subtitle: 'How many sets will be played in this match?',
          pointsLabel: '+10 pts',
          canSubmit: _totalSetsPick != null,
          submitted: _submittedCards.contains('total_sets'),
          onSkip: () => _showNotice('Skipped Total Sets'),
          onSubmit: () => _submitPick(
            cardId: 'total_sets',
            title: 'Total Sets',
            pickSummary: '${(_totalSetsPick ?? 0) + 3} sets',
            pts: 10,
          ),
          child: Row(
            children: [
              for (int i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _ChoicePill(
                    label: '${i + 3} sets',
                    selected: _totalSetsPick == i,
                    onTap: () => setState(() => _totalSetsPick = i),
                  ),
                ),
              ],
            ],
          ),
        ),
        VbPredictionCard(
          icon: Icons.scoreboard_outlined,
          iconColor: Colors.white70,
          title: 'First Set Exact Score',
          subtitle: 'What will be the final score of the 1st set?',
          pointsLabel: '+10 pts',
          canSubmit: true,
          submitted: _submittedCards.contains('first_set_score'),
          onSkip: () => _showNotice('Skipped First Set Exact Score'),
          onSubmit: () => _submitPick(
            cardId: 'first_set_score',
            title: 'First Set Exact Score',
            pickSummary: '$_firstSetA-$_firstSetB',
            pts: 10,
          ),
          child: _buildExactScoreSelector(),
        ),
        VbPredictionCard(
          icon: Icons.local_fire_department_rounded,
          iconColor: VbColors.coral,
          title: 'Highest Scoring Player',
          subtitle: 'Who will score the highest number of points in the match?',
          pointsLabel: '+10 pts',
          canSubmit: _highestScorerPick != null,
          submitted: _submittedCards.contains('highest_scorer'),
          onSkip: () => _showNotice('Skipped Highest Scoring Player'),
          onSubmit: () => _submitPick(
            cardId: 'highest_scorer',
            title: 'Highest Scoring Player',
            pickSummary: _highestScorerPick!,
            pts: 10,
          ),
          child: _buildPlayerDropdown(
            value: _highestScorerPick,
            onChanged: (v) => setState(() => _highestScorerPick = v),
          ),
        ),
        VbPredictionCard(
          icon: Icons.bolt_rounded,
          iconColor: AppColors.amberAccent,
          title: 'Most Rally Points',
          subtitle: 'Which player will score the most rally points in the match?',
          pointsLabel: '+10 pts',
          canSubmit: _mostRallyPick != null,
          submitted: _submittedCards.contains('most_rally'),
          onSkip: () => _showNotice('Skipped Most Rally Points'),
          onSubmit: () => _submitPick(
            cardId: 'most_rally',
            title: 'Most Rally Points',
            pickSummary: _mostRallyPick!,
            pts: 10,
          ),
          child: _buildPlayerDropdown(
            value: _mostRallyPick,
            onChanged: (v) => setState(() => _mostRallyPick = v),
          ),
        ),
        VbPredictionCard(
          icon: Icons.sports_volleyball_rounded,
          iconColor: Colors.white70,
          title: 'Most Serves Made',
          subtitle: 'Which player will make the highest number of serves?',
          pointsLabel: '+10 pts',
          canSubmit: _mostServesPick != null,
          submitted: _submittedCards.contains('most_serves'),
          onSkip: () => _showNotice('Skipped Most Serves Made'),
          onSubmit: () => _submitPick(
            cardId: 'most_serves',
            title: 'Most Serves Made',
            pickSummary: _mostServesPick!,
            pts: 10,
          ),
          child: _buildPlayerDropdown(
            value: _mostServesPick,
            onChanged: (v) => setState(() => _mostServesPick = v),
          ),
        ),
        VbPredictionCard(
          icon: Icons.star_rounded,
          iconColor: AppColors.amberAccent,
          title: 'Match MVP',
          subtitle: 'Who will be the MVP of the match?',
          pointsLabel: '+10 pts',
          canSubmit: _matchMvpPick != null,
          submitted: _submittedCards.contains('match_mvp'),
          onSkip: () => _showNotice('Skipped Match MVP'),
          onSubmit: () => _submitPick(
            cardId: 'match_mvp',
            title: 'Match MVP',
            pickSummary: _matchMvpPick!,
            pts: 10,
          ),
          child: _buildPlayerDropdown(
            value: _matchMvpPick,
            onChanged: (v) => setState(() => _matchMvpPick = v),
          ),
        ),
        const SizedBox(height: 6),
        _buildBottomEngagement(),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 1: MATCH PREDICTIONS (Image 3)
  // ---------------------------------------------------------------------------

  Widget _buildMatchPredictionsTab() {
    final m = widget.item;
    final setLabel = 'G${_selectedSetChip + 1}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        VbPredictionCard(
          icon: Icons.bolt_rounded,
          iconColor: AppColors.amberAccent,
          title: 'Next Point Winner',
          subtitle: 'Which team will score the next point?',
          pointsLabel: '+5 pts',
          showLockBar: true,
          canSubmit: true,
          submitted: _submittedCards.contains('next_pt_winner'),
          onSkip: () => _showNotice('Skipped Next Point Winner'),
          onSubmit: () => _submitPick(
            cardId: 'next_pt_winner',
            title: 'Next Point Winner',
            pickSummary: _nextPointWinnerPick == 0 ? m.teamA : m.teamB,
            pts: 5,
          ),
          child: _buildTeamChoiceRow(
            selected: _nextPointWinnerPick,
            accentA: VbColors.green,
            accentB: AppColors.amberAccent,
            onSelect: (v) => setState(() => _nextPointWinnerPick = v),
          ),
        ),
        VbPredictionCard(
          icon: Icons.track_changes_rounded,
          iconColor: VbColors.red,
          title: 'Next Point Type',
          subtitle: 'Which type of point will be scored next?',
          pointsLabel: '+5 pts',
          showLockBar: true,
          canSubmit: true,
          submitted: _submittedCards.contains('next_pt_type'),
          onSkip: () => _showNotice('Skipped Next Point Type'),
          onSubmit: () => _submitPick(
            cardId: 'next_pt_type',
            title: 'Next Point Type',
            pickSummary: _nextPointTypeTeamPick == 0 ? m.teamA : m.teamB,
            pts: 5,
          ),
          child: _buildTeamChoiceRow(
            selected: _nextPointTypeTeamPick,
            accentA: VbColors.green,
            accentB: AppColors.amberAccent,
            onSelect: (v) => setState(() => _nextPointTypeTeamPick = v),
          ),
        ),
        VbPredictionCard(
          icon: Icons.person_rounded,
          iconColor: VbColors.blue,
          title: 'Next Point Scorer',
          subtitle: 'Which player will score the next point?',
          pointsLabel: '+10 pts',
          showLockBar: true,
          canSubmit: _nextPointScorerPick != null,
          submitted: _submittedCards.contains('next_pt_scorer'),
          onSkip: () => _showNotice('Skipped Next Point Scorer'),
          onSubmit: () => _submitPick(
            cardId: 'next_pt_scorer',
            title: 'Next Point Scorer',
            pickSummary: _nextPointScorerPick!,
            pts: 10,
          ),
          child: _buildPlayerDropdown(
            value: _nextPointScorerPick,
            onChanged: (v) => setState(() => _nextPointScorerPick = v),
          ),
        ),
        VbPredictionCard(
          icon: Icons.person_rounded,
          iconColor: VbColors.blue,
          title: 'Type Of The Next Point',
          subtitle: 'How will the next point be scored?',
          pointsLabel: '+10 pts',
          showLockBar: true,
          canSubmit: true,
          submitted: _submittedCards.contains('type_of_next'),
          onSkip: () => _showNotice('Skipped Type Of The Next Point'),
          onSubmit: () => _submitPick(
            cardId: 'type_of_next',
            title: 'Type Of The Next Point',
            pickSummary: const [
              'Service Point',
              'Rally Point',
              'Fault Point',
            ][_typeOfNextPointPick],
            pts: 10,
          ),
          child: Row(
            children: [
              for (int i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _ChoicePill(
                    label: const [
                      'Service Point',
                      'Rally Point',
                      'Fault Point',
                    ][i],
                    selected: _typeOfNextPointPick == i,
                    onTap: () => setState(() => _typeOfNextPointPick = i),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 6),
        Text(
          'Prediction On Sets',
          style: vbText(14, weight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        _buildSetSelectorRow(),
        const SizedBox(height: 12),

        VbPredictionCard(
          icon: Icons.sports_volleyball_rounded,
          iconColor: Colors.white70,
          title: 'Set Winner · $setLabel',
          subtitle: 'Which team will win this set?',
          pointsLabel: '+3 pts',
          showSkip: false,
          canSubmit: true,
          submitted: _submittedCards.contains('set_winner_$setLabel'),
          onSubmit: () => _submitPick(
            cardId: 'set_winner_$setLabel',
            title: 'Set Winner · $setLabel',
            pickSummary: _setWinnerPick == 0 ? m.teamA : m.teamB,
            pts: 3,
          ),
          child: _buildTeamChoiceRow(
            selected: _setWinnerPick,
            accentA: VbColors.green,
            accentB: AppColors.amberAccent,
            onSelect: (v) => setState(() => _setWinnerPick = v),
          ),
        ),
        VbPredictionCard(
          icon: Icons.balance_rounded,
          iconColor: Colors.white70,
          title: 'Set Deuce · $setLabel',
          subtitle: 'Will this set reach deuce?',
          pointsLabel: '+5 pts',
          showLockBar: true,
          showSkip: false,
          canSubmit: _setDeucePick != null,
          submitted: _submittedCards.contains('set_deuce_$setLabel'),
          onSubmit: () => _submitPick(
            cardId: 'set_deuce_$setLabel',
            title: 'Set Deuce · $setLabel',
            pickSummary: _setDeucePick == 0 ? 'Yes' : 'No',
            pts: 5,
            isDeuce: true,
          ),
          child: Row(
            children: [
              Expanded(
                child: _DeuceOptionTile(
                  title: 'Yes',
                  subtitle: '24-24 reached',
                  selected: _setDeucePick == 0,
                  onTap: () => setState(() => _setDeucePick = 0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DeuceOptionTile(
                  title: 'No',
                  subtitle: 'no deuce',
                  selected: _setDeucePick == 1,
                  onTap: () => setState(() => _setDeucePick = 1),
                ),
              ),
            ],
          ),
        ),

        _buildRecentPointsCard(),
        const SizedBox(height: 16),
        _buildBottomEngagement(),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // REUSABLE INPUT HELPERS
  // ---------------------------------------------------------------------------

  Widget _buildTeamChoiceRow({
    required int selected,
    required Color accentA,
    required Color accentB,
    required ValueChanged<int> onSelect,
  }) {
    final m = widget.item;
    return Row(
      children: [
        Expanded(
          child: _TeamOptionTile(
            label: m.teamA,
            initials: vbInitials(m.teamA),
            selected: selected == 0,
            accent: accentA,
            onTap: () => onSelect(0),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _TeamOptionTile(
            label: m.teamB,
            initials: vbInitials(m.teamB),
            selected: selected == 1,
            accent: accentB,
            onTap: () => onSelect(1),
          ),
        ),
      ],
    );
  }

  Widget _buildExactScoreSelector() {
    final presets = const [
      (25, 23),
      (25, 20),
      (26, 24),
      (23, 25),
      (20, 25),
      (24, 26),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _ScoreStepperBox(
                teamName: widget.item.teamA,
                value: _firstSetA,
                onDec: () => setState(() {
                  if (_firstSetA > 0) _firstSetA--;
                }),
                onInc: () => setState(() => _firstSetA++),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ScoreStepperBox(
                teamName: widget.item.teamB,
                value: _firstSetB,
                onDec: () => setState(() {
                  if (_firstSetB > 0) _firstSetB--;
                }),
                onInc: () => setState(() => _firstSetB++),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in presets)
              GestureDetector(
                onTap: () => setState(() {
                  _firstSetA = p.$1;
                  _firstSetB = p.$2;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: (_firstSetA == p.$1 && _firstSetB == p.$2)
                        ? VbColors.green.withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: (_firstSetA == p.$1 && _firstSetB == p.$2)
                          ? VbColors.green
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    '${p.$1}-${p.$2}',
                    style: vbText(11, weight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlayerDropdown({
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF1A1E2B),
          hint: Text(
            'Choose a player',
            style: vbText(12.5, color: Colors.white54),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.white54,
          ),
          style: vbText(12.5, weight: FontWeight.w700),
          items: _playerChoices
              .map((p) => DropdownMenuItem(value: p, child: Text(p)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSetSelectorRow() {
    const sets = [
      ('G1', '25-21', true),
      ('G2', 'Open', false),
      ('G3', 'Open', false),
      ('G4', 'Open', false),
      ('G5', 'Open', false),
    ];
    return Row(
      children: [
        for (int i = 0; i < sets.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedSetChip = i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedSetChip == i
                      ? AppColors.amberAccent.withValues(alpha: 0.14)
                      : sets[i].$3
                          ? VbColors.green.withValues(alpha: 0.12)
                          : VbColors.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _selectedSetChip == i
                        ? AppColors.amberAccent
                        : sets[i].$3
                            ? VbColors.green.withValues(alpha: 0.4)
                            : Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      sets[i].$1,
                      style: vbText(11.5, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sets[i].$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: vbText(
                        9.5,
                        color: sets[i].$3
                            ? VbColors.green
                            : _selectedSetChip == i
                                ? AppColors.amberAccent
                                : Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRecentPointsCard() {
    const recent = [
      ('S1 · P1 · WW · Attack Point', 'Shravan Prajapati', '25-27 · 52 rallies'),
      ('S1 · P2 · HH · Service Ace', 'Shravan Prajapati', '25-19 · 44 rallies'),
      ('S1 · P3 · HH · Block point', 'Kiran Babu', '25-18 · 41 rallies'),
      ('S1 · P4 · WW · Attack Point', 'Arjun Kumar', '18-25 · 43 rallies'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Recent Points',
              style: vbText(12.5, color: Colors.white60, weight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              '+25 pts',
              style: vbText(11.5, color: Colors.white54),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: vbCardDecoration(radius: 14),
          child: Column(
            children: [
              for (int i = 0; i < recent.length; i++) ...[
                if (i > 0)
                  Divider(
                    color: Colors.white.withValues(alpha: 0.06),
                    height: 1,
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recent[i].$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: vbText(11.5, weight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              recent[i].$2,
                              style: vbText(10.5, color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        recent[i].$3,
                        style: vbText(10.5, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomEngagement() {
    final m = widget.item;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlineActionButton(
                label: 'Stadium & Check In',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => StadiumCheckInScreen(
                      tournamentName: m.tournamentTitle,
                      location: m.venue,
                      roundLabel: m.roundLabel,
                      teamAName: m.teamA,
                      teamBName: m.teamB,
                      teamARole: 'Sets Won: ${m.setsWonA}',
                      teamBRole: 'Sets Won: ${m.setsWonB}',
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlineActionButton(
                label: 'Predictor Leaderboard',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PredictorLeaderboardScreen(
                      tournamentName: m.tournamentTitle,
                      location: m.venue,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => VolleyballTournamentOverviewScreen(item: m),
            ),
          ),
          child: Container(
            width: double.infinity,
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: vbCardDecoration(radius: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'View full bracket',
                  style: vbText(13.5, color: Colors.white70),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.amberAccent,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: vbText(15, color: color, weight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: vbText(10.5, color: Colors.white54),
        ),
      ],
    );
  }
}

class _TeamOptionTile extends StatelessWidget {
  const _TeamOptionTile({
    required this.label,
    required this.initials,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String initials;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                shape: BoxShape.circle,
              ),
              child: Text(
                initials,
                style: vbText(
                  9.5,
                  color: selected ? Colors.black : Colors.white70,
                  weight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: vbText(
                  11.5,
                  color: selected ? Colors.black : Colors.white,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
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
      child: Container(
        height: 36,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? VbColors.green : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? VbColors.green
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: vbText(
            11.5,
            color: selected ? Colors.black : Colors.white70,
            weight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _DeuceOptionTile extends StatelessWidget {
  const _DeuceOptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? VbColors.green.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? VbColors.green
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Column(
          children: [
            Text(title, style: vbText(13, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: vbText(10, color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreStepperBox extends StatelessWidget {
  const _ScoreStepperBox({
    required this.teamName,
    required this.value,
    required this.onDec,
    required this.onInc,
  });

  final String teamName;
  final int value;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Text(
            teamName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: vbText(11, color: Colors.white70, weight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StepBtn(icon: Icons.remove_rounded, onTap: onDec),
              Text('$value', style: vbText(15, weight: FontWeight.w800)),
              _StepBtn(icon: Icons.add_rounded, onTap: onInc),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}
