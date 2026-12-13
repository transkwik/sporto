import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import 'vb_overview_common.dart';

/// Volleyball player profile screen with Overview, Matches, and Player Info tabs.
class VolleyballPlayerProfileScreen extends StatefulWidget {
  const VolleyballPlayerProfileScreen({
    super.key,
    required this.playerName,
    required this.teamName,
    required this.positionLabel,
    this.age = 26,
  });

  final String playerName;
  final String teamName;
  final String positionLabel;
  final int age;

  @override
  State<VolleyballPlayerProfileScreen> createState() =>
      _VolleyballPlayerProfileScreenState();
}

class _VolleyballPlayerProfileScreenState
    extends State<VolleyballPlayerProfileScreen> {
  static const List<String> _tabs = ['Overview', 'Matches', 'Player Info'];

  int _selectedTab = 0;
  String _courtFilter = 'All Courts';
  bool _searchOpen = false;
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _expandedTournaments = {0};

  static const List<Map<String, String>> _recentForm = [
    {'pts': '23', 'sets': '(3s)', 'vs': 'vs Warangal W'},
    {'pts': '18', 'sets': '(3s)', 'vs': 'vs Ace Spikers'},
    {'pts': '26', 'sets': '(4s)', 'vs': 'vs Net Warriors'},
    {'pts': '15', 'sets': '(2s)', 'vs': 'vs Sunrise VC'},
  ];

  static const List<Map<String, dynamic>> _tournamentHistory = [
    {
      'title': 'Beachside Volleyball Rally',
      'initials': 'BV',
      'subtitle': '15 Dec - 20 Dec 2026 · Hyderabad Hawks',
      'pts': '144',
      'sets': '18',
      'aces': '16',
      'avg': '8.00',
      'rows': [
        {'score': '23', 'sets': '(3s)', 'date': '19 Dec', 'match': 'Final vs Warangal W'},
        {'score': '18', 'sets': '(3s)', 'date': '18 Dec', 'match': 'SF vs Ace Spikers'},
        {'score': '26', 'sets': '(4s)', 'date': '17 Dec', 'match': 'QF vs Net Warriors'},
        {'score': '15', 'sets': '(2s)', 'date': '16 Dec', 'match': 'Group A vs Sunrise VC'},
      ],
    },
    {
      'title': 'Hyderabad Smash Cup',
      'initials': 'HS',
      'subtitle': '06 Jul - 12 Jul 2026 · Hyderabad Hawks',
      'pts': '118',
      'sets': '15',
      'aces': '12',
      'avg': '7.86',
      'rows': [
        {'score': '21', 'sets': '(3s)', 'date': '11 Jul', 'match': 'Final vs Orange Block'},
        {'score': '17', 'sets': '(3s)', 'date': '09 Jul', 'match': 'SF vs Metro Six'},
      ],
    },
    {
      'title': 'Deccan Spike League',
      'initials': 'DS',
      'subtitle': '20 Jul - 30 Jul 2026 · Hyderabad Hawks',
      'pts': '96',
      'sets': '12',
      'aces': '9',
      'avg': '8.00',
      'rows': [
        {'score': '19', 'sets': '(3s)', 'date': '28 Jul', 'match': 'Group B vs Nizam K'},
      ],
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                          widget.playerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(20, weight: FontWeight.w800),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${widget.teamName}  ·  ${widget.age} yrs',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(
                            13,
                            color: Colors.white54,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  VbLogoBox(
                    initials: vbInitials(widget.playerName, fallback: 'PL'),
                    size: 56,
                    radius: 14,
                  ),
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

  Widget _buildOverviewTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: vbCardDecoration(radius: 14, color: const Color(0xFF11151E)),
          child: Row(
            children: [
              const Icon(
                Icons.sports_volleyball_rounded,
                color: Colors.white70,
                size: 16,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.positionLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: vbText(13.5, color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Text('Recent Form', style: vbText(14.5, color: Colors.white70)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '(Last played on 19 Dec)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: vbText(11.5, color: Colors.white38, weight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => _selectedTab = 1),
              child: Text('See More', style: vbText(12.5, color: VbColors.blue)),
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
                width: 96,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: vbCardDecoration(radius: 14, color: VbColors.cardAlt),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${f['pts']} ',
                            style: vbText(15, color: VbColors.blue, weight: FontWeight.w800),
                          ),
                          TextSpan(
                            text: f['sets'],
                            style: vbText(12, color: Colors.white54, weight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      f['vs']!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: vbText(11, color: Colors.white54, weight: FontWeight.w500),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => showVbOptionSheet(
            context: context,
            title: 'Filter by Court',
            options: const ['All Courts', 'Indoor Court', 'Beach Court'],
            selected: _courtFilter,
            onSelected: (v) => setState(() => _courtFilter = v),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: vbCardDecoration(radius: 14, color: VbColors.cardAlt),
            child: Row(
              children: [
                Text('Filter by Court', style: vbText(13.5, color: Colors.white70)),
                const Spacer(),
                VbPickerLink(
                  label: _courtFilter,
                  onTap: () => showVbOptionSheet(
                    context: context,
                    title: 'Filter by Court',
                    options: const ['All Courts', 'Indoor Court', 'Beach Court'],
                    selected: _courtFilter,
                    onSelected: (v) => setState(() => _courtFilter = v),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        _sectionSubHeader('Attacking Career', '(Right Handed Spiker)'),
        const SizedBox(height: 10),
        const VbStatGridCard(
          rows: [
            [
              VbStatCell('6', 'Matches'),
              VbStatCell('18', 'Sets'),
              VbStatCell('144', 'Points'),
              VbStatCell('26', 'Best Match', color: AppColors.amberAccent),
            ],
          ],
        ),
        const SizedBox(height: 10),
        const VbStatGridCard(
          rows: [
            [
              VbStatCell('98', 'Spikes'),
              VbStatCell('16', 'Aces'),
              VbStatCell('48.5%', 'Attack %', color: VbColors.green),
              VbStatCell('8.00', 'Avg / Set'),
            ],
            [
              VbStatCell('24', 'Service Pts', color: VbColors.magenta),
              VbStatCell('120', 'Rally Pts', color: VbColors.magenta),
              VbStatCell('9', 'Errors'),
              VbStatCell('#1', 'Rank', color: AppColors.amberAccent),
            ],
          ],
        ),
        const SizedBox(height: 20),
        _sectionSubHeader('Blocking & Defense', '(Net & Backcourt)'),
        const SizedBox(height: 10),
        const VbStatGridCard(
          rows: [
            [
              VbStatCell('28', 'Blocks'),
              VbStatCell('64', 'Digs', color: VbColors.red),
              VbStatCell('6 Blk', 'Best Match', color: VbColors.green),
            ],
          ],
        ),
        const SizedBox(height: 10),
        VbStatGridCard(
          rows: const [
            [
              VbStatCell('1.55', 'Blk / Set'),
              VbStatCell('76.4%', 'Reception %', color: VbColors.green),
              VbStatCell('3.55', 'Digs / Set'),
              VbStatCell('#2', 'Rank', color: AppColors.amberAccent),
            ],
            [
              VbStatCell('12', 'Solo Blk'),
              VbStatCell('16', 'Asst Blk'),
              VbStatCell('41', 'Saves'),
              VbStatCell('82', 'Serves', color: VbColors.blue),
            ],
          ],
          footer: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: vbText(12.5, color: Colors.white54, weight: FontWeight.w500),
                children: const [
                  TextSpan(text: 'Sets Won / Lost  '),
                  TextSpan(
                    text: '14/4',
                    style: TextStyle(
                      color: VbColors.magenta,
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
            Text('About Player', style: vbText(14.5, color: Colors.white70)),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _selectedTab = 2),
              child: Text('Player Info', style: vbText(12.5, color: VbColors.blue)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _aboutCard(),
      ],
    );
  }

  Widget _sectionSubHeader(String title, String sub) {
    return Row(
      children: [
        Text(title, style: vbText(14.5, color: Colors.white70)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: vbText(11.5, color: Colors.white38, weight: FontWeight.w500),
          ),
        ),
      ],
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
            Text('All Matches', style: vbText(15, color: Colors.white70)),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _searchOpen = !_searchOpen),
              child: const Icon(Icons.search_rounded, color: Colors.white70, size: 20),
            ),
          ],
        ),
        if (_searchOpen) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: vbText(13.5),
            decoration: InputDecoration(
              hintText: 'Search volleyball tournament...',
              hintStyle: vbText(13.5, color: Colors.white38, weight: FontWeight.w500),
              filled: true,
              fillColor: const Color(0xFF141822),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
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
      decoration: vbCardDecoration(radius: 18),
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
                  VbLogoBox(initials: t['initials'] as String, size: 44, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t['title'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(14.5, color: VbColors.blue, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          t['subtitle'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(11.5, color: Colors.white38, weight: FontWeight.w500),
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
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                children: [
                  VbStatGridCard(
                    rows: [
                      [
                        VbStatCell(t['pts'] as String, 'Points'),
                        VbStatCell(t['sets'] as String, 'Sets'),
                        VbStatCell(t['aces'] as String, 'Aces'),
                        VbStatCell(t['avg'] as String, 'Avg / Set'),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text('Points', style: vbText(11.5, color: Colors.white38, weight: FontWeight.w500)),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text('Date', textAlign: TextAlign.center, style: vbText(11.5, color: Colors.white38, weight: FontWeight.w500)),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text('Match', textAlign: TextAlign.right, style: vbText(11.5, color: Colors.white38, weight: FontWeight.w500)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (int r = 0; r < rows.length; r++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${rows[r]['score']} ',
                                    style: vbText(12.5, weight: FontWeight.w700),
                                  ),
                                  TextSpan(
                                    text: rows[r]['sets'],
                                    style: vbText(11.5, color: Colors.white38, weight: FontWeight.w500),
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
                              style: vbText(12, color: Colors.white54, weight: FontWeight.w500),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Text(
                              rows[r]['match']!,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: vbText(12, color: Colors.white70),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (r != rows.length - 1)
                      Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlayerInfoTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Text('In Match', style: vbText(14.5, color: Colors.white70)),
        const SizedBox(height: 10),
        VbKeyValueCard(
          rows: [
            VbKeyValueRow(label: 'Position', value: widget.positionLabel),
            const VbKeyValueRow(label: 'Spike Hand', value: 'Right Handed'),
            const VbKeyValueRow(label: 'Jump Reach', value: '315 cm'),
          ],
        ),
        const SizedBox(height: 20),
        Text('About Player', style: vbText(14.5, color: Colors.white70)),
        const SizedBox(height: 10),
        _aboutCard(),
      ],
    );
  }

  Widget _aboutCard() {
    return VbKeyValueCard(
      rows: [
        VbKeyValueRow(label: 'Name', value: widget.playerName),
        const VbKeyValueRow(label: 'Birth', value: '14 Mar 2000'),
        const VbKeyValueRow(label: 'Height', value: '188 cm'),
        const VbKeyValueRow(label: 'Nationality', value: 'India'),
      ],
    );
  }
}
