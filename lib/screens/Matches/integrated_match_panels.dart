import 'package:flutter/material.dart';

import '../../core/apiServices/user_api.dart';
import 'Stats_Batting/integrated_player_stats_screen.dart';
import 'match_scorecard_content.dart';

Map<String, dynamic> _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : {};
List<Map<String, dynamic>> _asRows(dynamic value) => value is List
    ? [
        for (final row in value)
          if (row is Map) Map<String, dynamic>.from(row),
      ]
    : [];
String _display(dynamic value, [String empty = '—']) =>
    value == null || value.toString().isEmpty ? empty : value.toString();
int _int(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

const _panel = Color(0xFF151D25);
const _mint = Color(0xFF21C47E);
const _muted = Color(0xFFADB5BE);

class MatchScorecardPanel extends StatefulWidget {
  const MatchScorecardPanel({
    super.key,
    required this.matchId,
    required this.scoreData,
  });
  final int matchId;
  final Map<String, dynamic> scoreData;
  @override
  State<MatchScorecardPanel> createState() => _MatchScorecardPanelState();
}

class _MatchScorecardPanelState extends State<MatchScorecardPanel> {
  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = true;
  String? _selectedKey;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = _asMap(
        await UserApis().getMatchScorecard(widget.matchId),
      );
      if (!mounted) return;
      setState(() {
        _data = response['success'] == true ? _asMap(response['data']) : null;
        _error = _data == null
            ? _display(
                response['message'] ?? response['error'],
                'Scorecard unavailable.',
              )
            : null;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Scorecard unavailable.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    final innings = [
      ..._asRows(data?['innings']),
      ..._asRows(data?['super_overs']),
    ];
    return RefreshIndicator(
      onRefresh: _fetch,
      color: _mint,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (_loading && data == null)
            const Padding(
              padding: EdgeInsets.only(top: 70),
              child: Center(child: CircularProgressIndicator(color: _mint)),
            ),
          if (_error != null) _notice(_error!),
          if (data != null)
            MatchScorecardContent(
              data: data,
              scoreData: widget.scoreData,
              innings: innings,
              selectedKey: _selectedKey,
              onSelect: (key) => setState(() => _selectedKey = key),
            ),
        ],
      ),
    );
  }
}

class MatchCommentaryPanel extends StatefulWidget {
  const MatchCommentaryPanel({
    super.key,
    required this.matchId,
    this.availability,
  });
  final int matchId;
  final String? availability;
  @override
  State<MatchCommentaryPanel> createState() => _MatchCommentaryPanelState();
}

class _MatchCommentaryPanelState extends State<MatchCommentaryPanel> {
  List<Map<String, dynamic>> _items = [];
  int _page = 0;
  int _lastPage = 1;
  bool _loading = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _fetch(refresh: true);
  }

  Future<void> _fetch({bool refresh = false}) async {
    if (_loading || (!refresh && _page >= _lastPage)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final next = refresh ? 1 : _page + 1;
    try {
      final response = _asMap(
        await UserApis().getMatchCommentary(widget.matchId, page: next),
      );
      if (!mounted) return;
      final data = _asMap(response['data']);
      if (response['success'] != true) {
        setState(
          () => _error = _display(
            response['message'] ?? response['error'],
            'Commentary unavailable.',
          ),
        );
      } else {
        final rows = _asRows(data['items']);
        final meta = _asMap(data['meta']);
        setState(() {
          final merged = refresh ? <Map<String, dynamic>>[] : [..._items];
          final ids = merged
              .map((e) => _display(e['event_uuid'] ?? e['id']))
              .toSet();
          for (final row in rows) {
            if (ids.add(_display(row['event_uuid'] ?? row['id']))) {
              merged.add(row);
            }
          }
          _items = merged;
          _page = _int(meta['current_page']) == 0
              ? next
              : _int(meta['current_page']);
          _lastPage = _int(meta['last_page']) == 0
              ? _page
              : _int(meta['last_page']);
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Commentary unavailable.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () => _fetch(refresh: true),
    color: _mint,
    child: ListView(
      padding: const EdgeInsets.all(20),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        if (widget.availability != null && widget.availability != 'COMPLETE')
          _notice('Recorded commentary may be incomplete.'),
        if (_error != null) ...[const SizedBox(height: 10), _notice(_error!)],
        if (_items.isEmpty && !_loading) ...[
          const SizedBox(height: 100),
          const Center(
            child: Text(
              'No recorded deliveries yet.',
              style: TextStyle(color: _muted),
            ),
          ),
        ],
        for (final item in _items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _card(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF234836),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      _display(item['ball_label']),
                      style: const TextStyle(
                        color: _mint,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _display(item['text'], 'Delivery recorded.'),
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${_display(item['innings_type'])} · Innings ${_display(item['innings_number'])}',
                          style: const TextStyle(color: _muted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  if (_int(item['runs']) > 0 || _int(item['wickets']) > 0)
                    Text(
                      _int(item['wickets']) > 0 ? 'W' : '${item['runs']}',
                      style: const TextStyle(
                        color: _mint,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (_loading)
          const Center(child: CircularProgressIndicator(color: _mint)),
        if (!_loading && _page < _lastPage)
          TextButton(
            onPressed: () => _fetch(),
            child: const Text(
              'Load earlier deliveries',
              style: TextStyle(color: _mint),
            ),
          ),
      ],
    ),
  );
}

class MatchGraphPanel extends StatefulWidget {
  const MatchGraphPanel({super.key, required this.matchId, this.availability});
  final int matchId;
  final String? availability;
  @override
  State<MatchGraphPanel> createState() => _MatchGraphPanelState();
}

class _MatchGraphPanelState extends State<MatchGraphPanel> {
  List<Map<String, dynamic>> _series = [];
  List<Map<String, dynamic>> _commentary = [];
  int _commentaryRequest = 0;
  int _selected = 0;
  bool _superOvers = false;
  bool _loading = true;
  String? _error;
  String _identity(Map<String, dynamic> s) =>
      '${s['innings_type']}:${s['super_over_round']}:${s['innings_number']}:${s['team_id']}';
  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = _asMap(
        await UserApis().getMatchGraphs(
          widget.matchId,
          includeSuperOvers: _superOvers,
        ),
      );
      if (!mounted) return;
      final data = _asMap(response['data']);
      final previous = _series.isEmpty ? null : _identity(_series[_selected]);
      setState(() {
        _series = response['success'] == true ? _asRows(data['series']) : [];
        if (previous != null) {
          final next = _series.indexWhere((s) => _identity(s) == previous);
          _selected = next < 0 ? 0 : next;
        } else if (_selected >= _series.length) {
          _selected = 0;
        }
        _error = response['success'] == true
            ? null
            : _display(
                response['message'] ?? response['error'],
                'Graph unavailable.',
              );
        _loading = false;
      });
      await _fetchCommentary();
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Graph unavailable.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _fetchCommentary() async {
    if (_series.isEmpty) return;
    final version = ++_commentaryRequest;
    final selected = _series[_selected];
    try {
      final response = _asMap(
        await UserApis().getMatchCommentary(
          widget.matchId,
          innings: _int(selected['innings_number']),
          inningsType: selected['innings_type']?.toString(),
          perPage: 10,
        ),
      );
      if (!mounted || version != _commentaryRequest) return;
      final rows = _asRows(_asMap(response['data'])['items']);
      final round = selected['super_over_round']?.toString();
      setState(
        () => _commentary = response['success'] == true
            ? rows
                  .where(
                    (item) => item['super_over_round']?.toString() == round,
                  )
                  .take(3)
                  .toList()
            : [],
      );
    } catch (_) {
      if (mounted && version == _commentaryRequest) {
        setState(() => _commentary = []);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final series = _series.isEmpty ? <String, dynamic>{} : _series[_selected];
    final bars = _asRows(series['manhattan']);
    final worm = _asRows(series['worm']);
    final maxRuns = bars.fold<int>(
      1,
      (m, b) => _int(b['runs']) > m ? _int(b['runs']) : m,
    );
    final insights = _asMap(series['insights']);
    return RefreshIndicator(
      onRefresh: _fetch,
      color: _mint,
      child: ListView(
        padding: const EdgeInsets.all(20),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (widget.availability != null && widget.availability != 'COMPLETE')
            _notice('Recorded graph data may be incomplete.'),
          if (_loading && _series.isEmpty)
            const Center(child: CircularProgressIndicator(color: _mint)),
          if (_error != null) _notice(_error!),
          if (!_loading && _series.isEmpty && _error == null)
            _notice('No recorded delivery data yet.'),
          if (_series.isNotEmpty) ...[
            SwitchListTile(
              value: _superOvers,
              activeThumbColor: _mint,
              title: const Text(
                'Include Super Overs',
                style: TextStyle(color: Colors.white),
              ),
              onChanged: (value) {
                _superOvers = value;
                _fetch();
              },
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < _series.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          '${_display(_series[i]['innings_type'])} ${_display(_series[i]['innings_number'])}${_series[i]['super_over_round'] == null ? '' : ' · Round ${_series[i]['super_over_round']}'}',
                        ),
                        selected: i == _selected,
                        selectedColor: _mint,
                        backgroundColor: _panel,
                        labelStyle: TextStyle(
                          color: i == _selected ? Colors.black : Colors.white,
                        ),
                        onSelected: (_) {
                          setState(() {
                            _selected = i;
                            _commentary = [];
                          });
                          _fetchCommentary();
                        },
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_display(series['runs'], '0')}/${_display(series['wickets'], '0')} · ${_display(series['overs_notation'], '0.0')} overs',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Runs by over', style: TextStyle(color: _muted)),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 190,
                    child: bars.isEmpty
                        ? const Center(
                            child: Text(
                              'No overs recorded.',
                              style: TextStyle(color: _muted),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (final bar in bars)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${_display(bar['runs'], '0')}${_int(bar['wickets']) > 0 ? ' • W' : ''}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Container(
                                          width: 34,
                                          height:
                                              130 *
                                                  _int(bar['runs']) /
                                                  maxRuns +
                                              4,
                                          decoration: BoxDecoration(
                                            color: bar['is_current'] == true
                                                ? const Color(0xFFFFA900)
                                                : _mint,
                                            borderRadius:
                                                const BorderRadius.vertical(
                                                  top: Radius.circular(5),
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          _display(bar['over']),
                                          style: const TextStyle(
                                            color: _muted,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (worm.length > 1) ...[
              _card(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cumulative runs',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 150,
                      width: double.infinity,
                      child: CustomPaint(painter: _WormPainter(worm)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            for (final entry in [
              ('Highest scoring over', 'highest_scoring_over', 'runs'),
              ('Lowest scoring over', 'lowest_scoring_over', 'runs'),
              ('Most wickets', 'most_wickets_over', 'wickets'),
              ('Most boundaries', 'most_boundaries_over', 'boundaries'),
            ])
              if (insights[entry.$2] != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _card(
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.$1,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        Text(
                          'Over ${_display(_asMap(insights[entry.$2])['over'])} · ${_display(_asMap(insights[entry.$2])[entry.$3], '0')}',
                          style: const TextStyle(color: _mint),
                        ),
                      ],
                    ),
                  ),
                ),
            if (_commentary.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text(
                'Latest commentary',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              for (final item in _commentary)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _card(
                    Text(
                      '${_display(item['ball_label'])}  ${_display(item['text'])}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }
}

class _WormPainter extends CustomPainter {
  const _WormPainter(this.rows);
  final List<Map<String, dynamic>> rows;
  @override
  void paint(Canvas canvas, Size size) {
    if (rows.length < 2) return;
    final maxOver = rows
        .map((e) => _int(e['over']))
        .fold<int>(1, (a, b) => b > a ? b : a);
    final maxRuns = rows
        .map((e) => _int(e['runs']))
        .fold<int>(1, (a, b) => b > a ? b : a);
    final grid = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final path = Path();
    for (var i = 0; i < rows.length; i++) {
      final x = size.width * _int(rows[i]['over']) / maxOver;
      final y = size.height * (1 - _int(rows[i]['runs']) / maxRuns);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _mint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _WormPainter oldDelegate) =>
      oldDelegate.rows != rows;
}

Widget _card(Widget child) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(14),
  decoration: BoxDecoration(
    color: _panel,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.white12),
  ),
  child: child,
);
Widget _notice(String message) =>
    _card(Text(message, style: const TextStyle(color: _muted)));

class MatchStatsPanel extends StatefulWidget {
  const MatchStatsPanel({super.key, required this.matchId, this.tournamentId});
  final int matchId;
  final int? tournamentId;
  @override
  State<MatchStatsPanel> createState() => _MatchStatsPanelState();
}

class _MatchStatsPanelState extends State<MatchStatsPanel> {
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _entries = [];
  String? _category;
  String? _error;
  String? _availability;
  bool _loading = true;
  int _page = 0;
  int _lastPage = 1;
  int _request = 0;
  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final response = _asMap(await UserApis().getLeaderboardCategories());
      if (!mounted) return;
      final data = _asMap(response['data']);
      final raw = _asRows(data['categories']);
      if (response['success'] != true || raw.isEmpty) {
        setState(() {
          _error = _display(
            response['message'] ?? response['error'],
            'Statistics unavailable.',
          );
          _loading = false;
        });
        return;
      }
      setState(() {
        _categories = raw;
        _category = _display(raw.first['category']);
      });
      _loadRows(refresh: true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Statistics unavailable.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadRows({bool refresh = false}) async {
    if (_category == null ||
        (_loading && !refresh) ||
        (!refresh && _page >= _lastPage)) {
      return;
    }
    final version = refresh ? ++_request : _request;
    final page = refresh ? 1 : _page + 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = _asMap(
        await UserApis().getMatchLeaderboard(
          widget.matchId,
          _category!,
          page: page,
          perPage: 25,
        ),
      );
      if (!mounted || version != _request) return;
      final data = _asMap(response['data']);
      if (response['success'] != true) {
        setState(() {
          _error = _display(
            response['message'] ?? response['error'],
            'Leaderboard unavailable.',
          );
          _loading = false;
        });
        return;
      }
      final meta = _asMap(data['meta']);
      setState(() {
        _availability = _asMap(data['data_availability'])['status']?.toString();
        _entries = refresh
            ? _asRows(data['entries'])
            : [..._entries, ..._asRows(data['entries'])];
        _page = _int(meta['page']) == 0 ? page : _int(meta['page']);
        _lastPage = _int(meta['last_page']) == 0
            ? _page
            : _int(meta['last_page']);
        _loading = false;
      });
    } catch (_) {
      if (mounted && version == _request) {
        setState(() {
          _error = 'Leaderboard unavailable.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () => _loadRows(refresh: true),
    color: _mint,
    child: ListView(
      padding: const EdgeInsets.all(20),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        if (_categories.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final c in _categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        _display(c['label'] ?? c['name'] ?? c['category']),
                      ),
                      selected: _category == c['category'],
                      selectedColor: _mint,
                      backgroundColor: _panel,
                      labelStyle: TextStyle(
                        color: _category == c['category']
                            ? Colors.black
                            : Colors.white,
                      ),
                      onSelected: (_) {
                        setState(() => _category = _display(c['category']));
                        _loadRows(refresh: true);
                      },
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        if (_error != null) _notice(_error!),
        if (_availability != null && _availability != 'COMPLETE')
          _notice('Player statistics ${_availability!.toLowerCase()}.'),
        if (_entries.isEmpty && !_loading && _error == null)
          _notice('No recorded statistics yet.'),
        for (final entry in _entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap:
                  widget.tournamentId == null || _int(entry['player_id']) == 0
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => IntegratedPlayerStatsScreen(
                          tournamentId: widget.tournamentId!,
                          playerId: _int(entry['player_id']),
                        ),
                      ),
                    ),
              child: _card(
                Row(
                  children: [
                    SizedBox(
                      width: 38,
                      child: Text(
                        '#${_display(entry['rank'])}',
                        style: const TextStyle(
                          color: _mint,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _display(
                              entry['name'] ??
                                  _asMap(entry['identity'])['name'],
                              'Player',
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _display(
                              _asMap(_asMap(entry['identity'])['team'])['name'],
                              '',
                            ),
                            style: const TextStyle(color: _muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _display(entry['value']),
                      style: const TextStyle(
                        color: _mint,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (_loading)
          const Center(child: CircularProgressIndicator(color: _mint)),
        if (!_loading && _page < _lastPage)
          TextButton(
            onPressed: () => _loadRows(),
            child: const Text('View more', style: TextStyle(color: _mint)),
          ),
      ],
    ),
  );
}

class MatchInfoPanel extends StatelessWidget {
  const MatchInfoPanel({super.key, required this.matchData});
  final Map<String, dynamic> matchData;
  @override
  Widget build(BuildContext context) {
    final teams = _asRows(matchData['teams']);
    final tournament = _asMap(matchData['tournament']);
    final venue = _asMap(matchData['venue']);
    final round = _asMap(matchData['round']);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Match information',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              _infoRow('Tournament', tournament['name']),
              _infoRow('Round', round['name']),
              _infoRow('Venue', venue['name']),
              _infoRow(
                'Status',
                matchData['status_label'] ?? matchData['status'],
              ),
              for (final team in teams) _infoRow('Team', team['name']),
            ],
          ),
        ),
      ],
    );
  }
}

Widget _infoRow(String title, dynamic value) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: Row(
    children: [
      SizedBox(
        width: 96,
        child: Text(title, style: const TextStyle(color: _muted)),
      ),
      Expanded(
        child: Text(
          _display(value),
          style: const TextStyle(color: Colors.white),
        ),
      ),
    ],
  ),
);
