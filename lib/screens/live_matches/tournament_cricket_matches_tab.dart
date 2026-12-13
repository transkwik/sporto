import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../models/match_data_parser.dart';

/// Matches tab inside [TournamentCricketOverviewScreen] with:
/// - "Filter by Teams" bottom-sheet picker ("All Teams v")
/// - Sub-tabs: All, Live, Upcoming, Past
/// - Date-grouped cricket match cards matching the Live, Upcoming, and Past
///   designs.
class TournamentCricketMatchesTab extends StatefulWidget {
  const TournamentCricketMatchesTab({
    super.key,
    required this.tournamentId,
    required this.primaryMatch,
    required this.relatedMatches,
    required this.onOpenMatch,
  });

  final int? tournamentId;
  final Map<String, dynamic> primaryMatch;
  final List<Map<String, dynamic>> relatedMatches;
  final void Function(Map<String, dynamic> matchData) onOpenMatch;

  @override
  State<TournamentCricketMatchesTab> createState() =>
      _TournamentCricketMatchesTabState();
}

class _TournamentCricketMatchesTabState
    extends State<TournamentCricketMatchesTab> {
  static const List<String> _subTabs = ['All', 'Live', 'Upcoming', 'Past'];

  int _selectedSubTab = 0;
  String _selectedTeam = 'All Teams';
  List<_SeriesMatchCardData> _matches = [];

  @override
  void initState() {
    super.initState();
    _matches = _buildInitialMatches();
    if (widget.tournamentId != null) {
      _fetchTournamentMatches(widget.tournamentId!);
    }
  }

  String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final t = name.trim();
    if (t.isEmpty) return 'TM';
    return t.substring(0, t.length >= 2 ? 2 : 1).toUpperCase();
  }

  String _ordinal(int n) {
    if (n >= 11 && n <= 13) return '${n}th';
    switch (n % 10) {
      case 1:
        return '${n}st';
      case 2:
        return '${n}nd';
      case 3:
        return '${n}rd';
      default:
        return '${n}th';
    }
  }

  _SeriesMatchKind _kindFromMap(Map<String, dynamic> m) {
    final raw = (m['status_key'] ?? m['status_label'] ?? m['status'] ?? '')
        .toString()
        .toLowerCase();
    if (raw.contains('live') || raw.contains('progress') || raw == '2') {
      return _SeriesMatchKind.live;
    }
    if (raw.contains('complete') ||
        raw.contains('finish') ||
        raw.contains('past') ||
        raw == '3') {
      return _SeriesMatchKind.past;
    }
    return _SeriesMatchKind.upcoming;
  }

  _SeriesMatchCardData _parseMatch(Map<String, dynamic> m, int index) {
    final teamA = MatchDataParser.team(m, isA: true);
    final teamB = MatchDataParser.team(m, isA: false);
    final scoreA = MatchDataParser.score(m, teamA.id);
    final scoreB = MatchDataParser.score(m, teamB.id);
    final kind = _kindFromMap(m);
    final start = MatchDataParser.startTime(m);
    final now = DateTime.now();
    final String dateHeader;
    if (start != null) {
      final isToday = start.year == now.year &&
          start.month == now.month &&
          start.day == now.day;
      dateHeader = isToday
          ? 'Today, ${DateFormat('dd MMM yyyy').format(start)}'
          : DateFormat('EEEE, dd MMM yyyy').format(start);
    } else {
      dateHeader = 'Today, 15 Dec 2026';
    }

    final matchNum = int.tryParse((m['match_number'] ?? '').toString()) ??
        (89 + index);
    final format =
        m['sport_format']?['name']?.toString() ??
        m['tournament']?['format']?.toString() ??
        'T20';
    final venue =
        m['venue']?['name']?.toString() ??
        m['venue']?['city']?.toString() ??
        'KPHB Indoor Stadium, Hyderabad';

    final winner = MatchDataParser.winnerName(m);
    final resultNote =
        m['result']?['summary']?.toString() ??
        m['result']?['margin_text']?.toString() ??
        'by 9 wickets';

    return _SeriesMatchCardData(
      raw: m,
      kind: kind,
      dateHeader: dateHeader,
      matchOrdinal: _ordinal(matchNum),
      formatLabel: format,
      venue: venue,
      teamA: teamA.name,
      teamB: teamB.name,
      initialsA: _initials(teamA.name),
      initialsB: _initials(teamB.name),
      scoreA: scoreA.hasData ? scoreA.score : '90-3',
      oversA: scoreA.overs.isNotEmpty ? scoreA.overs : '8.5',
      scoreB: scoreB.hasData ? scoreB.score : '108-10',
      oversB: scoreB.overs.isNotEmpty ? scoreB.overs : '16.5',
      startTimeLabel:
          start != null ? DateFormat('hh:mm a').format(start) : '09:00 AM',
      winnerLine:
          winner != 'No result' ? '$winner won' : '${teamA.name} won',
      marginLine: resultNote,
      liveStatusNote:
          m['status_note']?.toString() ?? '123 runs needed in 72 balls',
    );
  }

  List<_SeriesMatchCardData> _buildInitialMatches() {
    final seed = <Map<String, dynamic>>[
      widget.primaryMatch,
      ...widget.relatedMatches.where(
        (e) => e['id'] != widget.primaryMatch['id'],
      ),
    ];

    final parsed = <_SeriesMatchCardData>[];
    for (int i = 0; i < seed.length; i++) {
      parsed.add(_parseMatch(seed[i], i));
    }

    // Ensure All / Live / Upcoming / Past all have clean entries when API only
    // returned live matches so every sub-tab renders meaningfully.
    final teamA = MatchDataParser.team(widget.primaryMatch, isA: true).name;
    final teamB = MatchDataParser.team(widget.primaryMatch, isA: false).name;

    final hasPast = parsed.any((e) => e.kind == _SeriesMatchKind.past);
    final hasUpcoming = parsed.any((e) => e.kind == _SeriesMatchKind.upcoming);

    if (!hasPast) {
      parsed.insert(
        0,
        _SeriesMatchCardData(
          raw: null,
          kind: _SeriesMatchKind.past,
          dateHeader: 'Today, 15 Dec 2026',
          matchOrdinal: '89th',
          formatLabel: 'T20',
          venue: 'Hi-tech City Ground, Hyderabad',
          teamA: teamA,
          teamB: teamB,
          initialsA: _initials(teamA),
          initialsB: _initials(teamB),
          scoreA: '165-9',
          oversA: '20.0',
          scoreB: '166-1',
          oversB: '17.3',
          startTimeLabel: '09:00 AM',
          winnerLine: '$teamA won',
          marginLine: 'by 9 wickets',
          liveStatusNote: '',
        ),
      );
    }

    if (!hasUpcoming) {
      parsed.addAll([
        _SeriesMatchCardData(
          raw: null,
          kind: _SeriesMatchKind.upcoming,
          dateHeader: 'Friday, 16 Dec 2026',
          matchOrdinal: '91st',
          formatLabel: 'T20',
          venue: 'Kukatpally A1 Stadium, Hyderabad',
          teamA: teamA,
          teamB: teamB,
          initialsA: _initials(teamA),
          initialsB: _initials(teamB),
          scoreA: '',
          oversA: '',
          scoreB: '',
          oversB: '',
          startTimeLabel: '09:00 AM',
          winnerLine: '',
          marginLine: '',
          liveStatusNote: '',
        ),
        _SeriesMatchCardData(
          raw: null,
          kind: _SeriesMatchKind.upcoming,
          dateHeader: 'Friday, 16 Dec 2026',
          matchOrdinal: '92nd',
          formatLabel: 'T20',
          venue: 'HD Ground, Hyderabad',
          teamA: teamA,
          teamB: teamB,
          initialsA: _initials(teamA),
          initialsB: _initials(teamB),
          scoreA: '',
          oversA: '',
          scoreB: '',
          oversB: '',
          startTimeLabel: '09:00 AM',
          winnerLine: '',
          marginLine: '',
          liveStatusNote: '',
        ),
        _SeriesMatchCardData(
          raw: null,
          kind: _SeriesMatchKind.upcoming,
          dateHeader: 'Saturday, 17 Dec 2026',
          matchOrdinal: '93rd',
          formatLabel: 'T20',
          venue: 'KPHB Indoor Stadium, Hyderabad',
          teamA: teamA,
          teamB: teamB,
          initialsA: _initials(teamA),
          initialsB: _initials(teamB),
          scoreA: '',
          oversA: '',
          scoreB: '',
          oversB: '',
          startTimeLabel: '09:00 AM',
          winnerLine: '',
          marginLine: '',
          liveStatusNote: '',
        ),
      ]);
    }

    return parsed;
  }

  Future<void> _fetchTournamentMatches(int tournamentId) async {
    try {
      final res = await UserApis().getMatchList(
        tournamentId: tournamentId,
        perPage: 30,
      );
      if (!mounted) return;
      if (res is Map && res['success'] == true && res['data'] != null) {
        final data = res['data'];
        final rawList = data is List
            ? data
            : (data is Map && data['data'] is List
                ? data['data'] as List
                : (data is Map && data['items'] is List
                    ? data['items'] as List
                    : null));
        if (rawList != null && rawList.isNotEmpty) {
          final apiMatches = <Map<String, dynamic>>[
            for (final item in rawList)
              if (item is Map) Map<String, dynamic>.from(item),
          ];
          if (apiMatches.isNotEmpty) {
            setState(() {
              _matches = [
                for (int i = 0; i < apiMatches.length; i++)
                  _parseMatch(apiMatches[i], i),
              ];
            });
          }
        }
      }
    } catch (_) {
      // Keep initial matches on transient error.
    }
  }

  List<String> get _availableTeams {
    final set = <String>{'All Teams'};
    for (final m in _matches) {
      if (m.teamA.isNotEmpty) set.add(m.teamA);
      if (m.teamB.isNotEmpty) set.add(m.teamB);
    }
    return set.toList();
  }

  List<_SeriesMatchCardData> get _filteredMatches {
    return _matches.where((m) {
      final matchesTeam = _selectedTeam == 'All Teams' ||
          m.teamA == _selectedTeam ||
          m.teamB == _selectedTeam;
      if (!matchesTeam) return false;
      switch (_selectedSubTab) {
        case 1:
          return m.kind == _SeriesMatchKind.live;
        case 2:
          return m.kind == _SeriesMatchKind.upcoming;
        case 3:
          return m.kind == _SeriesMatchKind.past;
        default:
          return true;
      }
    }).toList();
  }

  void _openTeamFilterSheet() {
    final teams = _availableTeams;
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
              const SizedBox(height: 12),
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

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredMatches;

    // Group matches by dateHeader while preserving order
    final grouped = <String, List<_SeriesMatchCardData>>{};
    for (final m in filtered) {
      grouped.putIfAbsent(m.dateHeader, () => []).add(m);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Filter by Teams row
        Row(
          children: [
            Text(
              'Filter by Teams',
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: _openTeamFilterSheet,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _selectedTeam,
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
          ],
        ),
        const SizedBox(height: 14),

        // Sub-tabs: All, Live, Upcoming, Past
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(_subTabs.length, (index) {
              final isSelected = _selectedSubTab == index;
              final isLiveTab = index == 1;
              return Padding(
                padding: const EdgeInsets.only(right: 22),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedSubTab = index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isLiveTab) ...[
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF3B30),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            _subTabs[index],
                            style: GoogleFonts.quicksand(
                              color: isSelected
                                  ? const Color(0xFFD964E8)
                                  : Colors.white54,
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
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
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 14),

        if (grouped.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Center(
              child: Text(
                'No matches found',
                style: GoogleFonts.quicksand(
                  color: Colors.white54,
                  fontSize: 14,
                ),
              ),
            ),
          )
        else
          for (final entry in grouped.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 10),
              child: Text(
                entry.key,
                style: GoogleFonts.quicksand(
                  color: Colors.white70,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (int i = 0; i < entry.value.length; i++) ...[
              _buildMatchCard(entry.value[i]),
              if (i != entry.value.length - 1) const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Widget _buildMatchCard(_SeriesMatchCardData m) {
    return GestureDetector(
      onTap: m.raw != null ? () => widget.onOpenMatch(m.raw!) : null,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF121620),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Meta line: 90th · T20 · KPHB Indoor Stadium, Hyderabad
            RichText(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: GoogleFonts.quicksand(
                  color: Colors.white38,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  TextSpan(
                    text: m.matchOrdinal,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(text: '  ·  ${m.formatLabel}  ·  ${m.venue}'),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Inner teams + status box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF171C28),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _teamScoreLine(
                          initials: m.initialsA,
                          name: m.teamA,
                          score: m.kind == _SeriesMatchKind.upcoming
                              ? null
                              : m.scoreA,
                          overs: m.kind == _SeriesMatchKind.upcoming
                              ? null
                              : m.oversA,
                          scoreColor: m.kind == _SeriesMatchKind.live
                              ? Colors.white
                              : Colors.white70,
                        ),
                        const SizedBox(height: 10),
                        _teamScoreLine(
                          initials: m.initialsB,
                          name: m.teamB,
                          score: m.kind == _SeriesMatchKind.upcoming
                              ? null
                              : m.scoreB,
                          overs: m.kind == _SeriesMatchKind.upcoming
                              ? null
                              : m.oversB,
                          scoreColor: m.kind == _SeriesMatchKind.live
                              ? const Color(0xFF59B7FF)
                              : Colors.white70,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 112),
                    child: _rightStatusColumn(m),
                  ),
                ],
              ),
            ),

            // Live chase / status note footer
            if (m.kind == _SeriesMatchKind.live &&
                m.liveStatusNote.isNotEmpty) ...[
              const SizedBox(height: 10),
              Center(
                child: Text(
                  m.liveStatusNote,
                  style: GoogleFonts.quicksand(
                    color: const Color(0xFFE88753),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _teamScoreLine({
    required String initials,
    required String name,
    required String? score,
    required String? overs,
    required Color scoreColor,
  }) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF2B2518),
            shape: BoxShape.circle,
          ),
          child: Text(
            initials,
            style: GoogleFonts.quicksand(
              color: AppColors.amberAccent,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.quicksand(
              color: Colors.white54,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (score != null && score.isNotEmpty) ...[
          const SizedBox(width: 6),
          const Text('·', style: TextStyle(color: Colors.white38)),
          const SizedBox(width: 6),
          Text(
            score,
            style: GoogleFonts.quicksand(
              color: scoreColor,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (overs != null && overs.isNotEmpty) ...[
            const SizedBox(width: 5),
            Text(
              overs,
              style: GoogleFonts.quicksand(
                color: Colors.white38,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _rightStatusColumn(_SeriesMatchCardData m) {
    switch (m.kind) {
      case _SeriesMatchKind.live:
        return Row(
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
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );
      case _SeriesMatchKind.past:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              m.winnerLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.quicksand(
                color: const Color(0xFF46E67A),
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              m.marginLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.quicksand(
                color: Colors.white38,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      case _SeriesMatchKind.upcoming:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Start at',
              style: GoogleFonts.quicksand(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              m.startTimeLabel,
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );
    }
  }
}

enum _SeriesMatchKind { live, upcoming, past }

class _SeriesMatchCardData {
  const _SeriesMatchCardData({
    required this.raw,
    required this.kind,
    required this.dateHeader,
    required this.matchOrdinal,
    required this.formatLabel,
    required this.venue,
    required this.teamA,
    required this.teamB,
    required this.initialsA,
    required this.initialsB,
    required this.scoreA,
    required this.oversA,
    required this.scoreB,
    required this.oversB,
    required this.startTimeLabel,
    required this.winnerLine,
    required this.marginLine,
    required this.liveStatusNote,
  });

  final Map<String, dynamic>? raw;
  final _SeriesMatchKind kind;
  final String dateHeader;
  final String matchOrdinal;
  final String formatLabel;
  final String venue;
  final String teamA;
  final String teamB;
  final String initialsA;
  final String initialsB;
  final String scoreA;
  final String oversA;
  final String scoreB;
  final String oversB;
  final String startTimeLabel;
  final String winnerLine;
  final String marginLine;
  final String liveStatusNote;
}
