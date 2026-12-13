import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/match_data_parser.dart';
import '../Matches/lmatch_detail_screen.dart';
import 'tournament_cricket_matches_tab.dart';
import 'tournament_cricket_points_table_tab.dart';
import 'tournament_cricket_prizes_screen.dart';
import 'tournament_cricket_stats_tab.dart';
import 'tournament_cricket_teams_tab.dart';

/// Tournament Overview screen opened when tapping a Cricket Live card in the
/// Tournaments bottom-navigation tab.
class TournamentCricketOverviewScreen extends StatefulWidget {
  const TournamentCricketOverviewScreen({
    super.key,
    required this.matchData,
    this.relatedMatches = const [],
  });

  final Map<String, dynamic> matchData;
  final List<Map<String, dynamic>> relatedMatches;

  @override
  State<TournamentCricketOverviewScreen> createState() =>
      _TournamentCricketOverviewScreenState();
}

class _TournamentCricketOverviewScreenState
    extends State<TournamentCricketOverviewScreen> {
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

  String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final t = name.trim();
    if (t.isEmpty) return 'TM';
    return t.substring(0, t.length >= 2 ? 2 : 1).toUpperCase();
  }

  String? _imageUrl(dynamic node) {
    if (node is! Map) return null;
    for (final key in [
      'logo_url',
      'logo',
      'image_url',
      'banner_url',
      'avatar_url',
    ]) {
      final v = node[key]?.toString().trim();
      if (v != null && v.isNotEmpty && v.startsWith('http')) return v;
    }
    return null;
  }

  void _openMatch(Map<String, dynamic> data) {
    final id = int.tryParse(data['id']?.toString() ?? '');
    if (id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LiveMatchDetailScreen(matchId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.matchData;
    final tNode = m['tournament'] is Map
        ? Map<String, dynamic>.from(m['tournament'] as Map)
        : <String, dynamic>{};

    final tournamentId = int.tryParse(
      (tNode['id'] ?? m['tournament_id'] ?? '').toString(),
    );
    final tournamentName =
        tNode['name']?.toString() ?? m['title']?.toString() ?? 'Asia Cup 2026';
    final tournamentLogo = _imageUrl(tNode);
    final city =
        m['venue']?['city']?.toString() ??
        tNode['city']?.toString() ??
        m['venue']?['name']?.toString() ??
        'Hyderabad';

    final startRaw =
        tNode['start_date'] ??
        tNode['tournament_start_date'] ??
        m['schedule']?['start_at'];
    final endRaw = tNode['end_date'] ?? tNode['tournament_end_date'];
    String durationLabel = '15 Dec - 20 Dec 2026';
    String kickoffLabel = '2 Aug';
    try {
      if (startRaw != null) {
        final s = DateTime.parse(startRaw.toString()).toLocal();
        kickoffLabel = DateFormat('d MMM').format(s);
        if (endRaw != null) {
          final e = DateTime.parse(endRaw.toString()).toLocal();
          durationLabel =
              '${DateFormat('d MMM').format(s)} - ${DateFormat('d MMM yyyy').format(e)}';
        } else {
          durationLabel = DateFormat('d MMM yyyy').format(s);
        }
      }
    } catch (_) {}

    final maxTeams =
        tNode['max_teams']?.toString() ??
        tNode['teams_count']?.toString() ??
        '32';
    final rawFee = tNode['registration_fee']?.toString();
    final entryFee = (rawFee != null && rawFee.isNotEmpty)
        ? (rawFee.startsWith('₹') ? rawFee : '₹$rawFee')
        : '₹999';
    final formatName =
        tNode['format']?.toString() ??
        m['sport_format']?['name']?.toString() ??
        'Super Over Challenge';
    final hostName = tNode['country']?.toString() ?? 'India';

    final teamA = MatchDataParser.team(m, isA: true);
    final teamB = MatchDataParser.team(m, isA: false);
    final teamALogo = _imageUrl(m['team_a']);
    final teamBLogo = _imageUrl(m['team_b']);

    return Scaffold(
      backgroundColor: const Color(0xFF090D12),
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
                          tournamentName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                durationLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.quicksand(
                                  color: Colors.white54,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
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
                                style: GoogleFonts.quicksand(
                                  color: Colors.white54,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _LogoSquare(
                    url: tournamentLogo,
                    initials: _initials(tournamentName),
                    size: 56,
                    radius: 14,
                  ),
                ],
              ),
            ),
            _buildTabBar(),
            const Divider(color: Color(0xFF1D222D), height: 1),
            Expanded(
              child: _selectedTab == 0
                  ? _buildOverviewTab(
                      tournamentId: tournamentId,
                      tournamentName: tournamentName,
                      durationLabel: durationLabel,
                      kickoffLabel: kickoffLabel,
                      maxTeams: maxTeams,
                      entryFee: entryFee,
                      formatName: formatName,
                      hostName: hostName,
                      teamAName: teamA.name,
                      teamBName: teamB.name,
                      teamALogo: teamALogo,
                      teamBLogo: teamBLogo,
                    )
                  : _selectedTab == 1
                      ? TournamentCricketMatchesTab(
                          tournamentId: tournamentId,
                          primaryMatch: widget.matchData,
                          relatedMatches: widget.relatedMatches,
                          onOpenMatch: _openMatch,
                        )
                      : _selectedTab == 2
                          ? TournamentCricketTeamsTab(
                              teams: [
                                {
                                  'name': teamA.name,
                                  'players_count': 22,
                                  'logo': teamALogo,
                                },
                                {
                                  'name': teamB.name,
                                  'players_count': 15,
                                  'logo': teamBLogo,
                                },
                                {
                                  'name': 'Zoto Warrior',
                                  'players_count': 15,
                                  'logo': null,
                                },
                                {
                                  'name': 'Jaipur Royal',
                                  'players_count': 15,
                                  'logo': null,
                                },
                                {
                                  'name': 'Thunder Titans',
                                  'players_count': 15,
                                  'logo': null,
                                },
                                {
                                  'name': 'Royal Smashers',
                                  'players_count': 15,
                                  'logo': null,
                                },
                              ],
                            )
                          : _selectedTab == 3
                              ? TournamentCricketPointsTableTab(
                                  teams: [
                                    {'name': teamA.name, 'logo': teamALogo},
                                    {'name': teamB.name, 'logo': teamBLogo},
                                    {'name': 'Zoto Warrior', 'logo': null},
                                    {'name': 'Jaipur Royal', 'logo': null},
                                    {'name': 'Thunder Titans', 'logo': null},
                                    {'name': 'Royal Smashers', 'logo': null},
                                  ],
                                )
                              : _selectedTab == 4
                                  ? TournamentCricketStatsTab(
                                      tournamentName: tournamentName,
                                      durationLabel: durationLabel,
                                      teamName: teamA.name,
                                    )
                                  : _selectedTab == 5
                                      ? _buildVenuesTab(
                                          hostName: hostName,
                                          primaryVenue:
                                              m['venue']?['name']?.toString(),
                                          primaryCity: city,
                                        )
                                      : _buildInfoTab(
                                          tournamentName: tournamentName,
                                          hostName: hostName,
                                          durationLabel: durationLabel,
                                          formatName: formatName,
                                        ),
            ),
          ],
        ),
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
          return GestureDetector(
            onTap: () => setState(() => _selectedTab = index),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _tabs[index],
                  style: GoogleFonts.quicksand(
                    color: isSelected ? Colors.white : Colors.white54,
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 2.5,
                  width: isSelected ? 54 : 0,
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

  Widget _buildOverviewTab({
    required int? tournamentId,
    required String tournamentName,
    required String durationLabel,
    required String kickoffLabel,
    required String maxTeams,
    required String entryFee,
    required String formatName,
    required String hostName,
    required String teamAName,
    required String teamBName,
    required String? teamALogo,
    required String? teamBLogo,
  }) {
    final featured = <Map<String, dynamic>>[
      widget.matchData,
      ...widget.relatedMatches
          .where((e) => e['id'] != widget.matchData['id'])
          .take(2),
    ];

    final squadCards = [
      {'name': teamAName, 'logo': teamALogo},
      {'name': teamBName, 'logo': teamBLogo},
      {'name': 'Soto Titans', 'logo': null},
      {'name': 'Star Squad', 'logo': null},
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Row(
          children: [
            Text(
              'Featured Matches',
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _selectedTab = 1),
              child: Row(
                children: [
                  Text(
                    'All Matches',
                    style: GoogleFonts.quicksand(
                      color: const Color(0xFF59B7FF),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF59B7FF),
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < featured.length; i++) ...[
          _buildFeaturedMatchRow(featured[i]),
          if (i != featured.length - 1) const SizedBox(height: 10),
        ],
        const SizedBox(height: 22),
        Row(
          children: [
            Text(
              'Head To Head',
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Last 10 matches',
              style: GoogleFonts.quicksand(
                color: Colors.white38,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            color: const Color(0xFF131720),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    _LogoSquare(
                      url: null,
                      initials: _initials(teamAName),
                      size: 40,
                      radius: 10,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      teamAName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.quicksand(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '0  -  0',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF59B7FF),
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    _LogoSquare(
                      url: null,
                      initials: _initials(teamBName),
                      size: 40,
                      radius: 10,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      teamBName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.quicksand(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Team Squads',
          style: GoogleFonts.quicksand(
            color: Colors.white70,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 114,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: squadCards.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final s = squadCards[index];
              final name = s['name'] ?? 'Team';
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
                  width: 96,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131720),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LogoSquare(
                        url: s['logo'],
                        initials: _initials(name),
                        size: 38,
                        radius: 10,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.quicksand(
                          color: Colors.white70,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _StatPill(value: maxTeams, label: 'Teams')),
            const SizedBox(width: 10),
            Expanded(child: _StatPill(value: entryFee, label: 'Entry Fee')),
            const SizedBox(width: 10),
            Expanded(child: _StatPill(value: kickoffLabel, label: 'Kickoff')),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'Series Info',
          style: GoogleFonts.quicksand(
            color: Colors.white70,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TournamentCricketPrizesScreen(
                  tournamentName: tournamentName,
                  tournamentId: tournamentId,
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
                  style: GoogleFonts.quicksand(
                    color: AppColors.amberAccent,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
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
        Text(
          'Series Info',
          style: GoogleFonts.quicksand(
            color: Colors.white70,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF121620),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            children: [
              _infoRow('Series', tournamentName),
              const SizedBox(height: 12),
              _infoRow('Host', hostName),
              const SizedBox(height: 12),
              _infoRow('Duration', durationLabel),
              const SizedBox(height: 12),
              _infoRow('Format', formatName),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedMatchRow(Map<String, dynamic> data) {
    final teamA = MatchDataParser.team(data, isA: true);
    final teamB = MatchDataParser.team(data, isA: false);
    final logoA = _imageUrl(data['team_a']);
    final logoB = _imageUrl(data['team_b']);
    final status = (data['status_label'] ?? data['status_key'] ?? 'live')
        .toString()
        .toLowerCase();
    final isLive = status.contains('live') || status.contains('progress');
    final start = MatchDataParser.startTime(data);

    return GestureDetector(
      onTap: () => _openMatch(data),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF131720),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  _LogoSquare(
                    url: logoA,
                    initials: _initials(teamA.name),
                    size: 38,
                    radius: 10,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    teamA.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.quicksand(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: isLive
                  ? Row(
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
                          'Live',
                          style: GoogleFonts.quicksand(
                            color: const Color(0xFFFF5A52),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Text(
                          start != null
                              ? DateFormat('hh:mm a').format(start)
                              : '09:00 AM',
                          style: GoogleFonts.quicksand(
                            color: Colors.white54,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          start != null
                              ? DateFormat('dd MMM').format(start)
                              : '04 Dec',
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
            Expanded(
              child: Column(
                children: [
                  _LogoSquare(
                    url: logoB,
                    initials: _initials(teamB.name),
                    size: 38,
                    radius: 10,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    teamB.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.quicksand(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVenuesTab({
    required String hostName,
    required String? primaryVenue,
    required String primaryCity,
  }) {
    final venues = <Map<String, String>>[
      {
        'name': (primaryVenue != null && primaryVenue.trim().isNotEmpty)
            ? primaryVenue
            : 'Stadium',
        'city': primaryCity,
        'matches': '10 Matches',
      },
      {
        'name': 'Motera Stadium',
        'city': 'Ahmedabad',
        'matches': '6 Matches',
      },
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Text(
          hostName,
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        for (int i = 0; i < venues.length; i++) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              color: const Color(0xFF131720),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        venues[i]['name']!,
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${venues[i]['city']}  ·  ${venues[i]['matches']}',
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
          if (i != venues.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildInfoTab({
    required String tournamentName,
    required String hostName,
    required String durationLabel,
    required String formatName,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF121620),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            children: [
              _infoRow('Series', tournamentName),
              const SizedBox(height: 18),
              _infoRow('Host', hostName),
              const SizedBox(height: 18),
              _infoRow('Duration', durationLabel),
              const SizedBox(height: 18),
              _infoRow('Format', formatName),
              const SizedBox(height: 18),
              _infoRow('Broadcaster', 'Spoto'),
            ],
          ),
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
          Text(
            value,
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: GoogleFonts.quicksand(
              color: Colors.white54,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoSquare extends StatelessWidget {
  const _LogoSquare({
    required this.url,
    required this.initials,
    required this.size,
    required this.radius,
  });

  final String? url;
  final String initials;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF28241C),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: url != null
          ? Image.network(
              url!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _initialsText(),
            )
          : _initialsText(),
    );
  }

  Widget _initialsText() {
    return Text(
      initials,
      style: GoogleFonts.quicksand(
        color: AppColors.amberAccent,
        fontSize: size * 0.34,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
