import 'package:flutter/material.dart';
import '../dummy_volleyball_data.dart';
import '../live_match_volleyball/volleyball_live_match_detail_screen.dart';
import 'vb_overview_common.dart';

/// Matches tab inside [VolleyballTournamentOverviewScreen]:
/// Filter by Teams + All / Live / Upcoming / Past sub-tabs + date-grouped
/// volleyball match cards.
class VolleyballMatchesTab extends StatefulWidget {
  const VolleyballMatchesTab({
    super.key,
    required this.primaryMatch,
  });

  final VolleyballMatchItem primaryMatch;

  @override
  State<VolleyballMatchesTab> createState() => _VolleyballMatchesTabState();
}

class _VolleyballMatchesTabState extends State<VolleyballMatchesTab> {
  static const List<String> _subTabs = ['All', 'Live', 'Upcoming', 'Past'];

  int _selectedSubTab = 0;
  String _selectedTeam = 'All Teams';

  List<_VbSeriesMatch> get _allMatches {
    final m = widget.primaryMatch;
    return [
      _VbSeriesMatch(
        kind: _VbMatchKind.past,
        dateHeader: 'Today, 15 Dec 2026',
        matchOrdinal: '12th',
        formatLabel: 'Best of 3',
        venue: 'Gachibowli Indoor Stadium, Hyderabad',
        teamA: m.teamA,
        teamB: m.teamB,
        scoreA: '3 Sets',
        detailA: '25-21, 25-19, 25-20',
        scoreB: '0 Sets',
        detailB: '21-25, 19-25, 20-25',
        winnerLine: '${vbShortName(m.teamA)} won',
        marginLine: 'by 3-0 sets',
        startTime: '06:00 PM',
        liveNote: '',
        liveItem: null,
      ),
      _VbSeriesMatch(
        kind: _VbMatchKind.live,
        dateHeader: 'Today, 15 Dec 2026',
        matchOrdinal: '13th',
        formatLabel: 'Best of 5',
        venue: 'KPHB Indoor Stadium, Hyderabad',
        teamA: m.teamA,
        teamB: m.teamB,
        scoreA: '${m.setsWonA} Sets',
        detailA: '25-21, 25-20',
        scoreB: '${m.setsWonB} Sets',
        detailB: '21-25, 20-25',
        winnerLine: '',
        marginLine: '',
        startTime: m.timeLabel,
        liveNote: m.statusNote,
        liveItem: m,
      ),
      _VbSeriesMatch(
        kind: _VbMatchKind.upcoming,
        dateHeader: 'Friday, 16 Dec 2026',
        matchOrdinal: '14th',
        formatLabel: 'Best of 3',
        venue: 'LB Stadium Court 1, Hyderabad',
        teamA: 'Ace Spikers',
        teamB: 'Net Warriors',
        scoreA: '',
        detailA: '',
        scoreB: '',
        detailB: '',
        winnerLine: '',
        marginLine: '',
        startTime: '06:00 PM',
        liveNote: '',
        liveItem: null,
      ),
      _VbSeriesMatch(
        kind: _VbMatchKind.upcoming,
        dateHeader: 'Friday, 16 Dec 2026',
        matchOrdinal: '15th',
        formatLabel: 'Best of 3',
        venue: 'Patny Grounds Court 2, Hyderabad',
        teamA: 'Sunrise VC',
        teamB: 'Orange Block',
        scoreA: '',
        detailA: '',
        scoreB: '',
        detailB: '',
        winnerLine: '',
        marginLine: '',
        startTime: '07:30 PM',
        liveNote: '',
        liveItem: null,
      ),
      _VbSeriesMatch(
        kind: _VbMatchKind.upcoming,
        dateHeader: 'Saturday, 17 Dec 2026',
        matchOrdinal: '16th',
        formatLabel: 'Best of 5',
        venue: 'KPHB Indoor Stadium, Hyderabad',
        teamA: m.teamA,
        teamB: 'Ace Spikers',
        scoreA: '',
        detailA: '',
        scoreB: '',
        detailB: '',
        winnerLine: '',
        marginLine: '',
        startTime: '05:00 PM',
        liveNote: '',
        liveItem: null,
      ),
    ];
  }

  List<String> _teamsFrom(List<_VbSeriesMatch> list) {
    final set = <String>{'All Teams'};
    for (final m in list) {
      set.add(m.teamA);
      set.add(m.teamB);
    }
    return set.toList();
  }

  @override
  Widget build(BuildContext context) {
    final all = _allMatches;
    final filtered = all.where((m) {
      final teamOk = _selectedTeam == 'All Teams' ||
          m.teamA == _selectedTeam ||
          m.teamB == _selectedTeam;
      if (!teamOk) return false;
      switch (_selectedSubTab) {
        case 1:
          return m.kind == _VbMatchKind.live;
        case 2:
          return m.kind == _VbMatchKind.upcoming;
        case 3:
          return m.kind == _VbMatchKind.past;
        default:
          return true;
      }
    }).toList();

    final grouped = <String, List<_VbSeriesMatch>>{};
    for (final m in filtered) {
      grouped.putIfAbsent(m.dateHeader, () => []).add(m);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Row(
          children: [
            Text('Filter by Teams', style: vbText(14, color: Colors.white70)),
            const Spacer(),
            VbPickerLink(
              label: _selectedTeam,
              onTap: () => showVbOptionSheet(
                context: context,
                title: 'Filter by Teams',
                options: _teamsFrom(all),
                selected: _selectedTeam,
                onSelected: (v) => setState(() => _selectedTeam = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        VbDotTabs(
          tabs: _subTabs,
          selected: _selectedSubTab,
          liveIndex: 1,
          onChanged: (i) => setState(() => _selectedSubTab = i),
        ),
        const SizedBox(height: 14),
        if (grouped.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Center(
              child: Text(
                'No volleyball matches found',
                style: vbText(14, color: Colors.white54, weight: FontWeight.w500),
              ),
            ),
          )
        else
          for (final entry in grouped.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 10),
              child: Text(entry.key, style: vbText(13.5, color: Colors.white70)),
            ),
            for (int i = 0; i < entry.value.length; i++) ...[
              _buildCard(entry.value[i]),
              if (i != entry.value.length - 1) const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Widget _buildCard(_VbSeriesMatch m) {
    return GestureDetector(
      onTap: m.liveItem != null
          ? () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      VolleyballLiveMatchDetailScreen(item: m.liveItem!),
                ),
              );
            }
          : null,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: vbCardDecoration(radius: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: vbText(12, color: Colors.white38, weight: FontWeight.w500),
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: vbCardDecoration(
                radius: 14,
                color: const Color(0xFF171C28),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _teamLine(
                          name: vbShortName(m.teamA),
                          initials: vbInitials(m.teamA),
                          score: m.kind == _VbMatchKind.upcoming
                              ? null
                              : m.scoreA,
                          scoreColor: m.kind == _VbMatchKind.live
                              ? Colors.white
                              : Colors.white70,
                        ),
                        const SizedBox(height: 10),
                        _teamLine(
                          name: vbShortName(m.teamB),
                          initials: vbInitials(m.teamB),
                          score: m.kind == _VbMatchKind.upcoming
                              ? null
                              : m.scoreB,
                          scoreColor: m.kind == _VbMatchKind.live
                              ? VbColors.blue
                              : Colors.white70,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 112),
                    child: _rightStatus(m),
                  ),
                ],
              ),
            ),
            if (m.kind == _VbMatchKind.live && m.liveNote.isNotEmpty) ...[
              const SizedBox(height: 10),
              Center(
                child: Text(
                  m.liveNote,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: vbText(12.5, color: const Color(0xFFE88753)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _teamLine({
    required String name,
    required String initials,
    required String? score,
    required Color scoreColor,
  }) {
    return Row(
      children: [
        VbLogoBox(initials: initials, size: 24, circle: true),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: vbText(13, color: Colors.white54),
          ),
        ),
        if (score != null && score.isNotEmpty) ...[
          const SizedBox(width: 6),
          const Text('·', style: TextStyle(color: Colors.white38)),
          const SizedBox(width: 6),
          Text(score, style: vbText(13, color: scoreColor, weight: FontWeight.w800)),
        ],
      ],
    );
  }

  Widget _rightStatus(_VbSeriesMatch m) {
    switch (m.kind) {
      case _VbMatchKind.live:
        return const VbLiveLabel();
      case _VbMatchKind.past:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              m.winnerLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: vbText(12.5, color: VbColors.green, weight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(
              m.marginLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: vbText(11.5, color: Colors.white38, weight: FontWeight.w500),
            ),
          ],
        );
      case _VbMatchKind.upcoming:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Start at',
              style: vbText(11, color: Colors.white38, weight: FontWeight.w500),
            ),
            const SizedBox(height: 3),
            Text(
              m.startTime,
              style: vbText(13, color: Colors.white70, weight: FontWeight.w700),
            ),
          ],
        );
    }
  }
}

enum _VbMatchKind { live, upcoming, past }

class _VbSeriesMatch {
  const _VbSeriesMatch({
    required this.kind,
    required this.dateHeader,
    required this.matchOrdinal,
    required this.formatLabel,
    required this.venue,
    required this.teamA,
    required this.teamB,
    required this.scoreA,
    required this.detailA,
    required this.scoreB,
    required this.detailB,
    required this.winnerLine,
    required this.marginLine,
    required this.startTime,
    required this.liveNote,
    required this.liveItem,
  });

  final _VbMatchKind kind;
  final String dateHeader;
  final String matchOrdinal;
  final String formatLabel;
  final String venue;
  final String teamA;
  final String teamB;
  final String scoreA;
  final String detailA;
  final String scoreB;
  final String detailB;
  final String winnerLine;
  final String marginLine;
  final String startTime;
  final String liveNote;
  final VolleyballMatchItem? liveItem;
}
