import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import 'tournament_cricket_player_profile_screen.dart';

/// Full tournament stats leaderboard screen opened from "All Stats ->" (or any
/// stat category card) in [TournamentCricketStatsTab].
/// Supports Batting (5 sub-tabs), Bowling (4 sub-tabs), and Overall (MVP),
/// with Top-3 podium, optional total badge, team filter, and player profiles.
class TournamentCricketAllStatsScreen extends StatefulWidget {
  const TournamentCricketAllStatsScreen({
    super.key,
    required this.tournamentName,
    this.durationLabel = '15 Dec - 20 Dec 2026',
    this.initialSegment = 0,
    this.initialSubTab = 0,
  });

  final String tournamentName;
  final String durationLabel;

  /// 0 = Batting, 1 = Bowling, 2 = Overall
  final int initialSegment;
  final int initialSubTab;

  @override
  State<TournamentCricketAllStatsScreen> createState() =>
      _TournamentCricketAllStatsScreenState();
}

class _TournamentCricketAllStatsScreenState
    extends State<TournamentCricketAllStatsScreen> {
  static const List<String> _segments = ['Batting', 'Bowling', 'Overall'];

  static const List<String> _battingTabs = [
    'Most Runs',
    'Most Sixes',
    'Most Fours',
    'Highest Score',
    'Best Strike Rate',
  ];

  static const List<String> _bowlingTabs = [
    'Most Wickets',
    'Best Economy Rate',
    'Best Bowling Figures',
    'Most Dot Balls',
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
    if (_segment == 0) return _battingTabs;
    if (_segment == 1) return _bowlingTabs;
    return const [];
  }

  _StatCategoryData get _currentCategory {
    if (_segment == 0) {
      switch (_subTab.clamp(0, _battingTabs.length - 1)) {
        case 0:
          return const _StatCategoryData(
            title: 'Most Runs',
            entries: [
              _LeaderRow('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyd Highlanders', '6 inns · 132.76 sr', '144'),
              _LeaderRow('HH', 'K Kumar', 'Kunal Kumar', 'Hyd Highlanders', '6 inns · 132.76 sr', '94'),
              _LeaderRow('HH', 'A Sen', 'Amit Sen', 'Hyd Highlanders', '6 inns · 132.76 sr', '88'),
              _LeaderRow('HH', 'Ritik P', 'Ritik P', 'Hyd Highlanders', '6 inns · 132.76 sr', '34'),
              _LeaderRow('HH', 'Pavan K', 'Pavan K', 'Hyd Highlanders', '6 inns · 132.76 sr', '30'),
              _LeaderRow('HH', 'Mayur S', 'Mayur Sinha', 'Delhi Warrior', '6 inns · 121.40 sr', '25'),
              _LeaderRow('HH', 'Rahul D', 'Rahul Dev', 'Delhi Warrior', '5 inns · 118.20 sr', '20'),
            ],
          );
        case 1:
          return const _StatCategoryData(
            title: 'Most Sixes',
            totalBadgeLabel: 'Total sixes',
            totalBadgeValue: '90',
            entries: [
              _LeaderRow('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyd Highlanders', '6 inns · 200 runs', '16'),
              _LeaderRow('HH', 'K Kumar', 'Kunal Kumar', 'Hyd Highlanders', '6 inns · 199 runs', '12'),
              _LeaderRow('HH', 'A Sen', 'Amit Sen', 'Hyd Highlanders', '6 inns · 180 runs', '12'),
              _LeaderRow('HH', 'Ritik P', 'Ritik P', 'Hyd Highlanders', '6 inns · 174 runs', '11'),
              _LeaderRow('HH', 'Pavan K', 'Pavan K', 'Delhi Warrior', '6 inns · 171 runs', '11'),
              _LeaderRow('HH', 'Mayur S', 'Mayur Sinha', 'Delhi Warrior', '6 inns · 160 runs', '11'),
            ],
          );
        case 2:
          return const _StatCategoryData(
            title: 'Most Fours',
            totalBadgeLabel: 'Total fours',
            totalBadgeValue: '160',
            entries: [
              _LeaderRow('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyd Highlanders', '6 inns · 200 runs', '30'),
              _LeaderRow('HH', 'K Kumar', 'Kunal Kumar', 'Hyd Highlanders', '6 inns · 199 runs', '26'),
              _LeaderRow('HH', 'A Sen', 'Amit Sen', 'Hyd Highlanders', '6 inns · 180 runs', '25'),
              _LeaderRow('HH', 'Ritik P', 'Ritik P', 'Hyd Highlanders', '6 inns · 174 runs', '24'),
              _LeaderRow('HH', 'Pavan K', 'Pavan K', 'Delhi Warrior', '6 inns · 171 runs', '23'),
              _LeaderRow('HH', 'Mayur S', 'Mayur Sinha', 'Delhi Warrior', '6 inns · 160 runs', '21'),
            ],
          );
        case 3:
          return const _StatCategoryData(
            title: 'Highest Score',
            entries: [
              _LeaderRow('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyd Highlanders', '80 balls', '144*'),
              _LeaderRow('HH', 'K Kumar', 'Kunal Kumar', 'Hyd Highlanders', '90 balls', '109'),
              _LeaderRow('HH', 'A Sen', 'Amit Sen', 'Hyd Highlanders', '100 balls', '102*'),
              _LeaderRow('HH', 'Ritik P', 'Ritik P', 'Hyd Highlanders', '80 balls', '82'),
              _LeaderRow('HH', 'Pavan K', 'Pavan K', 'Delhi Warrior', '70 balls', '74'),
              _LeaderRow('HH', 'Mayur S', 'Mayur Sinha', 'Delhi Warrior', '30 balls', '50'),
              _LeaderRow('HH', 'Rahul D', 'Rahul Dev', 'Delhi Warrior', '32 balls', '48'),
            ],
          );
        default:
          return const _StatCategoryData(
            title: 'Best Strike Rate',
            entries: [
              _LeaderRow('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyd Highlanders', '99 off 31 balls', '145.16'),
              _LeaderRow('HH', 'K Kumar', 'Kunal Kumar', 'Hyd Highlanders', '74 off 52 balls', '142.30'),
              _LeaderRow('HH', 'A Sen', 'Amit Sen', 'Hyd Highlanders', '68 off 49 balls', '138.77'),
              _LeaderRow('HH', 'Ritik P', 'Ritik P', 'Hyd Highlanders', '54 off 41 balls', '131.70'),
              _LeaderRow('HH', 'Pavan K', 'Pavan K', 'Delhi Warrior', '48 off 38 balls', '126.31'),
              _LeaderRow('HH', 'Mayur S', 'Mayur Sinha', 'Delhi Warrior', '42 off 35 balls', '120.00'),
              _LeaderRow('HH', 'Rahul D', 'Rahul Dev', 'Delhi Warrior', '36 off 31 balls', '116.12'),
            ],
          );
      }
    }

    if (_segment == 1) {
      switch (_subTab.clamp(0, _bowlingTabs.length - 1)) {
        case 0:
          return const _StatCategoryData(
            title: 'Most Wickets',
            entries: [
              _LeaderRow('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyd Highlanders', '45 runs · 8.4 ovr', '14'),
              _LeaderRow('HH', 'K Kumar', 'Kunal Kumar', 'Hyd Highlanders', '45 runs · 8.4 ovr', '10'),
              _LeaderRow('HH', 'A Sen', 'Amit Sen', 'Hyd Highlanders', '45 runs · 8.4 ovr', '9'),
              _LeaderRow('HH', 'Ritik P', 'Ritik P', 'Hyd Highlanders', '45 runs · 8.4 ovr', '8'),
              _LeaderRow('HH', 'Pavan K', 'Pavan K', 'Delhi Warrior', '45 runs · 8.4 ovr', '7'),
              _LeaderRow('HH', 'Mayur S', 'Mayur Sinha', 'Delhi Warrior', '45 runs · 8.4 ovr', '6'),
            ],
          );
        case 1:
          return const _StatCategoryData(
            title: 'Best Economy Rate',
            note: 'Minimum 12 balls (2 overs) bowled in the tournament',
            entries: [
              _LeaderRow('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyd Highlanders', '4 runs · 2 ovr', '2.00'),
              _LeaderRow('HH', 'K Kumar', 'Kunal Kumar', 'Hyd Highlanders', '7 runs · 2 ovr', '2.33'),
              _LeaderRow('HH', 'A Sen', 'Amit Sen', 'Hyd Highlanders', '5 runs · 2 ovr', '2.50'),
              _LeaderRow('HH', 'Ritik P', 'Ritik P', 'Hyd Highlanders', '16 runs · 2 ovr', '2.82'),
              _LeaderRow('HH', 'Pavan K', 'Pavan K', 'Delhi Warrior', '18 runs · 2 ovr', '3.00'),
            ],
          );
        case 2:
          return const _StatCategoryData(
            title: 'Best Bowling Figures',
            entries: [
              _LeaderRow('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyd Highlanders', '2 ovr', '4/7'),
              _LeaderRow('HH', 'K Kumar', 'Kunal Kumar', 'Hyd Highlanders', '1.5 ovr', '3/7'),
              _LeaderRow('HH', 'A Sen', 'Amit Sen', 'Hyd Highlanders', '2 ovr', '3/8'),
              _LeaderRow('HH', 'Ritik P', 'Ritik P', 'Hyd Highlanders', '2 ovr', '3/10'),
              _LeaderRow('HH', 'Pavan K', 'Pavan K', 'Delhi Warrior', '2 ovr', '3/14'),
            ],
          );
        default:
          return const _StatCategoryData(
            title: 'Most Dot Balls',
            entries: [
              _LeaderRow('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyd Highlanders', '21 ovr', '32'),
              _LeaderRow('HH', 'K Kumar', 'Kunal Kumar', 'Hyd Highlanders', '14 ovr', '29'),
              _LeaderRow('HH', 'A Sen', 'Amit Sen', 'Hyd Highlanders', '14 ovr', '26'),
              _LeaderRow('HH', 'Ritik P', 'Ritik P', 'Hyd Highlanders', '12 ovr', '25'),
              _LeaderRow('HH', 'Pavan K', 'Pavan K', 'Delhi Warrior', '10 ovr', '24'),
            ],
          );
      }
    }

    return const _StatCategoryData(
      title: 'Most Valuable Player (pts)',
      entries: [
        _LeaderRow('SP', 'S Prajapati', 'Shravan Prajapati', 'Hyd Highlanders', '6 matches', '322'),
        _LeaderRow('HH', 'K Kumar', 'Kunal Kumar', 'Hyd Highlanders', '5 matches', '307'),
        _LeaderRow('HH', 'A Sen', 'Amit Sen', 'Hyd Highlanders', '6 matches', '276'),
        _LeaderRow('HH', 'Ritik P', 'Ritik P', 'Hyd Highlanders', '6 matches', '248'),
        _LeaderRow('HH', 'Pavan K', 'Pavan K', 'Delhi Warrior', '6 matches', '245'),
        _LeaderRow('HH', 'Mayur S', 'Mayur Sinha', 'Delhi Warrior', '4 matches', '240'),
      ],
    );
  }

  List<String> _teamsFor(_StatCategoryData cat) {
    final set = <String>{'All Teams'};
    for (final e in cat.entries) {
      set.add(e.team);
    }
    return set.toList();
  }

  void _openTeamFilter(_StatCategoryData cat) {
    final teams = _teamsFor(cat);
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
                'Filter by Teams',
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (final team in teams)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  title: Text(
                    team,
                    style: GoogleFonts.quicksand(
                      color: team == _selectedTeam
                          ? const Color(0xFF59B7FF)
                          : Colors.white70,
                      fontSize: 14,
                      fontWeight: team == _selectedTeam
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: team == _selectedTeam
                      ? const Icon(
                          Icons.check_rounded,
                          color: Color(0xFF59B7FF),
                          size: 18,
                        )
                      : null,
                  onTap: () {
                    setState(() => _selectedTeam = team);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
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
    final category = _currentCategory;
    final subTabs = _currentSubTabs;
    final filtered = category.entries.where((e) {
      return _selectedTeam == 'All Teams' || e.team == _selectedTeam;
    }).toList();
    final visible = _showAllRows ? filtered : filtered.take(6).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF090D12),
      body: SafeArea(
        child: Column(
          children: [
            // Header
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
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.durationLabel,
                          style: GoogleFonts.quicksand(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Batting / Bowling / Overall segmented pill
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
                        style: GoogleFonts.quicksand(
                          color: selected ? Colors.black : Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            if (subTabs.isNotEmpty) ...[
              const SizedBox(height: 14),
              SizedBox(
                height: 30,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: subTabs.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 20),
                  itemBuilder: (_, index) {
                    final selected = _subTab == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _subTab = index;
                          _showAllRows = false;
                        });
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            subTabs[index],
                            style: GoogleFonts.quicksand(
                              color: selected
                                  ? const Color(0xFFD964E8)
                                  : Colors.white54,
                              fontSize: 13.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 5),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: selected ? 5 : 0,
                            height: selected ? 5 : 0,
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
              ),
            ],

            const SizedBox(height: 12),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  if (filtered.length >= 3) _buildPodiumCard(filtered),
                  if (category.totalBadgeLabel != null &&
                      category.totalBadgeValue != null) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF171825),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.quicksand(fontSize: 13.5),
                            children: [
                              TextSpan(
                                text: '${category.totalBadgeLabel}  ',
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text: category.totalBadgeValue,
                                style: const TextStyle(
                                  color: Color(0xFFD964E8),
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

                  // Leaderboard sheet
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10141C),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                category.title,
                                style: GoogleFonts.quicksand(
                                  color: Colors.white70,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _openTeamFilter(category),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _selectedTeam,
                                    style: GoogleFonts.quicksand(
                                      color: const Color(0xFF59B7FF),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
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
                        if (category.note != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            category.note!,
                            style: GoogleFonts.quicksand(
                              color: Colors.white38,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        for (int i = 0; i < visible.length; i++) ...[
                          _buildLeaderRow(visible[i], i + 1),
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
                            decoration: BoxDecoration(
                              color: const Color(0xFF151A25),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.06),
                              ),
                            ),
                            child: Text(
                              _showAllRows
                                  ? 'Show Less'
                                  : 'View All (64)  →',
                              style: GoogleFonts.quicksand(
                                color: const Color(0xFF59B7FF),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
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

  Widget _buildPodiumCard(List<_LeaderRow> entries) {
    final first = entries[0];
    final second = entries[1];
    final third = entries[2];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF231524),
            Color(0xFF1A121C),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFD964E8).withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _podiumSlot(
              row: second,
              rankLabel: '#2',
              avatarSize: 70,
              isFirst: false,
            ),
          ),
          Expanded(
            child: _podiumSlot(
              row: first,
              rankLabel: '#1',
              avatarSize: 88,
              isFirst: true,
            ),
          ),
          Expanded(
            child: _podiumSlot(
              row: third,
              rankLabel: '#3',
              avatarSize: 70,
              isFirst: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _podiumSlot({
    required _LeaderRow row,
    required String rankLabel,
    required double avatarSize,
    required bool isFirst,
  }) {
    return GestureDetector(
      onTap: () => _openPlayer(row),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            row.shortName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.quicksand(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            row.value,
            style: GoogleFonts.quicksand(
              color: isFirst ? Colors.white : Colors.white70,
              fontSize: isFirst ? 21 : 17,
              fontWeight: FontWeight.w800,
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
              style: GoogleFonts.quicksand(
                color: isFirst ? AppColors.amberAccent : Colors.white70,
                fontSize: isFirst ? 24 : 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            rankLabel,
            style: GoogleFonts.quicksand(
              color: isFirst ? Colors.white70 : Colors.white38,
              fontSize: isFirst ? 15 : 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderRow(_LeaderRow row, int rank) {
    final rankColor = _rankColor(rank);

    return GestureDetector(
      onTap: () => _openPlayer(row),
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
                row.initials,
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
                    row.fullName,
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
                    '${row.team}  ·  ${row.meta}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white38,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              row.value,
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontSize: 14.5,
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

  void _openPlayer(_LeaderRow row) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TournamentCricketPlayerProfileScreen(
          playerName: row.fullName,
          teamName: row.team,
          roleLabel: _segment == 1 ? 'Bowler' : 'Right Handed Batter',
        ),
      ),
    );
  }
}

class _StatCategoryData {
  const _StatCategoryData({
    required this.title,
    required this.entries,
    this.note,
    this.totalBadgeLabel,
    this.totalBadgeValue,
  });

  final String title;
  final List<_LeaderRow> entries;
  final String? note;
  final String? totalBadgeLabel;
  final String? totalBadgeValue;
}

class _LeaderRow {
  const _LeaderRow(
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
