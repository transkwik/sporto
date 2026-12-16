class TeamInvitation {
  TeamInvitation({
    required this.id,
    required this.teamName,
    required this.captain,
    required this.sport,
    required this.logoUrl,
    required this.createdAt,
    this.rawJson,
  });

  final int id;
  final String teamName;
  final String captain;
  final String sport;
  final String? logoUrl;
  final String createdAt;
  final Map<String, dynamic>? rawJson;

  factory TeamInvitation.fromJson(Map<String, dynamic> json) {
    final team = json['team'] is Map<String, dynamic>
        ? json['team']
        : <String, dynamic>{};
    final invitedBy = json['invited_by_user'] is Map<String, dynamic>
        ? json['invited_by_user']
        : <String, dynamic>{};
    final sportObj = team['sport'] is Map<String, dynamic>
        ? team['sport']
        : <String, dynamic>{};
    final profile = invitedBy['profile'] is Map<String, dynamic>
        ? invitedBy['profile']
        : null;

    String? text(dynamic v) =>
        v is String && v.trim().isNotEmpty && v.trim().toLowerCase() != 'null'
        ? v.trim()
        : null;
    final captainName =
        text(invitedBy['display_name']) ??
        text(invitedBy['name']) ??
        text(profile?['full_name']) ??
        'No data';

    return TeamInvitation(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      teamName: text(team['team_name']) ?? text(team['name']) ?? 'No data',
      captain: captainName.toString(),
      sport: text(sportObj['name']) ?? 'No data',
      logoUrl: text(team['team_logo_url']) ?? text(team['logo_url']),
      createdAt: (json['created_at'] ?? '').toString(),
      rawJson: json,
    );
  }
}
