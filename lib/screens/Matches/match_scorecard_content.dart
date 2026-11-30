import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _surface = Color(0xFF0B0F17);
const _heading = Color(0xFF293244);
const _border = Color(0xFF263149);
const _muted = Color(0xFF9AA3B1);
const _sponsor = Color(0xFF17C78C);

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : {};
List<Map<String, dynamic>> _rows(dynamic value) => value is List
    ? [
        for (final row in value)
          if (row is Map) Map<String, dynamic>.from(row),
      ]
    : [];
String _value(dynamic value, [String fallback = '—']) =>
    value == null || value.toString().trim().isEmpty
    ? fallback
    : value.toString();
int _number(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

String scorecardInningsKey(Map<String, dynamic> innings) => [
  innings['innings_type'],
  innings['super_over_round'],
  innings['innings_number'],
  innings['batting_team_id'],
].map((part) => part?.toString() ?? '').join('|');

class MatchScorecardContent extends StatelessWidget {
  const MatchScorecardContent({
    super.key,
    required this.data,
    required this.scoreData,
    required this.innings,
    required this.selectedKey,
    required this.onSelect,
  });

  final Map<String, dynamic> data;
  final Map<String, dynamic> scoreData;
  final List<Map<String, dynamic>> innings;
  final String? selectedKey;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final selected =
        innings
            .where((i) => scorecardInningsKey(i) == selectedKey)
            .firstOrNull ??
        (innings.isEmpty ? <String, dynamic>{} : innings.first);
    final availability = _map(data['data_availability']);
    final totals = _map(selected['totals']);
    final resultMessage = _value(_map(data['result'])['message'], '');
    final wickets = _rows(selected['fall_of_wickets']);
    final batting = _rows(selected['batting']);
    final bowling = _rows(selected['bowling']);
    final yetToBat = _rows(selected['yet_to_bat']);
    final lineupStatus = _map(selected['yet_to_bat_availability'])['status'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MatchScoreSummary(
          scoreData: scoreData,
          scorecardData: data,
          selected: selected,
          resultMessage: resultMessage,
        ),
        const SizedBox(height: 18),
        if (innings.isEmpty)
          const _Message('No recorded innings yet.')
        else ...[
          Row(
            children: [
              for (var index = 0; index < innings.length; index++) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(
                  child: _InningsButton(
                    innings: innings[index],
                    active:
                        scorecardInningsKey(innings[index]) ==
                        scorecardInningsKey(selected),
                    onTap: () => onSelect(scorecardInningsKey(innings[index])),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Text(
            '${_value(totals['runs'])}/${_value(totals['wickets'])} '
            '(${_value(totals['overs'])} overs)',
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (availability['status'] == 'PARTIAL') ...[
            _Message(
              _value(
                availability['message'],
                'Recorded player data is partial.',
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (availability['status'] == 'UNAVAILABLE')
            _Message(
              _value(
                availability['message'],
                'Ball-by-ball player data unavailable.',
              ),
            )
          else ...[
            _ScoreTable(
              heading: 'Batting',
              labels: const ['R', 'B', '4s', '6s', 'SR'],
              rows: [
                for (final player in batting)
                  _ScoreRow(
                    name: _value(player['name'], 'Player'),
                    sponsor: _sponsorName(player),
                    detail: _dismissal(player),
                    values: [
                      _value(player['runs']),
                      _value(player['balls_faced']),
                      _value(player['fours']),
                      _value(player['sixes']),
                      _value(player['strike_rate']),
                    ],
                  ),
              ],
              footer: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FooterLine('Extras', _extras(_map(totals['extras']))),
                  if (lineupStatus == 'COMPLETE' && yetToBat.isNotEmpty) ...[
                    const Divider(color: _border, height: 12),
                    Text(
                      'Yet to bat: ${yetToBat.map((p) => _value(p['name'])).join(', ')}',
                      style: GoogleFonts.quicksand(color: _muted, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            if (wickets.isNotEmpty) ...[
              const SizedBox(height: 16),
              _WicketsTable(wickets: wickets),
            ],
            const SizedBox(height: 16),
            _ScoreTable(
              heading: 'Bowling',
              labels: const ['O', 'M', 'R', 'W', 'Econ'],
              rows: [
                for (final player in bowling)
                  _ScoreRow(
                    name: _value(player['name'], 'Player'),
                    sponsor: _sponsorName(player),
                    values: [
                      _value(player['overs']),
                      _value(player['maidens']),
                      _value(player['runs_conceded']),
                      _value(player['wickets']),
                      _value(player['economy_rate']),
                    ],
                  ),
              ],
            ),
            if (lineupStatus == 'UNAVAILABLE') ...[
              const SizedBox(height: 12),
              const _Message('Lineup unavailable.'),
            ],
          ],
        ],
        if (data['player_of_match'] is Map) ...[
          const SizedBox(height: 14),
          _Message(
            'Player of the Match: ${_value(_map(data['player_of_match'])['name'])}',
          ),
        ],
      ],
    );
  }
}

class _MatchScoreSummary extends StatelessWidget {
  const _MatchScoreSummary({
    required this.scoreData,
    required this.scorecardData,
    required this.selected,
    required this.resultMessage,
  });
  final Map<String, dynamic> scoreData;
  final Map<String, dynamic> scorecardData;
  final Map<String, dynamic> selected;
  final String resultMessage;

  @override
  Widget build(BuildContext context) {
    final scoring = _map(scoreData['scoring']);
    final current = _map(scoring['current_innings']);
    final runtime = _map(scoring['runtime']);
    final rates = _map(current['rates']);
    final scoreTeams = _map(_map(scoring['score'])['teams']);
    final teamTotals = _map(scorecardData['team_totals']);
    final battingId = current['batting_team_id'] ?? selected['batting_team_id'];
    final bowlingId = current['bowling_team_id'] ?? selected['bowling_team_id'];
    final batting = _map(scoreTeams[battingId?.toString()]);
    final bowling = _map(scoreTeams[bowlingId?.toString()]);
    final battingTotal = batting.isNotEmpty
        ? batting
        : _map(teamTotals[battingId?.toString()]);
    final bowlingTotal = bowling.isNotEmpty
        ? bowling
        : _map(teamTotals[bowlingId?.toString()]);
    final battingName = _value(
      _map(runtime['current_batting_team'])['name'] ??
          selected['batting_team_name'],
      'Batting team',
    );
    final bowlingName = _value(
      _map(runtime['current_bowling_team'])['name'] ??
          selected['bowling_team_name'],
      'Opposition',
    );
    final runsRequired = rates['runs_required'];
    final ballsRemaining = rates['balls_remaining'];
    final chase = runsRequired != null && ballsRemaining != null
        ? '$battingName need $runsRequired runs in $ballsRemaining balls'
        : resultMessage;
    final initials = battingName
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF432B28), Color(0xFF0C2D20), Color(0xFF354217)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF58C7F5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          initials,
                          style: GoogleFonts.quicksand(
                            color: const Color(0xFF073342),
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              battingName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.quicksand(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  '${_value(battingTotal['score'] ?? battingTotal['runs'])}/'
                                  '${_value(battingTotal['wickets'])}',
                                  style: GoogleFonts.quicksand(
                                    color: const Color(0xFF5CCAFF),
                                    fontSize: 29,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (current['overs_limit'] != null) ...[
                                  const SizedBox(width: 7),
                                  Flexible(
                                    child: Text(
                                      '${_value(battingTotal['overs'])}/'
                                      '${_value(current['overs_limit'])}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.quicksand(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (current['innings_number'] != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Text(
                            _value(current['innings_number']),
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFFFFBE00),
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$bowlingName  ${_value(bowlingTotal['score'] ?? bowlingTotal['runs'])}/'
                    '${_value(bowlingTotal['wickets'])} '
                    '(${_value(bowlingTotal['overs'])})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white60,
                      fontSize: 11,
                    ),
                  ),
                  const Divider(color: Colors.white24, height: 17),
                  Row(
                    children: [
                      Expanded(child: _rate('CRR', rates['current_run_rate'])),
                      _rate('RRR', rates['required_run_rate']),
                    ],
                  ),
                ],
              ),
            ),
            if (chase.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                color: const Color(0xFF151C2B),
                child: Text(
                  chase,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.quicksand(
                    color: const Color(0xFFFFBF00),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _rate(String label, dynamic value) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$label: ',
          style: const TextStyle(color: _muted),
        ),
        TextSpan(
          text: _value(value),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    ),
    style: GoogleFonts.quicksand(fontSize: 11),
  );
}

class _InningsButton extends StatelessWidget {
  const _InningsButton({
    required this.innings,
    required this.active,
    required this.onTap,
  });
  final Map<String, dynamic> innings;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(11),
    child: Ink(
      height: 40,
      decoration: BoxDecoration(
        gradient: active
            ? const LinearGradient(
                colors: [Color(0xFFFF8700), Color(0xFFD5A923)],
              )
            : null,
        color: active ? null : const Color(0xFF1B222E),
        borderRadius: BorderRadius.circular(11),
        border: active ? null : Border.all(color: Colors.white10),
      ),
      child: Center(
        child: Text(
          '${_value(innings['batting_team_name'], 'Innings')} '
          '${innings['innings_type'] == 'SUPER_OVER' ? '· SO' : ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.quicksand(
            color: active ? Colors.white : _muted,
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    ),
  );
}

class _ScoreRow {
  const _ScoreRow({
    required this.name,
    required this.values,
    this.sponsor = '',
    this.detail = '',
  });
  final String name;
  final String sponsor;
  final String detail;
  final List<String> values;
}

class _ScoreTable extends StatelessWidget {
  const _ScoreTable({
    required this.heading,
    required this.labels,
    required this.rows,
    this.footer,
  });
  final String heading;
  final List<String> labels;
  final List<_ScoreRow> rows;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: _surface,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      children: [
        Container(
          height: 32,
          color: _heading,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  heading,
                  style: GoogleFonts.quicksand(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ),
              for (final label in labels)
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.quicksand(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (rows.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'No recorded players.',
              style: TextStyle(color: _muted),
            ),
          ),
        for (final row in rows) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (row.sponsor.isNotEmpty)
                        Text(
                          row.sponsor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: _sponsor,
                            fontSize: 10,
                          ),
                        ),
                      Text(
                        row.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      if (row.detail.isNotEmpty)
                        Text(
                          row.detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: _muted,
                            fontSize: 9,
                          ),
                        ),
                    ],
                  ),
                ),
                for (final value in row.values)
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          maxLines: 1,
                          style: GoogleFonts.quicksand(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(color: _border, height: 1),
        ],
        if (footer != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
            color: const Color(0xFF1B2333),
            child: footer,
          ),
      ],
    ),
  );
}

class _WicketsTable extends StatelessWidget {
  const _WicketsTable({required this.wickets});
  final List<Map<String, dynamic>> wickets;
  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: _surface,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      children: [
        Container(
          height: 31,
          alignment: Alignment.centerLeft,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          color: _heading,
          child: Text(
            'Fall of wickets',
            style: GoogleFonts.quicksand(color: Colors.white70, fontSize: 11),
          ),
        ),
        for (final wicket in wickets) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _value(wicket['player_name']),
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                  ),
                ),
                Text(
                  '${_value(wicket['score'])}-${_value(wicket['wicket_number'])} '
                  '(${_value(wicket['over_number'])}.${_value(wicket['ball_number'])})',
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: _border, height: 1),
        ],
      ],
    ),
  );
}

class _FooterLine extends StatelessWidget {
  const _FooterLine(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(label, style: GoogleFonts.quicksand(color: _muted, fontSize: 12)),
      const Spacer(),
      Text(
        value,
        style: GoogleFonts.quicksand(color: Colors.white, fontSize: 12),
      ),
    ],
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF1B2333),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      style: GoogleFonts.quicksand(color: _muted, fontSize: 12),
    ),
  );
}

String _sponsorName(Map<String, dynamic> row) => _rows(
  row['sponsors'],
).map((s) => _value(s['name'], '')).where((s) => s.isNotEmpty).join(', ');

String _extras(Map<String, dynamic> extras) {
  final parts = <String>[];
  for (final (key, label) in [
    ('bye', 'b'),
    ('leg_bye', 'lb'),
    ('no_ball', 'nb'),
    ('wide', 'w'),
  ]) {
    final count = _number(extras[key]);
    if (count > 0) parts.add('$label $count');
  }
  final total = _value(extras['total'], '0');
  return parts.isEmpty ? total : '$total (${parts.join(', ')})';
}

String _dismissal(Map<String, dynamic> player) {
  final status = _value(player['status'], '').toLowerCase();
  if (status == 'not_out') return 'not out';
  if (status == 'retired_hurt') return 'retired hurt';
  final dismissal = _map(player['dismissal']);
  final bowler = _value(dismissal['bowler_name'], '');
  final fielder = _value(dismissal['fielder_name'], '');
  String attributed(String prefix, String fallback) {
    final parts = [
      prefix,
      if (fielder.isNotEmpty) fielder,
      if (bowler.isNotEmpty) 'b $bowler',
    ];
    return parts.length == 1 ? fallback : parts.join(' ');
  }

  return switch (_value(dismissal['wicket_type'], '').toUpperCase()) {
    'CAUGHT' => attributed('c', 'caught'),
    'BOWLED' => bowler.isEmpty ? 'bowled' : 'b $bowler',
    'LBW' => bowler.isEmpty ? 'lbw' : 'lbw b $bowler',
    'RUN_OUT' => fielder.isEmpty ? 'run out' : 'run out ($fielder)',
    'STUMPED' => attributed('st', 'stumped'),
    _ => status == 'out' ? 'out' : '',
  };
}
