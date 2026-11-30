import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/apiServices/user_api.dart';
import 'integrated_player_stats_screen.dart';

/// Tournament-scoped cricket boards. The category catalog and every row come
/// from the User statistics API; there is no global leaderboard contract.
class IntegratedTournamentStatsScreen extends StatefulWidget {
  const IntegratedTournamentStatsScreen({
    super.key,
    required this.tournamentId,
    this.initialTournament,
  });

  final int tournamentId;
  final Map<String, dynamic>? initialTournament;

  @override
  State<IntegratedTournamentStatsScreen> createState() =>
      _IntegratedTournamentStatsScreenState();
}

class _IntegratedTournamentStatsScreenState
    extends State<IntegratedTournamentStatsScreen> {
  static const _bg = Color(0xFF090D12);
  static const _panel = Color(0xFF101722);
  static const _row = Color(0xFF171B22);
  static const _muted = Color(0xFF9296A0);
  static const _mint = Color(0xFF22BF7D);
  static const _pink = Color(0xFFE957BE);
  static const _blue = Color(0xFF57BDEA);

  Map<String, dynamic>? _tournament;
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _entries = [];
  String _group = 'BATTING';
  String? _category;
  String? _error;
  String? _boardError;
  String? _availability;
  int _total = 0;
  int _page = 1;
  int _lastPage = 1;
  int _requestVersion = 0;
  bool _loading = true;
  bool _boardLoading = false;
  bool _all = false;

  @override
  void initState() {
    super.initState();
    _tournament = widget.initialTournament;
    _loadInitial();
  }

  Map<String, dynamic>? _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : null;

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<dynamic>([
        UserApis().getLeaderboardCategories(),
        UserApis().getTournamentDetail(widget.tournamentId),
      ]);
      if (!mounted) return;
      final catalog = _map(results[0]);
      final categories = _map(catalog?['data'])?['categories'];
      if (catalog?['success'] != true ||
          categories is! List ||
          categories.isEmpty) {
        setState(() {
          _loading = false;
          _error =
              catalog?['message']?.toString() ??
              catalog?['error']?.toString() ??
              'Could not load statistics categories.';
        });
        return;
      }
      final detail = _map(results[1]);
      final detailData = _map(detail?['data']);
      setState(() {
        _categories = [
          for (final entry in categories)
            if (entry is Map) Map<String, dynamic>.from(entry),
        ]..sort((a, b) => _int(a['order']).compareTo(_int(b['order'])));
        _tournament =
            _map(detailData?['tournament']) ?? detailData ?? _tournament;
        _loading = false;
      });
      _selectGroup('BATTING');
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Could not load statistics.';
        });
      }
    }
  }

  static int _int(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

  List<Map<String, dynamic>> get _groupCategories =>
      _categories.where((c) => c['group'] == _group).toList();

  void _selectGroup(String group) {
    final values = _categories.where((c) => c['group'] == group).toList();
    if (values.isEmpty) return;
    setState(() => _group = group);
    _selectCategory(values.first['category'].toString());
  }

  Future<void> _selectCategory(String category, {bool all = false}) async {
    final version = ++_requestVersion;
    setState(() {
      _category = category;
      _all = all;
      _page = 1;
      _entries = [];
      _boardError = null;
      _boardLoading = true;
    });
    await _fetchBoard(version, first: true);
  }

  Future<void> _fetchBoard(int version, {required bool first}) async {
    final category = _category;
    if (category == null) return;
    try {
      final response = await UserApis().getTournamentLeaderboard(
        widget.tournamentId,
        category,
        limit: _all ? null : 7,
        page: _all ? (first ? 1 : _page + 1) : null,
        perPage: _all ? 25 : null,
      );
      if (!mounted || version != _requestVersion) return;
      final body = _map(response);
      final data = _map(body?['data']);
      if (body?['success'] != true || data == null) {
        setState(() {
          _boardLoading = false;
          _boardError =
              body?['message']?.toString() ??
              body?['error']?.toString() ??
              'Could not load this leaderboard.';
        });
        return;
      }
      final rawEntries = data['entries'];
      final meta = _map(data['meta']) ?? {};
      setState(() {
        final next = [
          if (!first) ..._entries,
          if (rawEntries is List)
            for (final e in rawEntries)
              if (e is Map) Map<String, dynamic>.from(e),
        ];
        final ids = <int>{};
        _entries = [
          for (final e in next)
            if (ids.add(_int(e['player_id']))) e,
        ];
        _total = _int(meta['total']);
        _page = _int(meta['page']);
        _lastPage = _int(meta['last_page']);
        _availability = _map(data['data_availability'])?['status']?.toString();
        _boardError = null;
        _boardLoading = false;
      });
    } catch (_) {
      if (!mounted || version != _requestVersion) return;
      setState(() {
        _boardLoading = false;
        _boardError = 'Could not load this leaderboard.';
      });
    }
  }

  String _subtitle(Map<String, dynamic> e) {
    final team = _map(_map(e['identity'])?['team'])?['name']?.toString();
    String detail;
    switch (_category) {
      case 'MOST_RUNS':
        detail =
            '${e['innings_played'] ?? 0} inns · ${e['strike_rate'] ?? '—'} sr';
      case 'MOST_WICKETS':
      case 'BEST_ECONOMY':
        detail = '${e['runs_conceded'] ?? 0} runs · ${e['overs'] ?? '—'} ovr';
      case 'BEST_BOWLING_FIGURES':
        detail = '${_map(e['best_bowling_innings'])?['overs'] ?? '—'} ovr';
      case 'MOST_DOT_BALLS':
        detail = '${e['overs'] ?? '—'} ovr';
      case 'MOST_FOURS':
      case 'MOST_SIXES':
        detail = '${e['innings_played'] ?? 0} inns · ${e['runs'] ?? 0} runs';
      case 'HIGHEST_SCORE':
        detail =
            '${_map(e['highest_score_innings'])?['balls_faced'] ?? '—'} balls';
      case 'BEST_STRIKE_RATE':
        detail = '${e['runs'] ?? 0} off ${e['balls_faced'] ?? 0} balls';
      case 'MVP':
        detail = '${e['matches_played'] ?? 0} matches';
      default:
        detail = '';
    }
    return [
      if (team != null && team.isNotEmpty) team,
      if (detail.isNotEmpty) detail,
    ].join(' · ');
  }

  String _value(Map<String, dynamic> e) {
    final value = e['value']?.toString() ?? '—';
    if (_category == 'HIGHEST_SCORE' &&
        _map(e['highest_score_innings'])?['not_out'] == true) {
      return '$value*';
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final t = _tournament ?? {};
    final name = t['name']?.toString() ?? 'Tournament';
    final code = t['code']?.toString();
    final date = DateTime.tryParse(
      _map(t['dates'])?['tournament_start_at']?.toString() ?? '',
    );
    final status = _map(t['status'])?['label']?.toString() ?? '';
    final categories = _groupCategories;
    final current = _categories
        .where((c) => c['category'] == _category)
        .firstOrNull;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    style: IconButton.styleFrom(backgroundColor: _row),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tournament Details',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          [if (code != null) code, name].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _muted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 18),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: _panel,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Text(
                    status,
                    style: const TextStyle(color: _blue, fontSize: 12),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _map(t['sport'])?['name']?.toString() ?? '',
                    style: const TextStyle(
                      color: Color(0xFFFFB400),
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  if (date != null)
                    Text(
                      DateFormat('dd MMM yyyy, h:mm a').format(date.toLocal()),
                      style: const TextStyle(color: _muted, fontSize: 10),
                    ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 17),
              child: Text(
                'Stats',
                style: TextStyle(
                  color: Color(0xFFFFB400),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (_loading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              Expanded(
                child: Center(
                  child: TextButton(
                    onPressed: _loadInitial,
                    child: Text('$_error\nTap to retry'),
                  ),
                ),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final group in const ['BATTING', 'BOWLING', 'OVERALL'])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: ChoiceChip(
                        label: Text(
                          group[0] + group.substring(1).toLowerCase(),
                        ),
                        selected: _group == group,
                        selectedColor: _mint,
                        backgroundColor: _row,
                        onSelected: (_) => _selectGroup(group),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 20),
                  itemBuilder: (_, i) {
                    final c = categories[i];
                    final selected = c['category'] == _category;
                    return InkWell(
                      onTap: () => _selectCategory(c['category'].toString()),
                      child: Text(
                        c['label']?.toString() ?? '',
                        style: TextStyle(
                          color: selected ? _pink : _muted,
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _selectCategory(_category!, all: _all),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _panel,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    current?['label']?.toString() ?? '',
                                    style: const TextStyle(color: _muted),
                                  ),
                                ),
                                Text(
                                  current?['unit']?.toString() ?? '',
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                            if (_availability == 'PARTIAL' ||
                                _availability == 'UNAVAILABLE')
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  'Player statistics $_availability',
                                  style: const TextStyle(
                                    color: Color(0xFFFFB400),
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 10),
                            if (_boardLoading && _entries.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(28),
                                child: CircularProgressIndicator(),
                              )
                            else if (_boardError != null && _entries.isEmpty)
                              TextButton(
                                onPressed: () =>
                                    _selectCategory(_category!, all: _all),
                                child: Text('$_boardError Tap to retry'),
                              )
                            else if (_entries.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(25),
                                child: Text(
                                  'No eligible players yet.',
                                  style: TextStyle(color: _muted),
                                ),
                              )
                            else
                              for (final entry in _entries) _entryTile(entry),
                            if (!_all && _total > _entries.length)
                              TextButton(
                                onPressed: () =>
                                    _selectCategory(_category!, all: true),
                                child: Text(
                                  'View All ($_total) →',
                                  style: const TextStyle(color: _blue),
                                ),
                              ),
                            if (_all && _page < _lastPage)
                              TextButton(
                                onPressed: _boardLoading
                                    ? null
                                    : () {
                                        setState(() => _boardLoading = true);
                                        _fetchBoard(
                                          _requestVersion,
                                          first: false,
                                        );
                                      },
                                child: Text(
                                  _boardLoading ? 'Loading…' : 'Load more',
                                  style: const TextStyle(color: _blue),
                                ),
                              ),
                            if (_boardError != null && _entries.isNotEmpty)
                              TextButton(
                                onPressed: () =>
                                    _fetchBoard(_requestVersion, first: false),
                                child: Text(_boardError!),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _entryTile(Map<String, dynamic> entry) {
    final rank = _int(entry['rank']);
    final playerId = _int(entry['player_id']);
    final name = entry['name']?.toString() ?? 'Player';
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((s) => s.isEmpty ? '' : s[0])
        .join()
        .toUpperCase();
    return InkWell(
      onTap: playerId <= 0
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => IntegratedPlayerStatsScreen(
                  tournamentId: widget.tournamentId,
                  playerId: playerId,
                  tournamentName: _tournament?['name']?.toString(),
                  tournamentCode: _tournament?['code']?.toString(),
                ),
              ),
            ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 7),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: _row,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 25,
              child: Text(
                '$rank',
                style: TextStyle(
                  color: rank == 1 ? const Color(0xFFFFB400) : _muted,
                ),
              ),
            ),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF29281E),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                initials,
                style: const TextStyle(color: Color(0xFFFFB400), fontSize: 12),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  Text(
                    _subtitle(entry),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _muted, fontSize: 10),
                  ),
                ],
              ),
            ),
            Text(
              _value(entry),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Icon(Icons.chevron_right, color: _blue),
          ],
        ),
      ),
    );
  }
}
