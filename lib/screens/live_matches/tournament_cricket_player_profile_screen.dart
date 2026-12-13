import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';

/// Player profile screen opened from a player card inside
/// [TournamentCricketTeamSquadScreen], with Overview, Matches, and Player Info tabs.
class TournamentCricketPlayerProfileScreen extends StatefulWidget {
  const TournamentCricketPlayerProfileScreen({
    super.key,
    required this.playerName,
    required this.teamName,
    required this.roleLabel,
    this.age = 28,
    this.avatarUrl,
  });

  final String playerName;
  final String teamName;
  final String roleLabel;
  final int age;
  final String? avatarUrl;

  @override
  State<TournamentCricketPlayerProfileScreen> createState() =>
      _TournamentCricketPlayerProfileScreenState();
}

class _TournamentCricketPlayerProfileScreenState
    extends State<TournamentCricketPlayerProfileScreen> {
  static const List<String> _tabs = ['Overview', 'Matches', 'Player Info'];

  int _selectedTab = 0;
  String _ballFilter = 'All Balls';
  bool _searchOpen = false;
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _expandedTournaments = {0};

  static const List<Map<String, dynamic>> _recentForm = [
    {'runs': '25', 'balls': '(32)', 'vs': 'vs Delhi W'},
    {'runs': '0', 'balls': '(1)', 'vs': 'vs Zoto W'},
    {'runs': '18', 'balls': '(18)', 'vs': 'vs Thunder B'},
    {'runs': '44', 'balls': '(26)', 'vs': 'vs Royal S'},
  ];

  static const List<Map<String, dynamic>> _tournamentHistory = [
    {
      'title': 'Asia Cup 2026',
      'initials': 'AC',
      'subtitle': '15 Dec - 20 Dec 2026 · Hyd Highlander',
      'runs': '364',
      'inns': '11',
      'sr': '89.00',
      'avg': '29.00',
      'rows': [
        {'score': '25', 'balls': '(32)', 'date': '19 Dec', 'match': '23rd, T20 vs Delhi W'},
        {'score': '0', 'balls': '(1)', 'date': '19 Dec', 'match': '22nd, T20 vs Zoto W'},
        {'score': '18', 'balls': '(18)', 'date': '18 Dec', 'match': '19th, T20 vs Thunder B'},
        {'score': '1', 'balls': '(4)', 'date': '16 Dec', 'match': '13th, T20 vs Royal S'},
      ],
    },
    {
      'title': 'Jaipur Tournament 2026',
      'initials': 'JR',
      'subtitle': '02 Mar - 20 Apr 2026 · Jaipur Royal',
      'runs': '218',
      'inns': '7',
      'sr': '112.40',
      'avg': '31.14',
      'rows': [
        {'score': '54', 'balls': '(36)', 'date': '18 Apr', 'match': '14th, T20 vs Hyd H'},
        {'score': '31', 'balls': '(24)', 'date': '12 Apr', 'match': '9th, T20 vs Delhi W'},
      ],
    },
    {
      'title': 'National T20 2025',
      'initials': 'NT',
      'subtitle': '06 Nov - 06 Dec 2025 · Hyd Highlander',
      'runs': '185',
      'inns': '6',
      'sr': '104.50',
      'avg': '30.83',
      'rows': [
        {'score': '42', 'balls': '(29)', 'date': '02 Dec', 'match': '11th, T20 vs Mumbai C'},
      ],
    },
    {
      'title': 'Mumbai Cup 2025',
      'initials': 'MC',
      'subtitle': '01 Jul - 1 Aug 2025 · Hyd Highlander',
      'runs': '142',
      'inns': '5',
      'sr': '98.60',
      'avg': '28.40',
      'rows': [
        {'score': '38', 'balls': '(31)', 'date': '25 Jul', 'match': '7th, T20 vs Pune K'},
      ],
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final t = name.trim();
    return t.isEmpty ? 'PL' : t.substring(0, t.length >= 2 ? 2 : 1).toUpperCase();
  }

  void _openBallFilterSheet() {
    const options = ['All Balls', 'Leather Ball', 'Tennis Ball'];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF141822),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filter by Balls',
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (final opt in options)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  title: Text(
                    opt,
                    style: GoogleFonts.quicksand(
                      color: opt == _ballFilter
                          ? const Color(0xFF59B7FF)
                          : Colors.white70,
                      fontSize: 14,
                      fontWeight: opt == _ballFilter
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: opt == _ballFilter
                      ? const Icon(
                          Icons.check_rounded,
                          color: Color(0xFF59B7FF),
                          size: 18,
                        )
                      : null,
                  onTap: () {
                    setState(() => _ballFilter = opt);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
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
                          widget.playerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${widget.teamName}  ·  ${widget.age} yrs',
                          style: GoogleFonts.quicksand(
                            color: Colors.white54,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF28241C),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: widget.avatarUrl != null &&
                            widget.avatarUrl!.startsWith('http')
                        ? Image.network(
                            widget.avatarUrl!,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _avatarFallback(),
                          )
                        : _avatarFallback(),
                  ),
                ],
              ),
            ),
            _buildTabBar(),
            const Divider(color: Color(0xFF1D222D), height: 1),
            Expanded(
              child: _selectedTab == 0
                  ? _buildOverviewTab()
                  : _selectedTab == 1
                      ? _buildMatchesTab()
                      : _buildPlayerInfoTab(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarFallback() {
    return Text(
      _initials(widget.playerName),
      style: GoogleFonts.quicksand(
        color: AppColors.amberAccent,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _buildTabBar() {
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          const SizedBox(width: 16),
          for (int i = 0; i < _tabs.length; i++) ...[
            GestureDetector(
              onTap: () => setState(() => _selectedTab = i),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _tabs[i],
                    style: GoogleFonts.quicksand(
                      color: _selectedTab == i ? Colors.white : Colors.white54,
                      fontSize: 14,
                      fontWeight:
                          _selectedTab == i ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 2.5,
                    width: _selectedTab == i ? 60 : 0,
                    decoration: BoxDecoration(
                      color: AppColors.amberAccent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF11151E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.sports_cricket_rounded,
                color: Colors.white70,
                size: 16,
              ),
              const SizedBox(width: 10),
              Text(
                widget.roleLabel,
                style: GoogleFonts.quicksand(
                  color: Colors.white70,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Text(
              'Recent Form',
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '(Last played on 16 Dec)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.quicksand(
                  color: Colors.white38,
                  fontSize: 11.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => _selectedTab = 1),
              child: Text(
                'See More',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF59B7FF),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _recentForm.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final f = _recentForm[i];
              return Container(
                width: 90,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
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
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${f['runs']} ',
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFF59B7FF),
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          TextSpan(
                            text: f['balls'] as String,
                            style: GoogleFonts.quicksand(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      f['vs'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.quicksand(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _openBallFilterSheet,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF131720),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: [
                Text(
                  'Filter by Balls',
                  style: GoogleFonts.quicksand(
                    color: Colors.white70,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  _ballFilter,
                  style: GoogleFonts.quicksand(
                    color: const Color(0xFF59B7FF),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF59B7FF),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        _careerHeader('Batting Career', '(Right Handed)'),
        const SizedBox(height: 10),
        _statGridCard([
          [
            const _StatCell('4', 'Matches'),
            const _StatCell('4', 'Innings'),
            const _StatCell('87', 'Runs'),
            const _StatCell('74', 'High Score', valueColor: AppColors.amberAccent),
          ],
        ]),
        const SizedBox(height: 10),
        _statGridCard([
          [
            const _StatCell('2', '100s'),
            const _StatCell('4', '50s'),
            const _StatCell('103.54', 'Strike Rate', valueColor: Color(0xFF46E67A)),
            const _StatCell('29.00', 'Avg'),
          ],
          [
            const _StatCell('64', 'Sixes', valueColor: Color(0xFFD964E8)),
            const _StatCell('18', 'Fours', valueColor: Color(0xFFD964E8)),
            const _StatCell('1', 'Duck Out'),
            const _StatCell('#1', 'Rank', valueColor: AppColors.amberAccent),
          ],
        ]),
        const SizedBox(height: 20),
        _careerHeader('Bowling & Fielding', '(Right Arm Off-break)'),
        const SizedBox(height: 10),
        _statGridCard([
          [
            const _StatCell('10', 'Overs'),
            const _StatCell('14', 'Wickets', valueColor: Color(0xFFFF5A52)),
            const _StatCell('5-34', 'Best Figures', valueColor: Color(0xFF46E67A)),
          ],
        ]),
        const SizedBox(height: 10),
        _statGridCard(
          [
            [
              const _StatCell('4.21', 'Economy'),
              const _StatCell('103.54', 'Strike Rate', valueColor: Color(0xFF46E67A)),
              const _StatCell('#1', 'Avg'),
              const _StatCell('#4', 'Rank', valueColor: AppColors.amberAccent),
            ],
            [
              const _StatCell('0', '5 wkt'),
              const _StatCell('2', '3 wkt'),
              const _StatCell('1', 'Maiden'),
              const _StatCell('10', 'Dot Balls', valueColor: Color(0xFF59B7FF)),
            ],
          ],
          footer: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: GoogleFonts.quicksand(
                  color: Colors.white54,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
                children: const [
                  TextSpan(text: 'Catches / Run-outs  '),
                  TextSpan(
                    text: '2/1',
                    style: TextStyle(
                      color: Color(0xFFD964E8),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(
              'About Player',
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _selectedTab = 2),
              child: Text(
                'Player Info',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF59B7FF),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _aboutCard(),
      ],
    );
  }

  Widget _careerHeader(String title, String sub) {
    return Row(
      children: [
        Text(
          title,
          style: GoogleFonts.quicksand(
            color: Colors.white70,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.quicksand(
              color: Colors.white38,
              fontSize: 11.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statGridCard(List<List<_StatCell>> rows, {Widget? footer}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF131720),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          for (int r = 0; r < rows.length; r++) ...[
            Row(
              children: [
                for (final cell in rows[r])
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          cell.value,
                          style: GoogleFonts.quicksand(
                            color: cell.valueColor,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cell.label,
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
            if (r != rows.length - 1) const SizedBox(height: 16),
          ],
          if (footer != null) footer,
        ],
      ),
    );
  }

  Widget _buildMatchesTab() {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _tournamentHistory.where((t) {
      if (query.isEmpty) return true;
      return (t['title'] as String).toLowerCase().contains(query) ||
          (t['subtitle'] as String).toLowerCase().contains(query);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Row(
          children: [
            Text(
              'All Matches',
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _searchOpen = !_searchOpen),
              child: const Icon(
                Icons.search_rounded,
                color: Colors.white70,
                size: 20,
              ),
            ),
          ],
        ),
        if (_searchOpen) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: GoogleFonts.quicksand(color: Colors.white, fontSize: 13.5),
            decoration: InputDecoration(
              hintText: 'Search tournament...',
              hintStyle: GoogleFonts.quicksand(
                color: Colors.white38,
                fontSize: 13.5,
              ),
              filled: true,
              fillColor: const Color(0xFF141822),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        for (int i = 0; i < filtered.length; i++) ...[
          _buildTournamentHistoryCard(filtered[i], i),
          if (i != filtered.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildTournamentHistoryCard(Map<String, dynamic> t, int index) {
    final isExpanded = _expandedTournaments.contains(index);
    final rows = (t['rows'] as List).cast<Map<String, String>>();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedTournaments.remove(index);
                } else {
                  _expandedTournaments.add(index);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF28241C),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      t['initials'] as String,
                      style: GoogleFonts.quicksand(
                        color: AppColors.amberAccent,
                        fontSize: 14,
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
                          t['title'] as String,
                          style: GoogleFonts.quicksand(
                            color: const Color(0xFF59B7FF),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          t['subtitle'] as String,
                          style: GoogleFonts.quicksand(
                            color: Colors.white38,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: Colors.white54,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                children: [
                  _statGridCard([
                    [
                      _StatCell(t['runs'] as String, 'Runs'),
                      _StatCell(t['inns'] as String, 'Inns'),
                      _StatCell(t['sr'] as String, 'Strike Rate'),
                      _StatCell(t['avg'] as String, 'Avg'),
                    ],
                  ]),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Score',
                            style: GoogleFonts.quicksand(
                              color: Colors.white38,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Date',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.quicksand(
                              color: Colors.white38,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text(
                            'Match',
                            textAlign: TextAlign.right,
                            style: GoogleFonts.quicksand(
                              color: Colors.white38,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (int r = 0; r < rows.length; r++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${rows[r]['score']} ',
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text: rows[r]['balls'],
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white38,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              rows[r]['date']!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.quicksand(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Text(
                              rows[r]['match']!,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.quicksand(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (r != rows.length - 1)
                      Divider(
                        color: Colors.white.withValues(alpha: 0.05),
                        height: 1,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlayerInfoTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Text(
          'In Match',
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
              _kvRow('Role', widget.roleLabel),
              Divider(color: Colors.white.withValues(alpha: 0.06), height: 24),
              _kvRow('Bats', 'Right Handed'),
              Divider(color: Colors.white.withValues(alpha: 0.06), height: 24),
              _kvRow('Bowl', 'Right Arm off-break · Spinner'),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'About Player',
          style: GoogleFonts.quicksand(
            color: Colors.white70,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        _aboutCard(),
      ],
    );
  }

  Widget _aboutCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          _kvRow('Name', widget.playerName),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 24),
          _kvRow('Birth', '03 Jan 1998'),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 24),
          _kvRow('Height', 'NA', mutedValue: true),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 24),
          _kvRow('Nationality', 'India'),
        ],
      ),
    );
  }

  Widget _kvRow(String label, String value, {bool mutedValue = false}) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.quicksand(
            color: Colors.white38,
            fontSize: 13.5,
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
              color: mutedValue ? Colors.white38 : Colors.white70,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCell {
  const _StatCell(
    this.value,
    this.label, {
    this.valueColor = Colors.white,
  });

  final String value;
  final String label;
  final Color valueColor;
}
