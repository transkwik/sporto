import 'package:flutter/material.dart';
import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../Matches/Stats_Batting/integrated_tournament_stats_screen.dart';

/// Statistics are scoped to a selected cricket tournament.
class RankingsScreen extends StatefulWidget {
  const RankingsScreen({super.key});
  @override
  State<RankingsScreen> createState() => _RankingsScreenState();
}

class _RankingsScreenState extends State<RankingsScreen> {
  final _search = TextEditingController();
  List<Map<String, dynamic>> _items = [];
  int _page = 0;
  int _lastPage = 1;
  bool _loading = false;
  String? _error;
  int _request = 0;
  @override
  void initState() {
    super.initState();
    _fetch(refresh: true);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _fetch({bool refresh = false}) async {
    if (_loading && !refresh || !refresh && _page >= _lastPage) return;
    final request = refresh ? ++_request : _request;
    final page = refresh ? 1 : _page + 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await UserApis().getTournamentDiscovery(
        page: page,
        search: _search.text.trim(),
      );
      if (!mounted || request != _request) return;
      if (response is! Map ||
          response['success'] != true ||
          response['data'] is! Map) {
        setState(
          () => _error = response is Map
              ? (response['message'] ?? response['error'])?.toString()
              : 'Could not load tournaments.',
        );
        return;
      }
      final data = response['data'] as Map;
      final raw = data['data'];
      final rows = raw is List
          ? [
              for (final e in raw)
                if (e is Map) Map<String, dynamic>.from(e),
            ]
          : <Map<String, dynamic>>[];
      setState(() {
        final merged = refresh ? <Map<String, dynamic>>[] : [..._items];
        final ids = merged.map((e) => e['id']?.toString()).toSet();
        for (final row in rows) {
          if (ids.add(row['id']?.toString())) merged.add(row);
        }
        _items = merged;
        _page = int.tryParse(data['current_page']?.toString() ?? '') ?? page;
        _lastPage = int.tryParse(data['last_page']?.toString() ?? '') ?? _page;
      });
    } catch (_) {
      if (mounted && request == _request) {
        setState(() => _error = 'Could not load tournaments.');
      }
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cricket = _items
        .where(
          (e) =>
              (e['sport'] is Map ? e['sport']['name'] : '')
                  .toString()
                  .toLowerCase() ==
              'cricket',
        )
        .toList();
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
                    const Text(
                      'Rankings',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _search,
                  style: const TextStyle(color: Colors.white),
                  onSubmitted: (_) => _fetch(refresh: true),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search cricket tournaments',
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Select a tournament to view player statistics',
                    style: TextStyle(color: Colors.white70),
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
                      if (!_loading && cricket.isEmpty && _error == null)
                        const Text(
                          'No cricket tournaments found.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      for (final item in cricket)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            tileColor: const Color(0xFF1A2230),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            title: Text(
                              (item['name'] ?? 'Tournament').toString(),
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              (item['status'] is Map
                                      ? item['status']['label']
                                      : '')
                                  .toString(),
                              style: const TextStyle(color: Colors.white54),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: AppColors.mintGreen,
                            ),
                            onTap: () {
                              final id = int.tryParse(
                                item['id']?.toString() ?? '',
                              );
                              if (id != null) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        IntegratedTournamentStatsScreen(
                                          tournamentId: id,
                                          initialTournament: item,
                                        ),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      if (_loading)
                        const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.mintGreen,
                          ),
                        ),
                      if (!_loading && _page < _lastPage)
                        TextButton(
                          onPressed: () => _fetch(),
                          child: const Text('Load more tournaments'),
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
