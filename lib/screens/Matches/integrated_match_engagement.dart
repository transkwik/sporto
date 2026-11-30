import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : {};
List<Map<String, dynamic>> _rows(dynamic v) => v is List
    ? [
        for (final e in v)
          if (e is Map) Map<String, dynamic>.from(e),
      ]
    : [];
int _int(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;
String _text(dynamic v, [String fallback = '—']) =>
    v == null || v.toString().isEmpty ? fallback : v.toString();
const _card = Color(0xFF1A2230);
const _mint = Color(0xFF21C47E);

class IntegratedPredictionSheet extends StatefulWidget {
  const IntegratedPredictionSheet({super.key, required this.matchId});
  final int matchId;
  static Future<void> show(BuildContext context, int matchId) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF101822),
        builder: (_) => IntegratedPredictionSheet(matchId: matchId),
      );
  @override
  State<IntegratedPredictionSheet> createState() =>
      _IntegratedPredictionSheetState();
}

class _IntegratedPredictionSheetState extends State<IntegratedPredictionSheet> {
  List<Map<String, dynamic>> _questions = [];
  bool _loading = true;
  int? _submitting;
  String? _error;
  final Map<int, int> _selections = {};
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
      final response = _map(
        await UserApis().getMatchPredictions(widget.matchId),
      );
      if (!mounted) return;
      setState(() {
        _questions = response['success'] == true
            ? _rows(_map(response['data'])['items'])
            : [];
        _error = response['success'] == true
            ? null
            : _text(
                response['message'] ?? response['error'],
                'Predictions unavailable.',
              );
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Predictions unavailable.';
          _loading = false;
        });
      }
    }
  }

  String _uuid() {
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  Future<void> _submit(Map<String, dynamic> question) async {
    final id = _int(question['id']);
    final team = _selections[id];
    if (id == 0 || team == null || _submitting != null) return;
    final storage = GetStorage();
    final storageKey = 'prediction_submission_${widget.matchId}_$id';
    final prior = _map(storage.read(storageKey));
    final key = prior['team_id'] == team
        ? prior['idempotency_key']?.toString() ?? _uuid()
        : _uuid();
    await storage.write(storageKey, {'team_id': team, 'idempotency_key': key});
    setState(() {
      _submitting = id;
      _error = null;
    });
    try {
      final response = _map(
        await UserApis().submitMatchPrediction(
          widget.matchId,
          id,
          teamId: team,
          idempotencyKey: key,
        ),
      );
      if (!mounted) return;
      if (response['success'] == true) {
        await storage.remove(storageKey);
        await _fetch();
      } else {
        final message = _text(
          response['message'] ?? response['error'],
          'Could not submit prediction.',
        );
        await _fetch();
        if (mounted) setState(() => _error = message);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not submit prediction. Retry the same choice.',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = null);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.68,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Predictor',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
            const Text(
              'Configured match questions · non-monetary points',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.orangeAccent)),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetch,
                child: ListView(
                  children: [
                    if (_loading)
                      const Center(
                        child: CircularProgressIndicator(color: _mint),
                      ),
                    if (!_loading && _questions.isEmpty && _error == null)
                      const Text(
                        'No prediction questions are configured for this match.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    for (final question in _questions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _card,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _text(
                                  question['title'],
                                  _text(question['type']),
                                ),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${_text(question['status'])}${question['points'] == null ? '' : ' · ${question['points']} points'}',
                                style: const TextStyle(
                                  color: _mint,
                                  fontSize: 12,
                                ),
                              ),
                              if (question['my_submission'] is Map) ...[
                                const SizedBox(height: 10),
                                Text(
                                  'Your prediction: ${_text(_map(question['my_submission'])['result'])} · ${_text(_map(question['my_submission'])['points_earned'], '0')} points',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ] else if (question['available'] == true) ...[
                                const SizedBox(height: 12),
                                for (final option in _rows(question['options']))
                                  ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(
                                      _selections[_int(question['id'])] ==
                                              _int(option['team_id'])
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked,
                                      color: _mint,
                                    ),
                                    title: Text(
                                      _text(
                                        option['name'],
                                        'Team ${option['team_id']}',
                                      ),
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    onTap: () => setState(
                                      () => _selections[_int(question['id'])] =
                                          _int(option['team_id']),
                                    ),
                                  ),
                                FilledButton(
                                  onPressed:
                                      _selections[_int(question['id'])] ==
                                              null ||
                                          _submitting != null
                                      ? null
                                      : () => _submit(question),
                                  child: Text(
                                    _submitting == _int(question['id'])
                                        ? 'Submitting…'
                                        : 'Submit prediction',
                                  ),
                                ),
                              ] else ...[
                                const SizedBox(height: 8),
                                Text(
                                  _text(
                                    question['locked_reason'],
                                    'Unavailable now',
                                  ),
                                  style: const TextStyle(color: Colors.white54),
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
          ],
        ),
      ),
    ),
  );
}

class IntegratedPredictorLeaderboardScreen extends StatefulWidget {
  const IntegratedPredictorLeaderboardScreen({
    super.key,
    required this.matchId,
    required this.title,
  });
  final int matchId;
  final String title;
  @override
  State<IntegratedPredictorLeaderboardScreen> createState() =>
      _IntegratedPredictorLeaderboardScreenState();
}

class _IntegratedPredictorLeaderboardScreenState
    extends State<IntegratedPredictorLeaderboardScreen> {
  List<Map<String, dynamic>> _entries = [];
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
      final response = _map(
        await UserApis().getPredictorLeaderboard(widget.matchId, page: page),
      );
      if (!mounted) return;
      final data = _map(response['data']);
      if (response['success'] != true) {
        setState(
          () => _error = _text(
            response['message'] ?? response['error'],
            'Leaderboard unavailable.',
          ),
        );
      } else {
        setState(() {
          _entries = refresh
              ? _rows(data['entries'])
              : [..._entries, ..._rows(data['entries'])];
          final meta = _map(data['meta']);
          _page = _int(meta['page']) == 0 ? page : _int(meta['page']);
          _lastPage = _int(meta['last_page']) == 0
              ? _page
              : _int(meta['last_page']);
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Leaderboard unavailable.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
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
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.title,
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
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _fetch(refresh: true),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      'Predictor Leaderboard',
                      style: TextStyle(
                        color: AppColors.amberAccent,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Non-monetary points from settled predictions',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    const SizedBox(height: 18),
                    if (_error != null)
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.orangeAccent),
                      ),
                    if (!_loading && _entries.isEmpty && _error == null)
                      const Text(
                        'No settled predictions yet.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    for (final entry in _entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _card,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 42,
                                child: Text(
                                  '#${_text(entry['rank'])}',
                                  style: const TextStyle(
                                    color: AppColors.amberAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  _text(entry['name'], 'Player'),
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              Text(
                                '${_text(entry['points'], '0')} pts',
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
                      const Center(
                        child: CircularProgressIndicator(color: _mint),
                      ),
                    if (!_loading && _page < _lastPage)
                      TextButton(
                        onPressed: () => _fetch(),
                        child: const Text(
                          'View more',
                          style: TextStyle(color: _mint),
                        ),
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
