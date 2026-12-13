import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import '../dummy_volleyball_data.dart';
import '../volleyball_live_match_flow/volleyball_commentary_tab.dart';
import '../volleyball_live_match_flow/volleyball_graph_tab.dart';
import 'volleyball_info_tab.dart';
import 'volleyball_scorecard_tab.dart';
import 'volleyball_states_tab.dart';

/// Full Live Tournament screen for a Volleyball match, opened from
/// [VolleyballLiveCard] ("Open Live Match").
class VolleyballLiveMatchDetailScreen extends StatefulWidget {
  const VolleyballLiveMatchDetailScreen({
    super.key,
    required this.item,
  });

  final VolleyballMatchItem item;

  @override
  State<VolleyballLiveMatchDetailScreen> createState() =>
      _VolleyballLiveMatchDetailScreenState();
}

class _VolleyballLiveMatchDetailScreenState
    extends State<VolleyballLiveMatchDetailScreen> {
  static const List<String> _tabs = [
    'Live',
    'Scorecard',
    'Info',
    'States',
    'Graph',
    'Commentary',
  ];

  int _selectedTab = 0;
  bool _liked = false;
  bool _fired = false;
  int _likeCount = 1200;
  int _fireCount = 543;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090D12),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 14),
            _buildTabBar(),
            const Divider(color: Color(0xFF1E232D), height: 1),
            Expanded(
              child: _selectedTab == 0
                  ? _buildLiveTab()
                  : _selectedTab == 1
                      ? VolleyballScorecardTab(
                          item: widget.item,
                          scoreboardCard: _buildScoreboardCard(),
                        )
                      : _selectedTab == 2
                          ? VolleyballInfoTab(item: widget.item)
                          : _selectedTab == 3
                              ? VolleyballStatesTab(
                                  item: widget.item,
                                  scoreboardCard: _buildScoreboardCard(),
                                )
                              : _selectedTab == 4
                                  ? VolleyballGraphTab(
                                      item: widget.item,
                                      scoreboardCard: _buildScoreboardCard(),
                                    )
                                  : _selectedTab == 5
                                      ? VolleyballCommentaryTab(
                                          item: widget.item,
                                          scoreboardCard:
                                              _buildScoreboardCard(),
                                        )
                                      : _buildPlaceholderTab(
                                          _tabs[_selectedTab],
                                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          GlassBackButton(onTap: () => Navigator.of(context).pop()),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Live Tournament',
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.item.matchCode}  ·  ${widget.item.tournamentTitle}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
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
        separatorBuilder: (_, __) => const SizedBox(width: 24),
        itemBuilder: (context, index) {
          final isSelected = _selectedTab == index;
          final isLive = index == 0;
          return GestureDetector(
            onTap: () => setState(() => _selectedTab = index),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLive) ...[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF3B30),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      _tabs[index],
                      style: GoogleFonts.quicksand(
                        color: isSelected ? Colors.white : Colors.white54,
                        fontSize: 14.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 2.5,
                  width: isSelected ? 46 : 0,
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

  Widget _buildLiveTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        _buildScoreboardCard(),
        const SizedBox(height: 18),
        _buildRallyLogCard(),
        const SizedBox(height: 22),
        Text(
          'Fan Reactions',
          style: GoogleFonts.quicksand(
            color: Colors.white70,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        _buildFanReactionsRow(),
        const SizedBox(height: 18),
        _buildActionButtonsRow(),
        const SizedBox(height: 22),
        _buildViewBracketTile(),
      ],
    );
  }

  Widget _buildScoreboardCard() {
    final m = widget.item;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF151A23),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF42271F),
                  Color(0xFF173123),
                  Color(0xFF333619),
                ],
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF3B30),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Live Match',
                            style: GoogleFonts.quicksand(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2EDB4C).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        m.roundLabel,
                        style: GoogleFonts.quicksand(
                          color: const Color(0xFF46E67A),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.teamA,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFF46E67A),
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '${m.currentSetScoreA}',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: ' / ${m.targetSetPoints} Sets',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white54,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${m.setsWonA}',
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFF3AE374),
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'Vs',
                        style: GoogleFonts.quicksand(
                          color: Colors.white70,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            m.teamB,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: GoogleFonts.quicksand(
                              color: AppColors.amberAccent,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '${m.currentSetScoreB}',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: ' / ${m.targetSetPoints} Sets',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white54,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (m.servingTeamB) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.sports_volleyball_rounded,
                                          color: Colors.white,
                                          size: 11,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Serving',
                                          style: GoogleFonts.quicksand(
                                            color: const Color(0xFFFF8E9E),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Text(
                                  '${m.setsWonB}',
                                  style: GoogleFonts.quicksand(
                                    color: AppColors.amberAccent,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    height: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bottom referee & set score pills bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            color: const Color(0xFF141822),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Rfr: ',
                          style: GoogleFonts.quicksand(
                            color: Colors.white54,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: m.refereeName,
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  for (int i = 0; i < m.setScores.length; i++) ...[
                    _SetScorePill(
                      score: m.setScores[i],
                      isCompleted: i < m.completedSetsCount,
                      isCurrent: i == m.completedSetsCount,
                    ),
                    if (i != m.setScores.length - 1) const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRallyLogCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF11161F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Rally Log',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF59B7FF),
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${widget.item.setsWonA + widget.item.setsWonB} points',
                style: GoogleFonts.quicksand(
                  color: Colors.white70,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < _rallyLog.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _rallyLog[i]['title']!,
                          style: GoogleFonts.quicksand(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _rallyLog[i]['subtitle']!,
                          style: GoogleFonts.quicksand(
                            color: Colors.white38,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _rallyLog[i]['score']!,
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (i != _rallyLog.length - 1)
              Divider(color: Colors.white.withValues(alpha: 0.07), height: 1),
          ],
        ],
      ),
    );
  }

  Widget _buildFanReactionsRow() {
    return Row(
      children: [
        Expanded(
          child: _ReactionPill(
            icon: Icons.thumb_up_outlined,
            iconColor: const Color(0xFF46E67A),
            label: _formatCount(_likeCount),
            active: _liked,
            onTap: () {
              setState(() {
                _liked = !_liked;
                _likeCount += _liked ? 1 : -1;
              });
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ReactionPill(
            icon: Icons.local_fire_department_outlined,
            iconColor: const Color(0xFFFF6B57),
            label: _formatCount(_fireCount),
            active: _fired,
            onTap: () {
              setState(() {
                _fired = !_fired;
                _fireCount += _fired ? 1 : -1;
              });
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ReactionPill(
            icon: Icons.share_outlined,
            iconColor: const Color(0xFF59B7FF),
            label: '',
            active: false,
            onTap: () => _showNotice('Match link copied for sharing!'),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtonsRow() {
    return Row(
      children: [
        Expanded(
          child: _AmberOutlineButton(
            label: 'Stadium & Check In',
            onTap: () => _showNotice('Checked in at ${widget.item.venue}!'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _AmberOutlineButton(
            label: 'Predictor Leaderboard',
            onTap: () => _showNotice('Volleyball predictor leaderboard'),
          ),
        ),
      ],
    );
  }

  Widget _buildViewBracketTile() {
    return GestureDetector(
      onTap: () => _showNotice('Viewing ${widget.item.tournamentTitle} bracket'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF141822),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Text(
              'View full bracket',
              style: GoogleFonts.quicksand(
                color: Colors.white54,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.amberAccent,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderTab(String tabName) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.sports_volleyball_rounded,
              color: AppColors.amberAccent,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              '${widget.item.tournamentTitle} · $tabName',
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${widget.item.teamA} vs ${widget.item.teamB}',
              style: GoogleFonts.quicksand(
                color: Colors.white54,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetScorePill extends StatelessWidget {
  const _SetScorePill({
    required this.score,
    required this.isCompleted,
    required this.isCurrent,
  });

  final String score;
  final bool isCompleted;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final bgColor = isCompleted
        ? const Color(0xFF43E37C)
        : isCurrent
            ? const Color(0xFF282F42)
            : const Color(0xFF1D2230);
    final textColor = isCompleted
        ? const Color(0xFF0A1410)
        : isCurrent
            ? Colors.white
            : Colors.white38;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        score,
        style: GoogleFonts.quicksand(
          color: textColor,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ReactionPill extends StatelessWidget {
  const _ReactionPill({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? iconColor.withValues(alpha: 0.16)
              : const Color(0xFF1B2133),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active
                ? iconColor.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 18),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AmberOutlineButton extends StatelessWidget {
  const _AmberOutlineButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF11151E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.amberAccent.withValues(alpha: 0.65),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.quicksand(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
