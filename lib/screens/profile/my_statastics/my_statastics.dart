import 'package:flutter/material.dart';
import '../../../core/apiServices/user_api.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_back_button.dart';

/// Authenticated player's own profile statistics, separate from tournament boards.
class MyStatastcs extends StatefulWidget {
  const MyStatastcs({super.key, this.onNewSport});
  final VoidCallback? onNewSport;
  @override
  State<MyStatastcs> createState() => _MyStatastcsState();
}

class _MyStatastcsState extends State<MyStatastcs> {
  Map<String, dynamic> _data = {};
  String? _selectedSport;
  bool _loading = true;
  String? _error;
  int _request = 0;
  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Map<String, dynamic> _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : {};
  String _text(dynamic value, [String fallback = '—']) =>
      value == null || value.toString().isEmpty ? fallback : value.toString();
  Future<void> _fetch({String? sport}) async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = _map(
        await UserApis().getOwnPlayerStatistics(sport: sport),
      );
      if (!mounted || request != _request) return;
      if (response['success'] != true || response['data'] is! Map) {
        setState(() {
          _loading = false;
          _error = _text(
            response['message'] ?? response['error'],
            'Statistics unavailable.',
          );
        });
        return;
      }
      final data = _map(response['data']);
      final active = data['active_sport'];
      setState(() {
        _data = data;
        _selectedSport = active is Map
            ? _text(active['code'] ?? active['name'], '')
            : _text(active, sport ?? '');
        _loading = false;
      });
    } catch (_) {
      if (mounted && request == _request) {
        setState(() {
          _loading = false;
          _error = 'Statistics unavailable.';
        });
      }
    }
  }

  Widget _tile(String label, dynamic value) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFF181F29),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.white12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _text(value),
          style: const TextStyle(
            color: AppColors.amberAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    ),
  );
  Widget _section(
    String title,
    Color color,
    Map<String, dynamic> data,
    List<(String, String)> fields,
  ) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF151D27),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: color.withValues(alpha: 0.4)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: color,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final field in fields)
              SizedBox(width: 140, child: _tile(field.$2, data[field.$1])),
          ],
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    final sports = _data['sports'] is List ? _data['sports'] as List : [];
    final summary = _map(_data['summary']);
    final batting = _map(_data['batting']);
    final bowling = _map(_data['bowling']);
    final availability = _map(_data['data_availability']);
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
                    const Expanded(
                      child: Text(
                        'My Statistics',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (widget.onNewSport != null)
                      TextButton(
                        onPressed: widget.onNewSport,
                        child: const Text('New Sport'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _fetch(sport: _selectedSport),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    children: [
                      if (sports.isNotEmpty)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final raw in sports)
                                Builder(
                                  builder: (context) {
                                    final sport = _map(raw);
                                    final code = _text(
                                      sport['code'] ?? sport['name'],
                                      '',
                                    );
                                    final selected =
                                        code.toLowerCase() ==
                                        _selectedSport?.toLowerCase();
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        label: Text(_text(sport['name'], code)),
                                        selected: selected,
                                        selectedColor: AppColors.mintGreen,
                                        backgroundColor: const Color(
                                          0xFF1A2230,
                                        ),
                                        labelStyle: TextStyle(
                                          color: selected
                                              ? Colors.black
                                              : Colors.white,
                                        ),
                                        onSelected: (_) => _fetch(sport: code),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 18),
                      if (_loading && _data.isEmpty)
                        const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.mintGreen,
                          ),
                        ),
                      if (_error != null)
                        Text(
                          _error!,
                          style: const TextStyle(color: Colors.orangeAccent),
                        ),
                      if (availability['status'] != null &&
                          availability['status'] != 'COMPLETE')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            _text(
                              availability['message'],
                              'Recorded statistics may be incomplete.',
                            ),
                            style: const TextStyle(color: Colors.orangeAccent),
                          ),
                        ),
                      if (_data.isNotEmpty) ...[
                        Row(
                          children: [
                            Expanded(
                              child: _tile(
                                'Matches',
                                summary['matches'] ?? summary['matches_played'],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: _tile('Runs', summary['runs'])),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _tile('Wickets', summary['wickets']),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _section(
                          'Batting',
                          const Color(0xFFE958B8),
                          batting,
                          const [
                            ('runs', 'Runs'),
                            ('fours', 'Fours'),
                            ('sixes', 'Sixes'),
                            ('highest_score', 'Highest score'),
                            ('strike_rate', 'Strike rate'),
                            ('average', 'Average'),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _section(
                          'Bowling',
                          const Color(0xFF4FB8F0),
                          bowling,
                          const [
                            ('wickets', 'Wickets'),
                            ('overs', 'Overs'),
                            ('economy', 'Economy'),
                            ('best_figures', 'Best figures'),
                            ('maidens', 'Maidens'),
                            ('dot_balls', 'Dot balls'),
                          ],
                        ),
                      ],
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
