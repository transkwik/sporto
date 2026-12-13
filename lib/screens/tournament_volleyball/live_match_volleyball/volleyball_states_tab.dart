import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';
import '../dummy_volleyball_data.dart';
import '../volleyball_live_match_flow/volleyball_match_player_detail_screen.dart';

/// States (Stats) tab content for [VolleyballLiveMatchDetailScreen]:
/// displays the live scoreboard card, stat category sub-tabs
/// (MVP, Points, Service Points, Rally Points, Serves), and ranked player cards.
class VolleyballStatesTab extends StatefulWidget {
  const VolleyballStatesTab({
    super.key,
    required this.item,
    required this.scoreboardCard,
  });

  final VolleyballMatchItem item;
  final Widget scoreboardCard;

  @override
  State<VolleyballStatesTab> createState() => _VolleyballStatesTabState();
}

class _VolleyballStatesTabState extends State<VolleyballStatesTab> {
  static const List<String> _subTabs = [
    'MVP',
    'Points',
    'Service Points',
    'Rally Points',
    'Serves',
  ];

  int _selectedSubTab = 0;

  static const List<_VolleyballPlayerStat> _players = [
    _VolleyballPlayerStat(
      playerId: '#P-0101',
      initials: 'SP',
      name: 'Shravan Prajapati',
      team: 'Hyd Highlanders',
      mvpPoints: 23,
      totalPoints: 23,
      servicePoints: 2,
      rallyPoints: 21,
      serves: 22,
      faults: 3,
    ),
    _VolleyballPlayerStat(
      playerId: '#P-0202',
      initials: 'NR',
      name: 'Nikhil Rao',
      team: 'Warangal Wolves',
      mvpPoints: 20,
      totalPoints: 20,
      servicePoints: 2,
      rallyPoints: 18,
      serves: 18,
      faults: 2,
    ),
    _VolleyballPlayerStat(
      playerId: '#P-0103',
      initials: 'KR',
      name: 'Karthik Reddy',
      team: 'Hyd Highlanders',
      mvpPoints: 19,
      totalPoints: 19,
      servicePoints: 2,
      rallyPoints: 17,
      serves: 18,
      faults: 2,
    ),
    _VolleyballPlayerStat(
      playerId: '#P-0201',
      initials: 'AR',
      name: 'Arjun Reddy',
      team: 'Warangal Wolves',
      mvpPoints: 17,
      totalPoints: 17,
      servicePoints: 0,
      rallyPoints: 17,
      serves: 17,
      faults: 3,
    ),
    _VolleyballPlayerStat(
      playerId: '#P-0204',
      initials: 'VR',
      name: 'Venkat Reddy',
      team: 'Warangal Wolves',
      mvpPoints: 13,
      totalPoints: 13,
      servicePoints: 1,
      rallyPoints: 12,
      serves: 22,
      faults: 4,
    ),
    _VolleyballPlayerStat(
      playerId: '#P-0205',
      initials: 'RR',
      name: 'Robin Reddy',
      team: 'Warangal Wolves',
      mvpPoints: 10,
      totalPoints: 10,
      servicePoints: 0,
      rallyPoints: 10,
      serves: 10,
      faults: 3,
    ),
    _VolleyballPlayerStat(
      playerId: '#P-0206',
      initials: 'SN',
      name: 'Srinivas Naidu',
      team: 'Warangal Wolves',
      mvpPoints: 5,
      totalPoints: 5,
      servicePoints: 0,
      rallyPoints: 5,
      serves: 8,
      faults: 0,
    ),
    _VolleyballPlayerStat(
      playerId: '#P-0107',
      initials: 'MK',
      name: 'Manoj Kumar',
      team: 'Hyd Highlanders',
      mvpPoints: 5,
      totalPoints: 5,
      servicePoints: 1,
      rallyPoints: 4,
      serves: 7,
      faults: 1,
    ),
    _VolleyballPlayerStat(
      playerId: '#P-0208',
      initials: 'PR',
      name: 'Praveen Rao',
      team: 'Warangal Wolves',
      mvpPoints: 5,
      totalPoints: 5,
      servicePoints: 0,
      rallyPoints: 5,
      serves: 6,
      faults: 0,
    ),
  ];

  String get _sectionEmoji => _selectedSubTab == 0 ? '🏆' : '🔥';

  String get _sectionTitle {
    switch (_selectedSubTab) {
      case 0:
        return 'MVP Players';
      case 1:
        return 'Most Points';
      case 2:
        return 'Most Service Points';
      case 3:
        return 'Most Rally Points';
      case 4:
        return 'Most Serves Points';
      default:
        return 'MVP Players';
    }
  }

  int _primaryValue(_VolleyballPlayerStat p) {
    switch (_selectedSubTab) {
      case 0:
        return p.mvpPoints;
      case 1:
        return p.totalPoints;
      case 2:
        return p.servicePoints;
      case 3:
        return p.rallyPoints;
      case 4:
        return p.serves;
      default:
        return p.mvpPoints;
    }
  }

  List<_VolleyballPlayerStat> get _sortedPlayers {
    final list = List<_VolleyballPlayerStat>.from(_players);
    list.sort((a, b) => _primaryValue(b).compareTo(_primaryValue(a)));
    return list;
  }

  Color _rankColor(int rank) {
    switch (rank) {
      case 1:
        return AppColors.amberAccent;
      case 2:
        return const Color(0xFF46E67A);
      case 3:
        return const Color(0xFFFF7A45);
      default:
        return Colors.white54;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ranked = _sortedPlayers;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        widget.scoreboardCard,
        const SizedBox(height: 18),
        _buildSubTabs(),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          decoration: BoxDecoration(
            color: const Color(0xFF10141C),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Text(_sectionEmoji, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      _sectionTitle,
                      style: GoogleFonts.quicksand(
                        color: Colors.white70,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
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
                      'Live',
                      style: GoogleFonts.quicksand(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (int i = 0; i < ranked.length; i++) ...[
                _buildPlayerCard(ranked[i], i + 1),
                if (i != ranked.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubTabs() {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _subTabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (context, index) {
          final isSelected = _selectedSubTab == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedSubTab = index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _subTabs[index],
                  style: GoogleFonts.quicksand(
                    color: isSelected
                        ? const Color(0xFFD964E8)
                        : Colors.white54,
                    fontSize: 13.5,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: isSelected ? 5 : 0,
                  height: isSelected ? 5 : 0,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD964E8),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openPlayerDetail(_VolleyballPlayerStat player) {
    final data = VolleyballMatchPlayerData(
      fullName: player.name,
      shortName: player.name,
      playerId: player.playerId,
      teamName: player.team,
      role: 'Outside Hitter',
      mvpPts: player.mvpPoints * 9,
      points: '${player.totalPoints}',
      aces: '${player.servicePoints}',
      serveErrors: '${player.faults}',
      digs: '${player.rallyPoints ~/ 3}',
      assists: '${player.serves}',
      mvpTotal: '${player.mvpPoints}.0',
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballMatchPlayerDetailScreen(
          player: data,
          match: widget.item,
        ),
      ),
    );
  }

  List<InlineSpan> _subtitleSpans(_VolleyballPlayerStat player) {
    const valStyle = TextStyle(
      color: Colors.white70,
      fontWeight: FontWeight.w700,
    );
    switch (_selectedSubTab) {
      case 0: // MVP
        return [
          TextSpan(text: '${player.servicePoints} ', style: valStyle),
          const TextSpan(text: 'Svc  ·  '),
          TextSpan(text: '${player.rallyPoints} ', style: valStyle),
          const TextSpan(text: 'Rally  ·  '),
          TextSpan(text: '${player.faults} ', style: valStyle),
          const TextSpan(text: 'Faults'),
        ];
      case 1: // Points
        return [
          TextSpan(text: '${player.servicePoints} ', style: valStyle),
          const TextSpan(text: 'Svc  ·  '),
          TextSpan(text: '${player.rallyPoints} ', style: valStyle),
          const TextSpan(text: 'Rally'),
        ];
      case 2: // Service Points
        return [
          TextSpan(text: '${player.totalPoints} ', style: valStyle),
          const TextSpan(text: 'Pts  ·  '),
          TextSpan(text: '${player.serves} ', style: valStyle),
          const TextSpan(text: 'Serves'),
        ];
      case 3: // Rally Points
        return [
          TextSpan(text: '${player.totalPoints} ', style: valStyle),
          const TextSpan(text: 'Pts'),
        ];
      case 4: // Serves
        return [
          TextSpan(text: '${player.totalPoints} ', style: valStyle),
          const TextSpan(text: 'Pts  ·  '),
          TextSpan(text: '${player.servicePoints} ', style: valStyle),
          const TextSpan(text: 'Svc'),
        ];
      default:
        return [
          TextSpan(text: '${player.totalPoints} ', style: valStyle),
          const TextSpan(text: 'Pts'),
        ];
    }
  }

  Widget _buildPlayerCard(_VolleyballPlayerStat player, int rank) {
    final rankColor = _rankColor(rank);

    return GestureDetector(
      onTap: () => _openPlayerDetail(player),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF151923),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: rank <= 3
                    ? rankColor.withValues(alpha: 0.12)
                    : const Color(0xFF1D2230),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: rank <= 3
                      ? rankColor.withValues(alpha: 0.55)
                      : Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Text(
                '$rank',
                style: GoogleFonts.quicksand(
                  color: rankColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF2B2518),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                player.initials,
                style: GoogleFonts.quicksand(
                  color: AppColors.amberAccent,
                  fontSize: 12.5,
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
                    player.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    player.team,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white38,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.quicksand(
                        color: Colors.white38,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                      children: _subtitleSpans(player),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${_primaryValue(player)}',
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 6),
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

class _VolleyballPlayerStat {
  const _VolleyballPlayerStat({
    required this.playerId,
    required this.initials,
    required this.name,
    required this.team,
    required this.mvpPoints,
    required this.totalPoints,
    required this.servicePoints,
    required this.rallyPoints,
    required this.serves,
    required this.faults,
  });

  final String playerId;
  final String initials;
  final String name;
  final String team;
  final int mvpPoints;
  final int totalPoints;
  final int servicePoints;
  final int rallyPoints;
  final int serves;
  final int faults;
}
