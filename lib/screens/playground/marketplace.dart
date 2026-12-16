import '../../core/providers/api_state.dart';

typedef RowData = Map<String, dynamic>;
typedef Origin = ({double latitude, double longitude});

int? positiveId(Object? value) {
  final id = int.tryParse('$value');
  return id != null && id > 0 ? id : null;
}

String? label(Object? value) =>
    value is String &&
        value.trim().isNotEmpty &&
        value.trim().toLowerCase() != 'null'
    ? value.trim()
    : null;
RowData fields(Object? value) => value is RowData ? value : {};

int? activeRosterCount(RowData team) {
  final raw =
      fields(team['members'])['current_count'] ??
      fields(team['players'])['current'];
  final count = int.tryParse('$raw');
  return count != null && count >= 0 ? count : null;
}

String apiError(RowData response, String fallback) {
  if (response['error'] != null || response['errors'] is Map) {
    return responseError(response, fallback);
  }
  if (response['success'] == true) return fallback;
  return label(response['message']) ??
      switch (response['httpStatus']) {
        403 => 'You do not have permission for this action.',
        404 => 'No longer available. Refresh to check.',
        _ => fallback,
      };
}

List<RowData> rows(Object? data) {
  if (data is! List) {
    throw const FormatException('Invalid list response. Please retry.');
  }
  return data.whereType<RowData>().toList();
}

class Sport {
  Sport(this.id, this.name, this.roles);
  final int id;
  final String name;
  final Map<int, String> roles;

  static Map<int, String> names(List<RowData> list) => {
    for (final row in list)
      if (row['is_active'] != false && row['is_active'] != 0)
        if (positiveId(row['id']) case final int id)
          if (label(row['name']) case final String name) id: name,
  };

  static List<Sport> parse(Object? data) {
    final sports = <int, Sport>{};
    for (final row in rows(data)) {
      final id = positiveId(row['id']);
      final name = label(row['name']);
      if (id == null ||
          name == null ||
          row['is_active'] == false ||
          row['is_active'] == 0) {
        continue;
      }
      final roles = row['player_roles'];
      sports[id] = Sport(id, name, roles is List ? names(rows(roles)) : {});
    }
    return sports.values.toList();
  }
}

int? profileUserId(RowData auth) => positiveId(
  fields(auth['user'])['id'] ??
      auth['user_id'] ??
      fields(auth['profile'])['user_id'] ??
      auth['id'],
);

bool canInvite(RowData team, int sport, int? user) {
  final permissions = fields(team['permissions']);
  final captain = fields(team['captain']);
  final owner = positiveId(
    team['captain_user_id'] ??
        captain['user_id'] ??
        fields(captain['user'])['id'] ??
        captain['id'] ??
        team['captain_id'],
  );
  final sportId = positiveId(team['sport_id'] ?? fields(team['sport'])['id']);
  final role = label(team['my_role'] ?? fields(team['membership'])['role']);
  final allowed =
      permissions['can_invite_players'] ??
      permissions['can_invite'] ??
      team['can_invite'];
  if (sportId != null && sportId != sport ||
      owner != null && owner != user ||
      role != null && role.toUpperCase() != 'CAPTAIN' ||
      team['is_captain'] == false ||
      team['is_captain'] == 0 ||
      allowed == false ||
      allowed == 0) {
    return false;
  }
  return (owner != null && owner == user) ||
      team['is_captain'] == true ||
      role?.toUpperCase() == 'CAPTAIN' ||
      allowed == true;
}

typedef BrowseFilters = ({String city, Origin? origin, double? radius});
const noFilters = (city: '', origin: null, radius: null);
