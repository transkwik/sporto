import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import 'tournament_cricket_player_profile_screen.dart';

/// Teams tab inside [TournamentCricketOverviewScreen]: lists participating
/// teams with player counts and opens [TournamentCricketTeamSquadScreen].
class TournamentCricketTeamsTab extends StatelessWidget {
  const TournamentCricketTeamsTab({
    super.key,
    required this.teams,
  });

  final List<Map<String, dynamic>> teams;

  String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final t = name.trim();
    return t.isEmpty ? 'TM' : t.substring(0, t.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      itemCount: teams.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final team = teams[index];
        final name = team['name']?.toString() ?? 'Team';
        final count = team['players_count']?.toString() ?? '15';
        final logoUrl = team['logo']?.toString();

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TournamentCricketTeamSquadScreen(
                  teamName: name,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF121620),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF28241C),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: logoUrl != null && logoUrl.startsWith('http')
                      ? Image.network(
                          logoUrl,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Text(
                            _initials(name),
                            style: GoogleFonts.quicksand(
                              color: AppColors.amberAccent,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        )
                      : Text(
                          _initials(name),
                          style: GoogleFonts.quicksand(
                            color: AppColors.amberAccent,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$count Players',
                        style: GoogleFonts.quicksand(
                          color: Colors.white38,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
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

/// Team Squad screen opened when tapping a team in [TournamentCricketTeamsTab]
/// or the Team Squads strip on [TournamentCricketOverviewScreen].
class TournamentCricketTeamSquadScreen extends StatefulWidget {
  const TournamentCricketTeamSquadScreen({
    super.key,
    required this.teamName,
  });

  final String teamName;

  @override
  State<TournamentCricketTeamSquadScreen> createState() =>
      _TournamentCricketTeamSquadScreenState();
}

class _TournamentCricketTeamSquadScreenState
    extends State<TournamentCricketTeamSquadScreen> {
  int _selectedFilter = 0;

  static const List<Map<String, String>> _players = [
    {'name': 'Shravan Prajapati', 'role': 'RH Bat', 'cat': 'Bat', 'fullRole': 'Right Handed Batter'},
    {'name': 'Kunal Kumar', 'role': 'RH Bat', 'cat': 'Bat', 'fullRole': 'Right Handed Batter'},
    {'name': 'Amit Sen', 'role': 'RH Bat', 'cat': 'Bat', 'fullRole': 'Right Handed Batter'},
    {'name': 'Ritik P', 'role': 'RH Bat', 'cat': 'Bat', 'fullRole': 'Right Handed Batter'},
    {'name': 'Pavan K', 'role': 'RH Bat', 'cat': 'Bat', 'fullRole': 'Right Handed Batter'},
    {'name': 'Rohit Verma', 'role': 'LH Bat', 'cat': 'Bat', 'fullRole': 'Left Handed Batter'},
    {'name': 'Arjun Reddy', 'role': 'All Rounder', 'cat': 'AR', 'fullRole': 'All Rounder'},
    {'name': 'Venkat Reddy', 'role': 'All Rounder', 'cat': 'AR', 'fullRole': 'All Rounder'},
    {'name': 'Nikhil Rao', 'role': 'All Rounder', 'cat': 'AR', 'fullRole': 'All Rounder'},
    {'name': 'Karthik R', 'role': 'All Rounder', 'cat': 'AR', 'fullRole': 'All Rounder'},
    {'name': 'Sandeep L', 'role': 'Wicket Keeper', 'cat': 'WK', 'fullRole': 'Wicket Keeper'},
    {'name': 'Vamsi T', 'role': 'Wicket Keeper', 'cat': 'WK', 'fullRole': 'Wicket Keeper'},
    {'name': 'Naveen R', 'role': 'Spinner', 'cat': 'Bowl', 'fullRole': 'Right Arm Off-break Spinner'},
    {'name': 'Kiran B', 'role': 'Spinner', 'cat': 'Bowl', 'fullRole': 'Leg Spinner'},
    {'name': 'Suresh M', 'role': 'Pacer', 'cat': 'Bowl', 'fullRole': 'Right Arm Fast Bowler'},
    {'name': 'Manoj K', 'role': 'Pacer', 'cat': 'Bowl', 'fullRole': 'Left Arm Fast Bowler'},
    {'name': 'Srinivas N', 'role': 'Pacer', 'cat': 'Bowl', 'fullRole': 'Right Arm Medium Pacer'},
    {'name': 'Praveen R', 'role': 'Pacer', 'cat': 'Bowl', 'fullRole': 'Right Arm Fast Bowler'},
  ];

  static const List<Map<String, String>> _supportStaff = [
    {'name': 'Shravan Prajapati', 'role': 'Head Coach'},
  ];

  List<String> get _filterKeys => const ['All', 'Bat', 'Bowl', 'AR', 'WK'];

  int _countFor(String key) {
    if (key == 'All') return _players.length;
    return _players.where((p) => p['cat'] == key).length;
  }

  List<Map<String, String>> get _visiblePlayers {
    final key = _filterKeys[_selectedFilter];
    if (key == 'All') return _players;
    return _players.where((p) => p['cat'] == key).toList();
  }

  String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final t = name.trim();
    return t.isEmpty ? 'PL' : t.substring(0, t.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final players = _visiblePlayers;

    return Scaffold(
      backgroundColor: const Color(0xFF090D12),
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
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Role filter chips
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
                              style: GoogleFonts.quicksand(
                                color: selected ? Colors.black : Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: '($count)',
                              style: GoogleFonts.quicksand(
                                color: selected
                                    ? Colors.black87
                                    : Colors.white38,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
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
                              builder: (_) =>
                                  TournamentCricketPlayerProfileScreen(
                                playerName: p['name']!,
                                teamName: widget.teamName,
                                roleLabel: p['fullRole']!,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Support Staff',
                    style: GoogleFonts.quicksand(
                      color: Colors.white54,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final staff in _supportStaff)
                    SizedBox(
                      width: (MediaQuery.of(context).size.width - 42) / 2,
                      child: _playerTile(
                        name: staff['name']!,
                        subtitle: staff['role']!,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  TournamentCricketPlayerProfileScreen(
                                playerName: staff['name']!,
                                teamName: widget.teamName,
                                roleLabel: staff['role']!,
                              ),
                            ),
                          );
                        },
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
        decoration: BoxDecoration(
          color: const Color(0xFF131720),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFF28241C),
                shape: BoxShape.circle,
              ),
              child: Text(
                _initials(name),
                style: GoogleFonts.quicksand(
                  color: AppColors.amberAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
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
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white38,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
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
}
