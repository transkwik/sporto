import 'package:flutter/material.dart';
import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/match_data_parser.dart';
import 'lmatch_detail_screen.dart';

class TournamentFixturesScreen extends StatefulWidget {
  const TournamentFixturesScreen({
    super.key,
    required this.tournamentId,
    required this.tournamentName,
  });
  final int tournamentId;
  final String tournamentName;
  @override
  State<TournamentFixturesScreen> createState() =>
      _TournamentFixturesScreenState();
}

class _TournamentFixturesScreenState extends State<TournamentFixturesScreen> {
  List<Map<String, dynamic>> _matches = [];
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
    final page = refresh ? 1 : _page + 1;
    try {
      final response = await UserApis().getMatchList(
        tournamentId: widget.tournamentId,
        page: page,
      );
      if (!mounted) return;
      if (response is! Map ||
          response['success'] != true ||
          response['data'] is! Map) {
        setState(
          () => _error = response is Map
              ? (response['message'] ?? response['error'])?.toString()
              : 'Fixtures unavailable.',
        );
        return;
      }
      final data = response['data'] as Map;
      final raw = data['items'];
      final rows = raw is List
          ? [
              for (final item in raw)
                if (item is Map) Map<String, dynamic>.from(item),
            ]
          : <Map<String, dynamic>>[];
      setState(() {
        final merged = refresh ? <Map<String, dynamic>>[] : [..._matches];
        final ids = merged.map((m) => m['id']?.toString()).toSet();
        for (final row in rows) {
          if (ids.add(row['id']?.toString())) merged.add(row);
        }
        _matches = merged;
        _page = int.tryParse(data['current_page']?.toString() ?? '') ?? page;
        _lastPage = int.tryParse(data['last_page']?.toString() ?? '') ?? _page;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Fixtures unavailable.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final match in _matches) {
      final stage = match['stage'] is Map
          ? match['stage']['name']?.toString()
          : null;
      final round = match['round'] is Map
          ? match['round']['name']?.toString()
          : null;
      final label = [
        if (stage != null) stage,
        if (round != null) round,
      ].join(' · ');
      groups
          .putIfAbsent(label.isEmpty ? 'Fixtures' : label, () => [])
          .add(match);
    }
    return Scaffold(
      backgroundColor: AppColors.authBackgroundBottom,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.authBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => Navigator.pop(context)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.tournamentName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Tournament fixtures',
                    style: TextStyle(
                      color: AppColors.amberAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _fetch(refresh: true),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      if (_error != null)
                        Text(
                          _error!,
                          style: const TextStyle(color: Colors.orangeAccent),
                        ),
                      if (!_loading && _matches.isEmpty && _error == null)
                        const Text(
                          'No fixtures published yet.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      for (final group in groups.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
                          child: Text(
                            group.key,
                            style: const TextStyle(
                              color: AppColors.mintGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        for (final match in group.value)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: ListTile(
                              tileColor: const Color(0xFF1A2230),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              title: Text(
                                '${MatchDataParser.team(match, isA: true).name}  vs  ${MatchDataParser.team(match, isA: false).name}',
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                '${MatchDataParser.timeLabel(match)} · ${match['status_label'] ?? ''}',
                                style: const TextStyle(color: Colors.white54),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: AppColors.mintGreen,
                              ),
                              onTap: () {
                                final id = int.tryParse(
                                  match['id']?.toString() ?? '',
                                );
                                if (id != null) {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          LiveMatchDetailScreen(matchId: id),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                      ],
                      if (_loading)
                        const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.mintGreen,
                          ),
                        ),
                      if (!_loading && _page < _lastPage)
                        TextButton(
                          onPressed: () => _fetch(),
                          child: const Text('Load more fixtures'),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
