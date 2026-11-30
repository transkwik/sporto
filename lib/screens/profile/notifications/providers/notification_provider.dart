import 'package:flutter/foundation.dart';

import '../../../../core/apiServices/user_api.dart';

class NotificationProvider extends ChangeNotifier {
  int _generation = 0;
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> get items => _items;

  int? _unreadCount;
  int? get unreadCount => _unreadCount;

  int _page = 0;
  int _lastPage = 1;
  bool _loading = false;
  bool get loading => _loading;
  bool get hasMore => _page < _lastPage;
  String? _error;
  String? get error => _error;

  void reset() {
    _generation++;
    _items = [];
    _unreadCount = null;
    _page = 0;
    _lastPage = 1;
    _error = null;
    _loading = false;
    notifyListeners();
  }

  Future<void> fetchUnreadCount() async {
    final generation = _generation;
    try {
      final response = await UserApis().getNotificationUnreadCount();
      if (generation != _generation) return;
      if (response is Map &&
          response['success'] == true &&
          response['data'] is Map) {
        _unreadCount = int.tryParse(
          (response['data'] as Map)['unread_count']?.toString() ?? '',
        );
        notifyListeners();
      }
    } catch (_) {
      // Keep the previous badge on a transient read failure.
    }
  }

  Future<void> fetch({bool refresh = false}) async {
    if (_loading || (!refresh && !hasMore)) return;
    _loading = true;
    if (refresh) _error = null;
    notifyListeners();
    final nextPage = refresh ? 1 : _page + 1;
    final generation = _generation;
    try {
      final response = await UserApis().getNotifications(page: nextPage);
      if (generation != _generation) return;
      if (response is! Map ||
          response['success'] != true ||
          response['data'] is! Map) {
        _error = response is Map
            ? (response['message'] ?? response['error'])?.toString()
            : 'Could not load notifications.';
        return;
      }
      final data = response['data'] as Map;
      final raw = data['items'];
      if (raw is! List) {
        _error = 'Unexpected notifications response.';
        return;
      }
      final parsed = [
        for (final e in raw)
          if (e is Map) Map<String, dynamic>.from(e),
      ];
      final meta = data['meta'];
      final metaMap = meta is Map ? meta : <String, dynamic>{};
      final merged = refresh ? <Map<String, dynamic>>[] : [..._items];
      final ids = merged.map((e) => e['id']?.toString()).toSet();
      for (final e in parsed) {
        if (ids.add(e['id']?.toString())) merged.add(e);
      }
      _items = merged;
      _page = int.tryParse(metaMap['page']?.toString() ?? '') ?? nextPage;
      _lastPage = int.tryParse(metaMap['last_page']?.toString() ?? '') ?? _page;
      _unreadCount =
          int.tryParse(data['unread_count']?.toString() ?? '') ?? _unreadCount;
      _error = null;
    } catch (_) {
      _error = 'Could not load notifications.';
    } finally {
      if (generation == _generation) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<String?> markRead(String id) async {
    final generation = _generation;
    try {
      final response = await UserApis().markNotificationRead(id);
      if (generation != _generation) return null;
      if (response is! Map ||
          response['success'] != true ||
          response['data'] is! Map) {
        return response is Map
            ? (response['message'] ?? response['error'])?.toString()
            : 'Could not mark notification as read.';
      }
      final updated = Map<String, dynamic>.from(response['data'] as Map);
      _items = [
        for (final item in _items)
          if (item['id']?.toString() == id) updated else item,
      ];
      notifyListeners();
      await fetchUnreadCount();
      return null;
    } catch (_) {
      return 'Could not mark notification as read.';
    }
  }
}
