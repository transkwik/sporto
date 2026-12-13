import 'package:flutter/material.dart';
import 'vb_overview_common.dart';
import 'volleyball_all_stats_screen.dart';

/// Stats tab inside [VolleyballTournamentOverviewScreen]:
/// Aces/Blocks summary hero + Attack / Defense / MVP leader cards + "All Stats ->".
class VolleyballStatsTab extends StatelessWidget {
  const VolleyballStatsTab({
    super.key,
    required this.tournamentName,
    this.durationLabel = '15 Dec - 20 Dec 2026',
  });

  final String tournamentName;
  final String durationLabel;

  static const List<_VbLeaderCard> _attackLeaders = [
    _VbLeaderCard('SP', 'Most Points', 'Shravan Prajapati', '144', 'points', 0, 0),
    _VbLeaderCard('SP', 'Most Aces', 'Shravan Prajapati', '16', 'aces', 0, 1),
    _VbLeaderCard('SP', 'Most Spikes', 'Shravan Prajapati', '98', 'spikes', 0, 2),
    _VbLeaderCard('SP', 'Best Match', 'Shravan Prajapati', '26', 'points', 0, 3),
    _VbLeaderCard('SP', 'Best Attack %', 'Shravan Prajapati', '48.5%', 'eff', 0, 4),
  ];

  static const List<_VbLeaderCard> _defenseLeaders = [
    _VbLeaderCard('KB', 'Most Blocks', 'Kiran B', '28', 'blocks', 1, 0),
    _VbLeaderCard('SL', 'Most Digs', 'Sandeep L', '74', 'digs', 1, 1),
    _VbLeaderCard('SL', 'Best Reception %', 'Sandeep L', '79.5%', 'eff', 1, 2),
    _VbLeaderCard('SL', 'Most Saves', 'Sandeep L', '46', 'saves', 1, 3),
  ];

  static const List<_VbLeaderCard> _mvpLeaders = [
    _VbLeaderCard('SP', 'Most Valuable Player', 'Shravan Prajapati', '322', 'points', 2, 0),
  ];

  void _openAllStats(
    BuildContext context, {
    int segment = 0,
    int subTab = 0,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballAllStatsScreen(
          tournamentName: tournamentName,
          durationLabel: durationLabel,
          initialSegment: segment,
          initialSubTab: subTab,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Aces & Blocks summary banner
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
                      Text('90', style: vbText(24, weight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Aces',
                            style: vbText(
                              12.5,
                              color: VbColors.green,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: VbColors.green,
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
                  onTap: () => _openAllStats(context, segment: 1, subTab: 0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('160', style: vbText(24, weight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Blocks',
                            style: vbText(
                              12.5,
                              color: VbColors.blue,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: VbColors.blue,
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
        Text('Attack', style: vbText(14, color: Colors.white54)),
        const SizedBox(height: 10),
        for (int i = 0; i < _attackLeaders.length; i++) ...[
          _buildCard(context, _attackLeaders[i]),
          if (i != _attackLeaders.length - 1) const SizedBox(height: 10),
        ],

        const SizedBox(height: 20),
        Text('Defense', style: vbText(14, color: Colors.white54)),
        const SizedBox(height: 10),
        for (int i = 0; i < _defenseLeaders.length; i++) ...[
          _buildCard(context, _defenseLeaders[i]),
          if (i != _defenseLeaders.length - 1) const SizedBox(height: 10),
        ],

        const SizedBox(height: 20),
        Text('MVP', style: vbText(14, color: Colors.white54)),
        const SizedBox(height: 10),
        for (final item in _mvpLeaders) _buildCard(context, item),

        const SizedBox(height: 18),
        GestureDetector(
          onTap: () => _openAllStats(context),
          child: Container(
            width: double.infinity,
            height: 48,
            alignment: Alignment.center,
            decoration: vbCardDecoration(radius: 14, color: const Color(0xFF141822)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'All Stats',
                  style: vbText(13.5, color: VbColors.blue, weight: FontWeight.w700),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward_rounded, color: VbColors.blue, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(BuildContext context, _VbLeaderCard item) {
    return GestureDetector(
      onTap: () =>
          _openAllStats(context, segment: item.segment, subTab: item.subTab),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF151923), Color(0xFF1A202D)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            VbLogoBox(initials: item.initials, size: 38, radius: 10),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(14, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.playerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(12, color: Colors.white38, weight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(item.value, style: vbText(14.5, weight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(
                  item.unit,
                  style: vbText(11, color: Colors.white38, weight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, color: VbColors.blue, size: 18),
          ],
        ),
      ),
    );
  }
}

class _VbLeaderCard {
  const _VbLeaderCard(
    this.initials,
    this.category,
    this.playerName,
    this.value,
    this.unit,
    this.segment,
    this.subTab,
  );

  final String initials;
  final String category;
  final String playerName;
  final String value;
  final String unit;
  final int segment;
  final int subTab;
}
