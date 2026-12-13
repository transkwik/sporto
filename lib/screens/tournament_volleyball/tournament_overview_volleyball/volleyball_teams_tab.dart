import 'package:flutter/material.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import 'vb_overview_common.dart';
import 'volleyball_player_profile_screen.dart';

/// Teams tab inside [VolleyballTournamentOverviewScreen]: lists participating
/// volleyball teams and opens [VolleyballTeamSquadScreen].
class VolleyballTeamsTab extends StatelessWidget {
  const VolleyballTeamsTab({
    super.key,
    required this.teams,
  });

  final List<Map<String, dynamic>> teams;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      itemCount: teams.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final team = teams[index];
        final name = team['name']?.toString() ?? 'Volleyball Team';
        final count = team['players_count']?.toString() ?? '12';

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VolleyballTeamSquadScreen(teamName: name),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: vbCardDecoration(),
            child: Row(
              children: [
                VbLogoBox(initials: vbInitials(name), size: 44, radius: 12),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: vbText(15, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$count Players',
                        style: vbText(
                          12.5,
                          color: Colors.white38,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white38,
                  size: 20,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Volleyball team squad screen with position filters (All, OH, MB, S, L),
/// 2-column player grid, Support Staff, and tap-through to
/// [VolleyballPlayerProfileScreen].
class VolleyballTeamSquadScreen extends StatefulWidget {
  const VolleyballTeamSquadScreen({
    super.key,
    required this.teamName,
  });

  final String teamName;

  @override
  State<VolleyballTeamSquadScreen> createState() =>
      _VolleyballTeamSquadScreenState();
}

class _VolleyballTeamSquadScreenState extends State<VolleyballTeamSquadScreen> {
  int _selectedFilter = 0;

  static const List<String> _filterKeys = ['All', 'OH', 'MB', 'S', 'L'];

  static const List<Map<String, String>> _players = [
    {'name': 'Shravan Prajapati', 'role': 'Outside Hitter', 'cat': 'OH'},
    {'name': 'Nikhil Rao', 'role': 'Outside Hitter', 'cat': 'OH'},
    {'name': 'Karthik Reddy', 'role': 'Opposite Hitter', 'cat': 'OH'},
    {'name': 'Arjun Reddy', 'role': 'Outside Hitter', 'cat': 'OH'},
    {'name': 'Kiran B', 'role': 'Middle Blocker', 'cat': 'MB'},
    {'name': 'Vamsi T', 'role': 'Middle Blocker', 'cat': 'MB'},
    {'name': 'Venkat Reddy', 'role': 'Middle Blocker', 'cat': 'MB'},
    {'name': 'Rohit S', 'role': 'Setter', 'cat': 'S'},
    {'name': 'Robin Reddy', 'role': 'Setter', 'cat': 'S'},
    {'name': 'Sandeep L', 'role': 'Libero', 'cat': 'L'},
    {'name': 'Srinivas Naidu', 'role': 'Libero', 'cat': 'L'},
    {'name': 'Manoj Kumar', 'role': 'Opposite Hitter', 'cat': 'OH'},
  ];

  static const List<Map<String, String>> _supportStaff = [
    {'name': 'Ramesh Goud', 'role': 'Head Coach'},
  ];

  int _countFor(String key) {
    if (key == 'All') return _players.length;
    return _players.where((p) => p['cat'] == key).length;
  }

  List<Map<String, String>> get _visiblePlayers {
    final key = _filterKeys[_selectedFilter];
    if (key == 'All') return _players;
    return _players.where((p) => p['cat'] == key).toList();
  }

  @override
  Widget build(BuildContext context) {
    final players = _visiblePlayers;

    return Scaffold(
      backgroundColor: VbColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                children: [
                  GlassBackButton(onTap: () => Navigator.of(context).pop()),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.teamName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: vbText(19, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),

            // Position filter chips
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filterKeys.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final key = _filterKeys[index];
                  final selected = _selectedFilter == index;
                  final count = _countFor(key);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedFilter = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF3FD16F)
                            : const Color(0xFF141822),
                        borderRadius: BorderRadius.circular(18),
                        border: selected
                            ? null
                            : Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                      ),
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: key == 'All' ? 'All' : '$key ',
                              style: vbText(
                                13,
                                color: selected ? Colors.black : Colors.white70,
                                weight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: '($count)',
                              style: vbText(
                                12,
                                color: selected ? Colors.black87 : Colors.white38,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 14),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: players.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 64,
                    ),
                    itemBuilder: (context, index) {
                      final p = players[index];
                      return _playerTile(
                        name: p['name']!,
                        subtitle: p['role']!,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => VolleyballPlayerProfileScreen(
                                playerName: p['name']!,
                                teamName: widget.teamName,
                                positionLabel: p['role']!,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  Text('Support Staff', style: vbText(14, color: Colors.white54)),
                  const SizedBox(height: 10),
                  for (final staff in _supportStaff)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: (MediaQuery.of(context).size.width - 42) / 2,
                        height: 64,
                        child: _playerTile(
                          name: staff['name']!,
                          subtitle: staff['role']!,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => VolleyballPlayerProfileScreen(
                                  playerName: staff['name']!,
                                  teamName: widget.teamName,
                                  positionLabel: staff['role']!,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _playerTile({
    required String name,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: vbCardDecoration(radius: 14, color: VbColors.cardAlt),
        child: Row(
          children: [
            VbLogoBox(
              initials: vbInitials(name, fallback: 'PL'),
              size: 36,
              circle: true,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(12.5, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(11, color: Colors.white38, weight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
