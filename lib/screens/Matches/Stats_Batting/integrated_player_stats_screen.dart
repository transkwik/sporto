import 'package:flutter/material.dart';

import '../../../core/apiServices/user_api.dart';

/// Player drilldown within one tournament. Player IDs here are User IDs.
class IntegratedPlayerStatsScreen extends StatefulWidget {
  const IntegratedPlayerStatsScreen({
    super.key,
    required this.tournamentId,
    required this.playerId,
    this.tournamentName,
    this.tournamentCode,
  });

  final int tournamentId;
  final int playerId;
  final String? tournamentName;
  final String? tournamentCode;

  @override
  State<IntegratedPlayerStatsScreen> createState() =>
      _IntegratedPlayerStatsScreenState();
}

class _IntegratedPlayerStatsScreenState
    extends State<IntegratedPlayerStatsScreen> {
  static const _bg = Color(0xFF090D12);
  static const _card = Color(0xFF151B20);
  static const _muted = Color(0xFF8D929B);
  static const _green = Color(0xFF21C37E);
  static const _blue = Color(0xFF55C2F5);
  static const _pink = Color(0xFFE957BE);

  Map<String, dynamic>? _player;
  String? _availability;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  static Map<String, dynamic> _map(dynamic v) =>
      v is Map ? Map<String, dynamic>.from(v) : {};

  static String _text(dynamic v, [String fallback = '—']) {
    final text = v?.toString().trim();
    return text == null || text.isEmpty ? fallback : text;
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await UserApis().getTournamentPlayerStatistics(
        widget.tournamentId,
        playerId: widget.playerId,
      );
      if (!mounted) return;
      final body = _map(res);
      final data = _map(body['data']);
      final players = data['players'];
      if (body['success'] != true || players is! List) {
        setState(() {
          _error = _text(body['message'] ?? body['error'],
              'Could not load player statistics.');
          _loading = false;
        });
        return;
      }
      final matches = players.where((p) =>
          p is Map && int.tryParse(p['player_id']?.toString() ?? '') == widget.playerId);
      setState(() {
        _player = matches.isEmpty ? null : _map(matches.first);
        _availability = _text(_map(data['data_availability'])['status'], '');
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load player statistics.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _player;
    final identity = _map(p?['identity']);
    final team = _map(identity['team']);
    final batting = _map(p?['batting']);
    final bowling = _map(p?['bowling']);
    final fielding = _map(p?['fielding']);
    final name = _text(p?['name'], 'Player');
    final log = p?['innings_log'] is List
        ? (p!['innings_log'] as List).whereType<Map>().map(_map).toList()
        : <Map<String, dynamic>>[];
    final battingLog = log.where((e) => _map(e['batting'])['appeared'] == true).toList();
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Row(children: [
              IconButton(onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.chevron_left, color: Colors.white),
                style: IconButton.styleFrom(backgroundColor: _card)),
              const SizedBox(width: 8),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white,
                      fontSize: 17, fontWeight: FontWeight.w700)),
                  Text([widget.tournamentCode, widget.tournamentName]
                      .where((e) => e != null && e.isNotEmpty).join(' · '),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _muted, fontSize: 11)),
                ])),
            ]),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Expanded(child: Center(child: TextButton(
              onPressed: _fetch, child: Text('$_error\nTap to retry'))))
          else if (p == null)
            const Expanded(child: Center(child: Text(
              'No recorded appearance for this player.',
              style: TextStyle(color: _muted))))
          else
            Expanded(child: RefreshIndicator(
              onRefresh: _fetch,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [
                        Color(0xFF211821), Color(0xFF1B1420)]),
                      border: Border.all(color: const Color(0xFF653652)),
                      borderRadius: BorderRadius.circular(28)),
                    child: Column(children: [
                      if (identity['photo_url'] is String &&
                          (identity['photo_url'] as String).isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.network(identity['photo_url'].toString(),
                            width: 82, height: 82, fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _avatar(name)),
                        )
                      else _avatar(name),
                      const SizedBox(height: 12),
                      Text(name, textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white,
                          fontSize: 20, fontWeight: FontWeight.w700)),
                      Text(_text(team['name'], 'Team unavailable'),
                        style: const TextStyle(color: _blue, fontSize: 14)),
                      if (identity['is_captain'] == true)
                        const Text('Captain', style: TextStyle(color: _muted)),
                      const SizedBox(height: 15),
                      Row(children: [
                        _summary(_text(p['matches_played'], '0'), 'Matches'),
                        _summary(_text(p['mvp_points'], '0'), 'MVP pts',
                          color: const Color(0xFFFFB400)),
                        _summary(_text(p['wins'], '0'), 'Wins', color: _green),
                      ]),
                    ]),
                  ),
                  if (_availability == 'PARTIAL' || _availability == 'UNAVAILABLE')
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text('Tournament player history is $_availability',
                        style: const TextStyle(color: Color(0xFFFFB400))),
                    ),
                  const SizedBox(height: 22),
                  const Text('Batting', style: TextStyle(color: _muted)),
                  const SizedBox(height: 10),
                  _grid([
                    (_text(batting['innings_played'], '0'), 'Innings', Colors.white),
                    (_text(batting['runs'], '0'), 'Runs', Colors.white),
                    (_text(batting['balls_faced'], '0'), 'Balls Faced', Colors.white),
                    (_text(batting['strike_rate']), 'Strike Rate', _green),
                    (_text(batting['highest_score']), 'Highest Score',
                      const Color(0xFFFFB400)),
                    ('${_text(batting['fours'], '0')}/${_text(batting['sixes'], '0')}',
                      'Fours/Sixes', _pink),
                  ]),
                  const SizedBox(height: 22),
                  const Text('Bowling & Fielding',
                    style: TextStyle(color: _muted)),
                  const SizedBox(height: 10),
                  _grid([
                    (_text(bowling['overs'], '0.0'), 'Overs', Colors.white),
                    (_text(bowling['wickets'], '0'), 'Wickets', _pink),
                    (_text(bowling['runs_conceded'], '0'), 'Runs Conceded', Colors.white),
                    (_text(bowling['economy_rate']), 'Economy', _green),
                    (_text(bowling['best_bowling']), 'Best Figures', _green),
                    (_text(bowling['dot_balls'], '0'), 'Dot Balls', _blue),
                  ]),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Catches / Run-outs  ${_text(fielding['catches'], '0')}/${_text(fielding['run_outs'], '0')}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _pink)),
                  ),
                  const SizedBox(height: 16),
                  const Text('Innings Log',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 8),
                  if (battingLog.isEmpty)
                    const Text('No recorded batting innings.',
                      style: TextStyle(color: _muted))
                  else
                    for (final innings in battingLog) _inningsRow(innings),
                ],
              ),
            )),
        ]),
      ),
    );
  }

  Widget _avatar(String name) => Container(
    width: 82, height: 82, alignment: Alignment.center,
    decoration: BoxDecoration(
      color: const Color(0xFF342A2B),
      borderRadius: BorderRadius.circular(18)),
    child: Text(name.trim().split(RegExp(r'\s+')).take(2)
      .map((s) => s.isEmpty ? '' : s[0]).join().toUpperCase(),
      style: const TextStyle(color: Colors.white, fontSize: 28)),
  );

  Widget _summary(String value, String label, {Color color = Colors.white}) =>
      Expanded(child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(color: _card,
          borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Text(value, style: TextStyle(color: color, fontSize: 17)),
          Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
        ]),
      ));

  Widget _grid(List<(String, String, Color)> values) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: values.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3, mainAxisSpacing: 2, crossAxisSpacing: 2,
      childAspectRatio: 1.35),
    itemBuilder: (_, i) => Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(color: _card,
        borderRadius: BorderRadius.circular(8)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(values[i].$1, style: TextStyle(
            color: values[i].$3, fontSize: 16)),
          const SizedBox(height: 5),
          Text(values[i].$2, textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 11)),
        ]),
    ),
  );

  Widget _inningsRow(Map<String, dynamic> innings) {
    final batting = _map(innings['batting']);
    final opponent = _map(innings['opponent']);
    final round = _map(innings['round']);
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: _card,
        borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('vs ${_text(opponent['name'], 'Unknown opponent')}',
              style: const TextStyle(color: _blue)),
            Text([
              if (round['name'] != null) round['name'],
              if (innings['match_number'] != null)
                'Match ${innings['match_number']}',
            ].join(' · '), style: const TextStyle(
              color: _muted, fontSize: 10)),
          ])),
        Text('${_text(batting['runs'], '0')} (${_text(batting['balls_faced'], '0')})',
          style: const TextStyle(color: Colors.white)),
        const SizedBox(width: 10),
        Text(_text(batting['fours'], '0'),
          style: const TextStyle(color: Colors.white)),
        const SizedBox(width: 10),
        Text(_text(batting['sixes'], '0'),
          style: const TextStyle(color: Colors.white)),
      ]),
    );
  }
}
