import 'package:flutter/foundation.dart';

typedef Envelope = Map<String, dynamic>;

String? cleanText(dynamic value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty || text.toLowerCase() == 'null' ? null : text;
}

String responseError(dynamic response, String fallback) {
  if (response is! Map) return fallback;
  if (response['error'] != null) {
    return cleanText(response['error'].toString()) ?? fallback;
  }
  final errors = response['errors'];
  if (errors is Map) {
    for (final entry in errors.values) {
      for (final value in entry is List ? entry : [entry]) {
        final text = cleanText(value);
        if (text != null) return text;
      }
    }
  }
  return cleanText(response['message']) ?? fallback;
}

/// Multiple independent requests can overlap on one screen. Only the newest
/// request publishes shared messages. Each operation keeps its own result.
abstract class ApiState extends ChangeNotifier {
  int _active = 0, _sequence = 0;
  bool _isLoading = false, _closed = false;
  bool get isLoading => _isLoading;
  String? _errorMessage, _successMessage;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  void clearMessages() {
    _errorMessage = _successMessage = null;
    emit();
  }

  void emit() {
    if (!_closed) notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    emit();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }

  Future<T> request<T>(
    Future<dynamic> Function() send,
    T Function(Envelope) parse, {
    String fallback = 'Request failed. Please retry.',
    bool sensitive = false,
    String Function(dynamic, String) errorFor = responseError,
  }) async {
    final seq = ++_sequence;
    _active++;
    _errorMessage = _successMessage = null;
    _setLoading(true);
    try {
      final response = await send();
      if (response is Map && response['error'] != null) {
        throw FormatException(responseError(response, fallback));
      }
      if (response is Envelope && response['success'] == true) {
        final result = parse(response);
        if (seq == _sequence && !sensitive) {
          _successMessage = cleanText(response['message']);
        }
        return result;
      }
      throw FormatException(errorFor(response, fallback));
    } catch (e) {
      final message = e is FormatException
          ? cleanText(e.message) ?? fallback
          : 'An unexpected error occurred. Please retry.';
      if (seq == _sequence && !sensitive) _errorMessage = message;
      throw FormatException(message);
    } finally {
      _setLoading(--_active > 0);
    }
  }
}

/// Each route/filter owns an independent cursor, including refresh races.
class ApiPage<T> {
  ApiPage(this._notify, this._send, this._parse, this._key);
  final VoidCallback _notify;
  final Future<Envelope> Function(int) _send;
  final T? Function(Envelope) _parse;
  final Object? Function(T) _key;
  final _items = <T>[];
  List<T> get items => List.unmodifiable(_items);
  int _token = 0, _page = 0, _lastPage = 1;
  int get currentPage => _page;
  int get lastPage => _lastPage;
  bool _loading = false, _loaded = false;
  bool get loading => _loading;
  bool get loaded => _loaded;
  bool get isLoading => _loading && _page == 0;
  bool get isFetchingMore => _loading && _page > 0;
  bool get hasMore => _page < _lastPage;
  int? _total;
  int? get total => _total;
  Map<String, int> _counts = {};
  Map<String, int> get counts => Map.unmodifiable(_counts);
  String? _error;
  String? get error => _error;
  int? _number(dynamic n) => int.tryParse('$n');
  void reset() {
    _token++;
    _page = 0;
    _lastPage = 1;
    _total = null;
    _loading = _loaded = false;
    _error = null;
    _items.clear();
    _counts = {};
  }

  Future<void> fetch({bool isRefresh = false}) async {
    if (isRefresh) reset();
    if (_loading || !hasMore) return;
    final token = ++_token;
    _loading = true;
    _error = null;
    _notify();
    try {
      final data = await _send(_page + 1);
      if (token != _token) return;
      final list = data['data'];
      final page = _number(data['current_page']) ?? _page + 1;
      if (list is! List || page != _page + 1) {
        throw const FormatException('Records unavailable. Please retry.');
      }
      final seen = _items.map(_key).toSet();
      final parsed = <T>[];
      var valid = false;
      for (final entry in list.whereType<Envelope>()) {
        try {
          final item = _parse(entry);
          if (item == null) continue;
          valid = true;
          final key = _key(item);
          if (key == null || seen.add(key)) parsed.add(item);
        } on FormatException {
          continue;
        }
      }
      if (list.isNotEmpty && !valid) {
        throw const FormatException('Records unavailable. Please retry.');
      }
      _items.addAll(parsed);
      _total = _number(data['total']) ?? _total;
      _page = page;
      _lastPage =
          _number(data['last_page']) ??
          (cleanText(data['next_page_url']) != null ||
                  list.isNotEmpty && (_total ?? 0) > _items.length
              ? page + 1
              : page);
      final counts = data['counts'];
      if (counts is Map) {
        _counts = {
          for (final e in counts.entries)
            if (_number(e.value) != null) e.key.toString(): _number(e.value)!,
        };
      }
    } catch (e) {
      if (token == _token) {
        _error = e is FormatException
            ? e.message
            : 'Could not load records. Please retry.';
      }
    } finally {
      if (token == _token) {
        _loading = false;
        _loaded = true;
        _notify();
      }
    }
  }
}
