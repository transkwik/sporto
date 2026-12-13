import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import '../dummy_volleyball_data.dart';
import '../live_match_volleyball/volleyball_live_match_detail_screen.dart';
import 'vb_overview_common.dart';
import 'volleyball_matches_tab.dart';
import 'volleyball_points_table_tab.dart';
import 'volleyball_stats_tab.dart';
import 'volleyball_teams_tab.dart';
import 'volleyball_tournament_prizes_screen.dart';

/// Volleyball Tournament Overview screen opened when tapping a Volleyball Live
/// card in [VolleyballTournamentHub], with 7 tabs:
/// Overview, Matches, Teams, Points Table, Stats, Venues, Info.
class VolleyballTournamentOverviewScreen extends StatefulWidget {
  const VolleyballTournamentOverviewScreen({
    super.key,
    required this.item,
  });

  final VolleyballMatchItem item;

  @override
  State<VolleyballTournamentOverviewScreen> createState() =>
      _VolleyballTournamentOverviewScreenState();
}

class _VolleyballTournamentOverviewScreenState
    extends State<VolleyballTournamentOverviewScreen> {
  static const List<String> _tabs = [
    'Overview',
    'Matches',
    'Teams',
    'Points Table',
    'Stats',
    'Venues',
    'Info',
  ];

  int _selectedTab = 0;

  List<Map<String, dynamic>> get _teams => [
        {'name': widget.item.teamA, 'players_count': 12},
        {'name': widget.item.teamB, 'players_count': 12},
        {'name': 'Ace Spikers', 'players_count': 12},
        {'name': 'Net Warriors', 'players_count': 12},
        {'name': 'Sunrise VC', 'players_count': 12},
        {'name': 'Orange Block', 'players_count': 12},
      ];

  @override
  Widget build(BuildContext context) {
    final m = widget.item;
    const durationLabel = '15 Dec - 20 Dec 2026';
    final city = m.venue.contains(',')
        ? m.venue.split(',').last.trim()
        : 'Hyderabad';

    return Scaffold(
      backgroundColor: VbColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: GlassBackButton(
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.tournamentTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(20, weight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                durationLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: vbText(
                                  12.5,
                                  color: Colors.white54,
                                  weight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              '·',
                              style: TextStyle(color: Colors.white38),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.location_on_outlined,
                              color: Colors.white54,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                city,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: vbText(
                                  12.5,
                                  color: Colors.white54,
                                  weight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  VbLogoBox(initials: m.initials, size: 56, radius: 14),
                ],
              ),
            ),
            VbUnderlineTabs(
              tabs: _tabs,
              selected: _selectedTab,
              onChanged: (i) => setState(() => _selectedTab = i),
            ),
            const Divider(color: Color(0xFF1D222D), height: 1),
            Expanded(
              child: switch (_selectedTab) {
                0 => _buildOverviewTab(durationLabel: durationLabel),
                1 => VolleyballMatchesTab(primaryMatch: m),
                2 => VolleyballTeamsTab(teams: _teams),
                3 => VolleyballPointsTableTab(teams: _teams),
                4 => VolleyballStatsTab(
                    tournamentName: m.tournamentTitle,
                    durationLabel: durationLabel,
                  ),
                5 => _buildVenuesTab(primaryVenue: m.venue, primaryCity: city),
                _ => _buildInfoTab(
                    tournamentName: m.tournamentTitle,
                    durationLabel: durationLabel,
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab({required String durationLabel}) {
    final m = widget.item;
    final teams = _teams;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Row(
          children: [
            Text('Featured Matches', style: vbText(14.5, color: Colors.white70)),
            const Spacer(),
            VbPickerLink(
              label: 'All Matches',
              onTap: () => setState(() => _selectedTab = 1),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _featuredMatchCard(
          teamA: m.teamA,
          teamB: m.teamB,
          isLive: true,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VolleyballLiveMatchDetailScreen(item: m),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        _featuredMatchCard(
          teamA: 'Ace Spikers',
          teamB: 'Net Warriors',
          isLive: true,
          onTap: () => setState(() => _selectedTab = 1),
        ),
        const SizedBox(height: 10),
        _featuredMatchCard(
          teamA: 'Sunrise VC',
          teamB: 'Orange Block',
          isLive: false,
          timeLine: '06:00 PM',
          dateLine: '16 Dec',
          onTap: () => setState(() => _selectedTab = 1),
        ),

        const SizedBox(height: 22),
        Row(
          children: [
            Text('Head To Head', style: vbText(14.5, color: Colors.white70)),
            const SizedBox(width: 8),
            Text(
              'Last 10 matches',
              style: vbText(12, color: Colors.white38, weight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: vbCardDecoration(radius: 18, color: VbColors.cardAlt),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    VbLogoBox(initials: vbInitials(m.teamA), size: 40, radius: 10),
                    const SizedBox(height: 8),
                    Text(
                      m.teamA,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: vbText(12, color: Colors.white54),
                    ),
                  ],
                ),
              ),
              Text(
                '${m.setsWonA}  -  ${m.setsWonB}',
                style: vbText(22, color: VbColors.blue, weight: FontWeight.w700),
              ),
              Expanded(
                child: Column(
                  children: [
                    VbLogoBox(initials: vbInitials(m.teamB), size: 40, radius: 10),
                    const SizedBox(height: 8),
                    Text(
                      m.teamB,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: vbText(12, color: Colors.white54),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),
        Text('Team Squads', style: vbText(14.5, color: Colors.white70)),
        const SizedBox(height: 12),
        SizedBox(
          height: 114,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: teams.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, index) {
              final name = teams[index]['name'] as String;
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => VolleyballTeamSquadScreen(teamName: name),
                    ),
                  );
                },
                child: Container(
                  width: 96,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  decoration: vbCardDecoration(radius: 14, color: VbColors.cardAlt),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      VbLogoBox(initials: vbInitials(name), size: 38, radius: 10),
                      const SizedBox(height: 8),
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: vbText(11.5, color: Colors.white70, height: 1.2),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 16),
        const Row(
          children: [
            Expanded(child: _StatPill(value: '16', label: 'Teams')),
            SizedBox(width: 10),
            Expanded(child: _StatPill(value: '₹999', label: 'Entry Fee')),
            SizedBox(width: 10),
            Expanded(child: _StatPill(value: '15 Dec', label: 'Kickoff')),
          ],
        ),

        const SizedBox(height: 22),
        Text('Series Info', style: vbText(14.5, color: Colors.white70)),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VolleyballTournamentPrizesScreen(
                  tournamentName: m.tournamentTitle,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF231810), Color(0xFF171312)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.amberAccent.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                const Text('🏆', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Text(
                  'Tournament Prizes',
                  style: vbText(
                    14.5,
                    color: AppColors.amberAccent,
                    weight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white70,
                  size: 20,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),
        Text('Series Info', style: vbText(14.5, color: Colors.white70)),
        const SizedBox(height: 10),
        VbKeyValueCard(
          rows: [
            VbKeyValueRow(label: 'Series', value: m.tournamentTitle),
            const VbKeyValueRow(label: 'Host', value: 'India'),
            VbKeyValueRow(label: 'Duration', value: durationLabel),
            const VbKeyValueRow(label: 'Format', value: 'Best of 5 Sets'),
          ],
        ),
      ],
    );
  }

  Widget _featuredMatchCard({
    required String teamA,
    required String teamB,
    required bool isLive,
    String timeLine = '06:00 PM',
    String dateLine = '16 Dec',
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: vbCardDecoration(color: VbColors.cardAlt),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  VbLogoBox(initials: vbInitials(teamA), size: 38, radius: 10),
                  const SizedBox(height: 8),
                  Text(
                    teamA,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: vbText(12, color: Colors.white54),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: isLive
                  ? const VbLiveLabel()
                  : Column(
                      children: [
                        Text(
                          timeLine,
                          style: vbText(
                            11,
                            color: Colors.white54,
                            weight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(dateLine, style: vbText(14, weight: FontWeight.w700)),
                      ],
                    ),
            ),
            Expanded(
              child: Column(
                children: [
                  VbLogoBox(initials: vbInitials(teamB), size: 38, radius: 10),
                  const SizedBox(height: 8),
                  Text(
                    teamB,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: vbText(12, color: Colors.white54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVenuesTab({
    required String primaryVenue,
    required String primaryCity,
  }) {
    final venues = [
      {
        'name': primaryVenue.isNotEmpty ? primaryVenue : 'KPHB Indoor Stadium',
        'city': primaryCity,
        'matches': '10 Matches',
      },
      {
        'name': 'Gachibowli Indoor Stadium',
        'city': 'Hyderabad',
        'matches': '6 Matches',
      },
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Text('India', style: vbText(18, color: Colors.white54)),
        const SizedBox(height: 14),
        for (int i = 0; i < venues.length; i++) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: vbCardDecoration(radius: 14, color: VbColors.cardAlt),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        venues[i]['name']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: vbText(15, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${venues[i]['city']}  ·  ${venues[i]['matches']}',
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
          if (i != venues.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildInfoTab({
    required String tournamentName,
    required String durationLabel,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        VbKeyValueCard(
          rows: [
            VbKeyValueRow(label: 'Series', value: tournamentName),
            const VbKeyValueRow(label: 'Host', value: 'India'),
            VbKeyValueRow(label: 'Duration', value: durationLabel),
            const VbKeyValueRow(label: 'Format', value: 'Best of 5 Sets'),
            const VbKeyValueRow(label: 'Broadcaster', value: 'Spoto'),
          ],
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1914),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF3A3324).withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: vbText(16, weight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(
            label,
            style: vbText(11.5, color: Colors.white54, weight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
