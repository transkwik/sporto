import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import 'vb_overview_common.dart';
import 'volleyball_player_profile_screen.dart';

/// Full volleyball tournament stats leaderboard screen opened from "All Stats ->"
/// or any stat card in [VolleyballStatsTab].
/// Segments: Attack (5 sub-tabs), Defense (4 sub-tabs), Overall (MVP).
class VolleyballAllStatsScreen extends StatefulWidget {
  const VolleyballAllStatsScreen({
    super.key,
    required this.tournamentName,
    this.durationLabel = '15 Dec - 20 Dec 2026',
    this.initialSegment = 0,
    this.initialSubTab = 0,
  });

  final String tournamentName;
  final String durationLabel;

  /// 0 = Attack, 1 = Defense, 2 = Overall
  final int initialSegment;
  final int initialSubTab;

  @override
  State<VolleyballAllStatsScreen> createState() =>
      _VolleyballAllStatsScreenState();
}

class _VolleyballAllStatsScreenState extends State<VolleyballAllStatsScreen> {
  static const List<String> _segments = ['Attack', 'Defense', 'Overall'];

  static const List<String> _attackTabs = [
    'Most Points',
    'Most Aces',
    'Most Spikes',
    'Best Match',
    'Best Attack %',
  ];

  static const List<String> _defenseTabs = [
    'Most Blocks',
    'Most Digs',
    'Best Reception %',
    'Most Saves',
  ];

  late int _segment;
  late int _subTab;
  String _selectedTeam = 'All Teams';
  bool _showAllRows = false;

  @override
  void initState() {
    super.initState();
    _segment = widget.initialSegment.clamp(0, 2);
    _subTab = widget.initialSubTab;
  }

  List<String> get _currentSubTabs {
    if (_segment == 0) return _attackTabs;
    if (_segment == 1) return _defenseTabs;
    return const [];
  }

  _VbStatCategory get _category {
    if (_segment == 0) {
      switch (_subTab.clamp(0, _attackTabs.length - 1)) {
        case 0:
          return const _VbStatCategory(
            title: 'Most Points',
            entries: [
              _VbLeader('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyderabad Hawks', '18 sets · 8.0 avg', '144'),
              _VbLeader('NR', 'N Rao', 'Nikhil Rao', 'Warangal Wolves', '18 sets · 6.7 avg', '121'),
              _VbLeader('KR', 'K Reddy', 'Karthik Reddy', 'Hyderabad Hawks', '16 sets · 6.5 avg', '104'),
              _VbLeader('AR', 'A Reddy', 'Arjun Reddy', 'Warangal Wolves', '16 sets · 5.8 avg', '93'),
              _VbLeader('VR', 'V Reddy', 'Venkat Reddy', 'Ace Spikers', '15 sets · 5.4 avg', '81'),
              _VbLeader('RR', 'R Reddy', 'Robin Reddy', 'Net Warriors', '14 sets · 5.1 avg', '72'),
            ],
          );
        case 1:
          return const _VbStatCategory(
            title: 'Most Aces',
            totalLabel: 'Total aces',
            totalValue: '90',
            entries: [
              _VbLeader('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyderabad Hawks', '18 sets · 82 serves', '16'),
              _VbLeader('NR', 'N Rao', 'Nikhil Rao', 'Warangal Wolves', '18 sets · 74 serves', '13'),
              _VbLeader('KR', 'K Reddy', 'Karthik Reddy', 'Hyderabad Hawks', '16 sets · 68 serves', '12'),
              _VbLeader('AR', 'A Reddy', 'Arjun Reddy', 'Warangal Wolves', '16 sets · 61 serves', '11'),
              _VbLeader('VR', 'V Reddy', 'Venkat Reddy', 'Ace Spikers', '15 sets · 58 serves', '10'),
              _VbLeader('RR', 'R Reddy', 'Robin Reddy', 'Net Warriors', '14 sets · 52 serves', '9'),
            ],
          );
        case 2:
          return const _VbStatCategory(
            title: 'Most Spikes',
            totalLabel: 'Total spikes',
            totalValue: '340',
            entries: [
              _VbLeader('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyderabad Hawks', '18 sets · 48.5% eff', '98'),
              _VbLeader('NR', 'N Rao', 'Nikhil Rao', 'Warangal Wolves', '18 sets · 44.2% eff', '86'),
              _VbLeader('KR', 'K Reddy', 'Karthik Reddy', 'Hyderabad Hawks', '16 sets · 42.8% eff', '79'),
              _VbLeader('AR', 'A Reddy', 'Arjun Reddy', 'Warangal Wolves', '16 sets · 40.5% eff', '68'),
              _VbLeader('VR', 'V Reddy', 'Venkat Reddy', 'Ace Spikers', '15 sets · 39.1% eff', '61'),
            ],
          );
        case 3:
          return const _VbStatCategory(
            title: 'Best Match Points',
            entries: [
              _VbLeader('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyderabad Hawks', 'vs Warangal W · 4 sets', '26'),
              _VbLeader('NR', 'N Rao', 'Nikhil Rao', 'Warangal Wolves', 'vs Ace Spikers · 4 sets', '24'),
              _VbLeader('KR', 'K Reddy', 'Karthik Reddy', 'Hyderabad Hawks', 'vs Net Warriors · 3 sets', '22'),
              _VbLeader('AR', 'A Reddy', 'Arjun Reddy', 'Warangal Wolves', 'vs Sunrise VC · 3 sets', '19'),
              _VbLeader('VR', 'V Reddy', 'Venkat Reddy', 'Ace Spikers', 'vs Orange Block · 3 sets', '18'),
            ],
          );
        default:
          return const _VbStatCategory(
            title: 'Best Attack %',
            note: 'Minimum 30 attack attempts in the tournament',
            entries: [
              _VbLeader('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyderabad Hawks', '98 kills / 202 att', '48.5%'),
              _VbLeader('NR', 'N Rao', 'Nikhil Rao', 'Warangal Wolves', '86 kills / 194 att', '44.3%'),
              _VbLeader('KR', 'K Reddy', 'Karthik Reddy', 'Hyderabad Hawks', '79 kills / 184 att', '42.9%'),
              _VbLeader('AR', 'A Reddy', 'Arjun Reddy', 'Warangal Wolves', '68 kills / 168 att', '40.5%'),
              _VbLeader('VR', 'V Reddy', 'Venkat Reddy', 'Ace Spikers', '61 kills / 156 att', '39.1%'),
            ],
          );
      }
    }

    if (_segment == 1) {
      switch (_subTab.clamp(0, _defenseTabs.length - 1)) {
        case 0:
          return const _VbStatCategory(
            title: 'Most Blocks',
            totalLabel: 'Total blocks',
            totalValue: '160',
            entries: [
              _VbLeader('KB', 'Kiran B', 'Kiran B', 'Hyderabad Hawks', '18 sets · 1.55 / set', '28'),
              _VbLeader('VT', 'Vamsi T', 'Vamsi T', 'Hyderabad Hawks', '18 sets · 1.33 / set', '24'),
              _VbLeader('VR', 'V Reddy', 'Venkat Reddy', 'Warangal Wolves', '16 sets · 1.31 / set', '21'),
              _VbLeader('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyderabad Hawks', '18 sets · 1.05 / set', '19'),
              _VbLeader('AR', 'A Reddy', 'Arjun Reddy', 'Warangal Wolves', '16 sets · 0.94 / set', '15'),
            ],
          );
        case 1:
          return const _VbStatCategory(
            title: 'Most Digs',
            entries: [
              _VbLeader('SL', 'Sandeep L', 'Sandeep L', 'Hyderabad Hawks', '18 sets · 4.11 / set', '74'),
              _VbLeader('SN', 'S Naidu', 'Srinivas Naidu', 'Warangal Wolves', '18 sets · 3.66 / set', '66'),
              _VbLeader('RS', 'Rohit S', 'Rohit S', 'Hyderabad Hawks', '18 sets · 3.11 / set', '56'),
              _VbLeader('RR', 'R Reddy', 'Robin Reddy', 'Warangal Wolves', '16 sets · 3.00 / set', '48'),
              _VbLeader('MK', 'M Kumar', 'Manoj Kumar', 'Ace Spikers', '15 sets · 2.80 / set', '42'),
            ],
          );
        case 2:
          return const _VbStatCategory(
            title: 'Best Reception %',
            note: 'Minimum 25 serve receptions in the tournament',
            entries: [
              _VbLeader('SL', 'Sandeep L', 'Sandeep L', 'Hyderabad Hawks', '62 / 78 perfect', '79.5%'),
              _VbLeader('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyderabad Hawks', '55 / 72 perfect', '76.4%'),
              _VbLeader('SN', 'S Naidu', 'Srinivas Naidu', 'Warangal Wolves', '51 / 70 perfect', '72.9%'),
              _VbLeader('NR', 'N Rao', 'Nikhil Rao', 'Warangal Wolves', '44 / 64 perfect', '68.8%'),
              _VbLeader('KR', 'K Reddy', 'Karthik Reddy', 'Hyderabad Hawks', '40 / 60 perfect', '66.7%'),
            ],
          );
        default:
          return const _VbStatCategory(
            title: 'Most Saves',
            entries: [
              _VbLeader('SL', 'Sandeep L', 'Sandeep L', 'Hyderabad Hawks', '18 sets', '46'),
              _VbLeader('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyderabad Hawks', '18 sets', '41'),
              _VbLeader('SN', 'S Naidu', 'Srinivas Naidu', 'Warangal Wolves', '18 sets', '37'),
              _VbLeader('RS', 'Rohit S', 'Rohit S', 'Hyderabad Hawks', '18 sets', '32'),
              _VbLeader('RR', 'R Reddy', 'Robin Reddy', 'Warangal Wolves', '16 sets', '29'),
            ],
          );
      }
    }

    return const _VbStatCategory(
      title: 'Most Valuable Player (pts)',
      entries: [
        _VbLeader('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyderabad Hawks', '6 matches', '322'),
        _VbLeader('NR', 'N Rao', 'Nikhil Rao', 'Warangal Wolves', '6 matches', '298'),
        _VbLeader('KR', 'K Reddy', 'Karthik Reddy', 'Hyderabad Hawks', '6 matches', '274'),
        _VbLeader('KB', 'Kiran B', 'Kiran B', 'Hyderabad Hawks', '6 matches', '248'),
        _VbLeader('SL', 'Sandeep L', 'Sandeep L', 'Hyderabad Hawks', '6 matches', '236'),
        _VbLeader('AR', 'A Reddy', 'Arjun Reddy', 'Warangal Wolves', '5 matches', '221'),
      ],
    );
  }

  List<String> _teamsFor(_VbStatCategory cat) {
    final set = <String>{'All Teams'};
    for (final e in cat.entries) {
      set.add(e.team);
    }
    return set.toList();
  }

  void _openPlayer(_VbLeader row) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballPlayerProfileScreen(
          playerName: row.fullName,
          teamName: row.team,
          positionLabel: _segment == 1 ? 'Middle Blocker' : 'Outside Hitter',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = _category;
    final subTabs = _currentSubTabs;
    final filtered = category.entries.where((e) {
      return _selectedTeam == 'All Teams' || e.team == _selectedTeam;
    }).toList();
    final visible = _showAllRows ? filtered : filtered.take(6).toList();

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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.tournamentName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(18, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.durationLabel,
                          style: vbText(
                            12,
                            color: Colors.white54,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Attack / Defense / Overall segmented switch
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF11161F),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(_segments.length, (i) {
                  final selected = _segment == i;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _segment = i;
                        _subTab = 0;
                        _showAllRows = false;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF3FD16F)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _segments[i],
                        style: vbText(
                          13,
                          color: selected ? Colors.black : Colors.white70,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            if (subTabs.isNotEmpty) ...[
              const SizedBox(height: 14),
              VbDotTabs(
                tabs: subTabs,
                selected: _subTab.clamp(0, subTabs.length - 1),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                onChanged: (i) {
                  setState(() {
                    _subTab = i;
                    _showAllRows = false;
                  });
                },
              ),
            ],

            const SizedBox(height: 10),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  if (filtered.length >= 3) _buildPodium(filtered),
                  if (category.totalLabel != null &&
                      category.totalValue != null) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        decoration: vbCardDecoration(
                          radius: 14,
                          color: const Color(0xFF171825),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: vbText(13.5),
                            children: [
                              TextSpan(
                                text: '${category.totalLabel}  ',
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text: category.totalValue,
                                style: const TextStyle(
                                  color: VbColors.magenta,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                    decoration: vbCardDecoration(
                      radius: 20,
                      color: const Color(0xFF10141C),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                category.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: vbText(
                                  14.5,
                                  color: Colors.white70,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                            VbPickerLink(
                              label: _selectedTeam,
                              onTap: () => showVbOptionSheet(
                                context: context,
                                title: 'Filter by Teams',
                                options: _teamsFor(category),
                                selected: _selectedTeam,
                                onSelected: (v) =>
                                    setState(() => _selectedTeam = v),
                              ),
                            ),
                          ],
                        ),
                        if (category.note != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            category.note!,
                            style: vbText(
                              11.5,
                              color: Colors.white38,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        for (int i = 0; i < visible.length; i++) ...[
                          _buildRow(visible[i], i + 1),
                          if (i != visible.length - 1)
                            const SizedBox(height: 10),
                        ],
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _showAllRows = !_showAllRows),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            alignment: Alignment.center,
                            decoration: vbCardDecoration(
                              radius: 12,
                              color: const Color(0xFF151A25),
                            ),
                            child: Text(
                              _showAllRows ? 'Show Less' : 'View All (48)  →',
                              style: vbText(
                                13,
                                color: VbColors.blue,
                                weight: FontWeight.w700,
                              ),
                            ),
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
      ),
    );
  }

  Widget _buildPodium(List<_VbLeader> entries) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF231524), Color(0xFF1A121C)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: VbColors.magenta.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: _podiumSlot(entries[1], '#2', 70, false)),
          Expanded(child: _podiumSlot(entries[0], '#1', 88, true)),
          Expanded(child: _podiumSlot(entries[2], '#3', 70, false)),
        ],
      ),
    );
  }

  Widget _podiumSlot(
    _VbLeader row,
    String rankLabel,
    double avatarSize,
    bool isFirst,
  ) {
    return GestureDetector(
      onTap: () => _openPlayer(row),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            row.shortName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: vbText(12, color: Colors.white54),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              row.value,
              style: vbText(
                isFirst ? 21 : 17,
                color: isFirst ? Colors.white : Colors.white70,
                weight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(height: isFirst ? 10 : 12),
          Container(
            width: avatarSize,
            height: avatarSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isFirst
                    ? [const Color(0xFF3A3122), const Color(0xFF261E16)]
                    : [const Color(0xFF282634), const Color(0xFF1C1A24)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isFirst
                    ? AppColors.amberAccent.withValues(alpha: 0.45)
                    : Colors.white.withValues(alpha: 0.12),
              ),
            ),
            child: Text(
              row.initials,
              style: vbText(
                isFirst ? 24 : 18,
                color: isFirst ? AppColors.amberAccent : Colors.white70,
                weight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            rankLabel,
            style: vbText(
              isFirst ? 15 : 13,
              color: isFirst ? Colors.white70 : Colors.white38,
              weight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(_VbLeader row, int rank) {
    return GestureDetector(
      onTap: () => _openPlayer(row),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: vbCardDecoration(radius: 14, color: const Color(0xFF151923)),
        child: Row(
          children: [
            VbRankBadge(rank: rank),
            const SizedBox(width: 10),
            VbLogoBox(initials: row.initials, size: 36, radius: 10),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(14, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${row.team}  ·  ${row.meta}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(
                      11.5,
                      color: Colors.white38,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(row.value, style: vbText(14.5, weight: FontWeight.w800)),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: VbColors.blue, size: 18),
          ],
        ),
      ),
    );
  }
}

class _VbStatCategory {
  const _VbStatCategory({
    required this.title,
    required this.entries,
    this.note,
    this.totalLabel,
    this.totalValue,
  });

  final String title;
  final List<_VbLeader> entries;
  final String? note;
  final String? totalLabel;
  final String? totalValue;
}

class _VbLeader {
  const _VbLeader(
    this.initials,
    this.shortName,
    this.fullName,
    this.team,
    this.meta,
    this.value,
  );

  final String initials;
  final String shortName;
  final String fullName;
  final String team;
  final String meta;
  final String value;
}
