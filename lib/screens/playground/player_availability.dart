import 'marketplace.dart';

class PlayerAvailability {
  PlayerAvailability(this._read, this._write);
  final Future<RowData> Function() _read;
  final Future<RowData> Function(int, bool, bool, int?) _write;
  Map<int, Setting>? _confirmed;
  final _saving = <int>{};
  Set<int> _invalid = {};
  final _errors = <int, String>{};
  bool _loading = false;
  String? _loadError;

  bool get loading => _loading;
  String? get loadError => _loadError;
  bool get busy => _loading || _saving.isNotEmpty;
  bool saving(int id) => _saving.contains(id);
  Setting? value(int id) => _confirmed == null || _invalid.contains(id)
      ? null
      : _confirmed![id] ?? const Setting(false, null, null);
  String? error(int id) => _loadError ?? _errors[id];

  Future<void> refresh() async {
    if (busy) return;
    _loading = true;
    _loadError = null;
    try {
      final response = await _read();
      final data = response['data'];
      if (response['error'] != null ||
          response['success'] != true ||
          data is! List) {
        _loadError = apiError(response, 'Could not load availability.');
        return;
      }
      final settings = <int, Setting>{};
      final invalid = <int>{};
      for (final row in data) {
        if (row is! Map) continue;
        final id = positiveId(row['sport_id']);
        final available = row['is_available'];
        if (id == null) continue;
        if (available is! bool || settings.containsKey(id)) {
          invalid.add(id);
          continue;
        }
        settings[id] = Setting.from(row);
      }
      if (data.isNotEmpty && settings.isEmpty && invalid.isEmpty) {
        throw const FormatException();
      }
      _confirmed = settings;
      _invalid = invalid;
      _errors.clear();
      for (final id in invalid) {
        _errors[id] = 'Could not confirm availability for this sport.';
      }
    } on FormatException catch (e) {
      _loadError = e.message.isEmpty
          ? 'Could not load availability.'
          : e.message;
    } catch (_) {
      _loadError = 'Could not load availability.';
    } finally {
      _loading = false;
    }
  }

  Future<void> save(
    int id,
    bool available, {
    int? roleId,
    bool changeRole = false,
  }) async {
    if (id <= 0 ||
        _loading ||
        _confirmed == null ||
        _invalid.contains(id) ||
        _loadError != null ||
        (!changeRole && value(id)?.available == available) ||
        !_saving.add(id)) {
      return;
    }
    _errors.remove(id);
    try {
      final response = await _write(id, available, changeRole, roleId);
      final row = response['data'];
      if (row is! Map ||
          positiveId(row['sport_id']) != id ||
          row['is_available'] != available) {
        throw const FormatException();
      }
      _confirmed![id] = Setting.from(row);
    } on FormatException catch (e) {
      _errors[id] = e.message.isEmpty
          ? 'Could not confirm availability. Refresh to check.'
          : e.message;
    } catch (_) {
      _errors[id] = 'Could not confirm availability. Refresh to check.';
    } finally {
      _saving.remove(id);
    }
  }
}

class Setting {
  const Setting(this.available, this.roleId, this.roleName);
  final bool available;
  final int? roleId;
  final String? roleName;

  factory Setting.from(Map row) {
    final role = fields(row['player_role']);
    return Setting(
      row['is_available'] as bool,
      positiveId(role['id']),
      label(role['name']),
    );
  }
}
