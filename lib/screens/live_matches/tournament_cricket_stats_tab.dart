import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import 'tournament_cricket_all_stats_screen.dart';

/// Stats tab inside [TournamentCricketOverviewScreen]:
/// displays Sixes/Fours hero card, Batting, Bowling, and Fantasy leader cards,
/// and "All Stats ->" button.
class TournamentCricketStatsTab extends StatelessWidget {
  const TournamentCricketStatsTab({
    super.key,
    required this.tournamentName,
    this.durationLabel = '15 Dec - 20 Dec 2026',
    this.teamName = 'Hyd Highlanders',
  });

  final String tournamentName;
  final String durationLabel;
  final String teamName;

  static const List<_StatLeaderItem> _battingLeaders = [
    _StatLeaderItem(
      initials: 'SP',
      category: 'Most Runs',
      playerName: 'Shravan Prajapati',
      value: '144',
      unit: 'runs',
    ),
    _StatLeaderItem(
      initials: 'SP',
      category: 'Best Strike Rate',
      playerName: 'Shravan Prajapati',
      value: '120.00',
      unit: 'strike rate',
    ),
    _StatLeaderItem(
      initials: 'SP',
      category: 'Highest Score',
      playerName: 'Shravan Prajapati',
      value: '122',
      unit: 'runs',
    ),
    _StatLeaderItem(
      initials: 'SP',
      category: 'Most Sixes',
      playerName: 'Shravan Prajapati',
      value: '5',
      unit: 'sixes',
    ),
    _StatLeaderItem(
      initials: 'SP',
      category: 'Most Fours',
      playerName: 'Shravan Prajapati',
      value: '12',
      unit: 'fours',
    ),
  ];

  static const List<_StatLeaderItem> _bowlingLeaders = [
    _StatLeaderItem(
      initials: 'SP',
      category: 'Most Wickets',
      playerName: 'Shravan Prajapati',
      value: '4',
      unit: 'wickets',
    ),
    _StatLeaderItem(
      initials: 'SP',
      category: 'Best Figures',
      playerName: 'Shravan Prajapati',
      value: '20-4',
      unit: 'best figure',
    ),
    _StatLeaderItem(
      initials: 'SP',
      category: 'Best Economy',
      playerName: 'Shravan Prajapati',
      value: '2.22',
      unit: 'economy',
    ),
    _StatLeaderItem(
      initials: 'SP',
      category: 'Most Dot Balls',
      playerName: 'Shravan Prajapati',
      value: '83',
      unit: 'dots',
    ),
  ];

  static const List<_StatLeaderItem> _fantasyLeaders = [
    _StatLeaderItem(
      initials: 'SP',
      category: 'Most Fantasy Points',
      playerName: 'Shravan Prajapati',
      value: '220',
      unit: 'points',
    ),
  ];

  void _openAllStats(
    BuildContext context, {
    int segment = 0,
    int subTab = 0,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TournamentCricketAllStatsScreen(
          tournamentName: tournamentName,
          durationLabel: durationLabel,
          initialSegment: segment,
          initialSubTab: subTab,
        ),
      ),
    );
  }

  void _openLeaderCategory(BuildContext context, _StatLeaderItem item) {
    switch (item.category) {
      case 'Most Runs':
        _openAllStats(context, segment: 0, subTab: 0);
      case 'Most Sixes':
        _openAllStats(context, segment: 0, subTab: 1);
      case 'Most Fours':
        _openAllStats(context, segment: 0, subTab: 2);
      case 'Highest Score':
        _openAllStats(context, segment: 0, subTab: 3);
      case 'Best Strike Rate':
        _openAllStats(context, segment: 0, subTab: 4);
      case 'Most Wickets':
        _openAllStats(context, segment: 1, subTab: 0);
      case 'Best Economy':
        _openAllStats(context, segment: 1, subTab: 1);
      case 'Best Figures':
        _openAllStats(context, segment: 1, subTab: 2);
      case 'Most Dot Balls':
        _openAllStats(context, segment: 1, subTab: 3);
      default:
        _openAllStats(context, segment: 2, subTab: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Sixes & Fours summary banner
        Container(
          height: 92,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF35221E),
                Color(0xFF1A2921),
                Color(0xFF282D1C),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openAllStats(context, segment: 0, subTab: 1),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '45',
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Sixes',
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFF46E67A),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF46E67A),
                            size: 16,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 44,
                color: Colors.white.withValues(alpha: 0.10),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openAllStats(context, segment: 0, subTab: 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '129',
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Fours',
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFF59B7FF),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF59B7FF),
                            size: 16,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        _sectionTitle('Batting'),
        const SizedBox(height: 10),
        for (int i = 0; i < _battingLeaders.length; i++) ...[
          _buildLeaderCard(context, _battingLeaders[i]),
          if (i != _battingLeaders.length - 1) const SizedBox(height: 10),
        ],

        const SizedBox(height: 20),
        _sectionTitle('Bowling'),
        const SizedBox(height: 10),
        for (int i = 0; i < _bowlingLeaders.length; i++) ...[
          _buildLeaderCard(context, _bowlingLeaders[i]),
          if (i != _bowlingLeaders.length - 1) const SizedBox(height: 10),
        ],

        const SizedBox(height: 20),
        _sectionTitle('Fantasy'),
        const SizedBox(height: 10),
        for (final item in _fantasyLeaders) _buildLeaderCard(context, item),

        const SizedBox(height: 18),
        GestureDetector(
          onTap: () => _openAllStats(context),
          child: Container(
            width: double.infinity,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF141822),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'All Stats',
                  style: GoogleFonts.quicksand(
                    color: const Color(0xFF59B7FF),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFF59B7FF),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.quicksand(
        color: Colors.white54,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildLeaderCard(BuildContext context, _StatLeaderItem item) {
    return GestureDetector(
      onTap: () => _openLeaderCategory(context, item),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF151923),
              Color(0xFF1A202D),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF2B2518),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                item.initials,
                style: GoogleFonts.quicksand(
                  color: AppColors.amberAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.category,
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.playerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white38,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.value,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.unit,
                  style: GoogleFonts.quicksand(
                    color: Colors.white38,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF59B7FF),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatLeaderItem {
  const _StatLeaderItem({
    required this.initials,
    required this.category,
    required this.playerName,
    required this.value,
    required this.unit,
  });

  final String initials;
  final String category;
  final String playerName;
  final String value;
  final String unit;
}
