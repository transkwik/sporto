import 'package:sporto/models/team_player_info.dart';

/// In-memory store for volleyball teams created in demo mode.
/// Starts empty so tapping "Register Tournament" opens
/// [VolleyballRegisterNewTeamScreen] when no teams are available yet.
class VolleyballTeamStore {
  VolleyballTeamStore._();

  static final List<Map<String, dynamic>> teams = [];

  static Map<String, dynamic> saveTeam({
    int? existingTeamId,
    required String teamName,
    required List<TeamPlayerInfo> players,
  }) {
    final captain = players.isNotEmpty
        ? players.firstWhere((p) => p.isCaptain, orElse: () => players.first)
        : null;

    if (existingTeamId != null) {
      final index = teams.indexWhere((t) => t['id'] == existingTeamId);
      if (index != -1) {
        final updatedRoster = List<Map<String, dynamic>>.generate(
          players.length,
          (i) => {
            'team_player_id': (existingTeamId * 100) + i + 1,
            'player_name': players[i].name,
            'phone': players[i].phone,
            'role': players[i].isCaptain ? 'Captain' : 'Player',
            'is_captain': players[i].isCaptain,
            'profile': {
              'full_name': players[i].name,
              'profile_picture_url': null,
            },
          },
        );
        final updated = <String, dynamic>{
          ...teams[index],
          'name': teamName,
          'team_name': teamName,
          'captain_name': captain?.name ?? 'Captain',
          'total_players': players.length,
          'updated_at': 'Just now',
          'roster': updatedRoster,
        };
        teams[index] = updated;
        return updated;
      }
    }

    return addTeam(teamName, players);
  }

  static Map<String, dynamic> addTeam(
    String teamName,
    List<TeamPlayerInfo> players,
  ) {
    final newId = teams.isEmpty
        ? 1
        : (teams
                .map((t) => (t['id'] as int?) ?? 0)
                .reduce((a, b) => a > b ? a : b) +
            1);

    final captain = players.isNotEmpty
        ? players.firstWhere((p) => p.isCaptain, orElse: () => players.first)
        : null;

    final createdRoster = List<Map<String, dynamic>>.generate(
      players.length,
      (index) => {
        'team_player_id': (newId * 100) + index + 1,
        'player_name': players[index].name,
        'phone': players[index].phone,
        'role': players[index].isCaptain ? 'Captain' : 'Player',
        'is_captain': players[index].isCaptain,
        'profile': {
          'full_name': players[index].name,
          'profile_picture_url': null,
        },
      },
    );

    final team = <String, dynamic>{
      'id': newId,
      'name': teamName,
      'team_name': teamName,
      'captain_name': captain?.name ?? 'Captain',
      'total_players': players.length,
      'tournaments_played': 0,
      'updated_at': 'Just now',
      'logo': null,
      'roster': createdRoster,
    };

    teams.add(team);
    return team;
  }

  static void removeTeam(dynamic teamId) {
    teams.removeWhere((t) => t['id'] == teamId);
  }

  static void updatePlayer({
    required dynamic teamId,
    required int teamPlayerId,
    required String name,
    required String phone,
  }) {
    final teamIndex = teams.indexWhere((t) => t['id'] == teamId);
    if (teamIndex == -1) return;

    final roster = (teams[teamIndex]['roster'] as List<dynamic>?)
        ?.cast<Map<String, dynamic>>();
    if (roster == null) return;

    final playerIndex =
        roster.indexWhere((p) => p['team_player_id'] == teamPlayerId);
    if (playerIndex == -1) return;

    final current = roster[playerIndex];
    final currentProfile = current['profile'] is Map
        ? Map<String, dynamic>.from(current['profile'] as Map)
        : <String, dynamic>{};

    roster[playerIndex] = {
      ...current,
      'player_name': name,
      'phone': phone,
      'profile': {
        ...currentProfile,
        'full_name': name,
      },
    };

    if (current['is_captain'] == true) {
      teams[teamIndex]['captain_name'] = name;
    }
    teams[teamIndex]['updated_at'] = 'Just now';
  }
}

/// Dummy volleyball catalog for the Volleyball hub tabs.
/// Replace with API models when the volleyball endpoints are ready.
class VolleyballTournamentItem {
  const VolleyballTournamentItem({
    required this.id,
    required this.title,
    required this.city,
    required this.distanceKm,
    required this.startLabel,
    required this.prizeLabel,
    required this.registeredTeams,
    required this.maxTeams,
    required this.registrationEndsLabel,
  });

  final String id;
  final String title;
  final String city;
  final String distanceKm;
  final String startLabel;
  final String prizeLabel;
  final int registeredTeams;
  final int maxTeams;
  final String registrationEndsLabel;

  String get initials {
    final words = title.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final t = title.trim();
    return t.isEmpty ? 'VB' : t.substring(0, t.length >= 2 ? 2 : 1).toUpperCase();
  }

  double get fillRatio =>
      maxTeams <= 0 ? 0 : (registeredTeams / maxTeams).clamp(0.0, 1.0);
}

class VolleyballMatchItem {
  const VolleyballMatchItem({
    required this.id,
    required this.tournamentTitle,
    required this.roundLabel,
    required this.teamA,
    required this.teamB,
    required this.venue,
    this.scoreA = '',
    this.scoreB = '',
    this.setLabel = '',
    this.timeLabel = '',
    this.matchCode = 'SV-10200',
    this.setsWonA = 3,
    this.setsWonB = 0,
    this.currentSetScoreA = 1,
    this.currentSetScoreB = 1,
    this.targetSetPoints = 25,
    this.servingTeamB = true,
    this.refereeName = 'Ramesh Goud',
    this.setScores = const ['25-21', '25-20', '1-0', '0-0', '0-0', '0-0'],
    this.completedSetsCount = 2,
    this.statusNote = 'Set 3 · Live Rally',
  });

  final String id;
  final String tournamentTitle;
  final String roundLabel;
  final String teamA;
  final String teamB;
  final String venue;
  final String scoreA;
  final String scoreB;
  final String setLabel;
  final String timeLabel;
  final String matchCode;
  final int setsWonA;
  final int setsWonB;
  final int currentSetScoreA;
  final int currentSetScoreB;
  final int targetSetPoints;
  final bool servingTeamB;
  final String refereeName;
  final List<String> setScores;
  final int completedSetsCount;
  final String statusNote;

  String get initials {
    final words = tournamentTitle.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return 'VB';
  }
}

/// Mutable in-memory catalog of volleyball tournaments so newly created
/// tournaments immediately appear in [VolleyballTournamentHub].
class VolleyballTournamentStore {
  VolleyballTournamentStore._();

  static final List<VolleyballTournamentItem> tournaments = [
    ...dummyVolleyballTournaments,
  ];

  static void addTournament(VolleyballTournamentItem item) {
    tournaments.insert(0, item);
  }
}

const dummyVolleyballTournaments = [
  VolleyballTournamentItem(
    id: 'vb-t-1',
    title: 'Hyderabad Smash Cup',
    city: 'Hyderabad',
    distanceKm: '4.5 km',
    startLabel: '06 July 2026',
    prizeLabel: '₹50,000',
    registeredTeams: 18,
    maxTeams: 24,
    registrationEndsLabel: '30 June 2026',
  ),
  VolleyballTournamentItem(
    id: 'vb-t-2',
    title: 'City Beach Open',
    city: 'Vizag',
    distanceKm: '12 km',
    startLabel: '12 July 2026',
    prizeLabel: '₹75,000',
    registeredTeams: 10,
    maxTeams: 16,
    registrationEndsLabel: '05 July 2026',
  ),
  VolleyballTournamentItem(
    id: 'vb-t-3',
    title: 'Deccan Spike League',
    city: 'Secunderabad',
    distanceKm: '6.2 km',
    startLabel: '20 July 2026',
    prizeLabel: '₹1,00,000',
    registeredTeams: 22,
    maxTeams: 24,
    registrationEndsLabel: '14 July 2026',
  ),
];

const dummyVolleyballLiveMatches = [
  VolleyballMatchItem(
    id: 'vb-l-1',
    matchCode: 'SV-10200',
    tournamentTitle: 'Beachside Volleyball Rally',
    roundLabel: 'Final',
    teamA: 'Hyderabad Hawks',
    teamB: 'Warangal Wolves',
    venue: 'Ground A',
    scoreA: '3',
    scoreB: '0',
    setLabel: 'Set 3',
    timeLabel: '10:30 AM',
    setsWonA: 3,
    setsWonB: 0,
    currentSetScoreA: 1,
    currentSetScoreB: 1,
    targetSetPoints: 25,
    servingTeamB: true,
    refereeName: 'Ramesh Goud',
    setScores: ['25-21', '25-20', '1-0', '0-0', '0-0', '0-0'],
    completedSetsCount: 2,
    statusNote: 'Set 3 · 25-21, 25-20',
  ),
  VolleyballMatchItem(
    id: 'vb-l-2',
    matchCode: 'SV-10201',
    tournamentTitle: 'Hyderabad Smash Cup',
    roundLabel: 'Semi Final',
    teamA: 'Ace Spikers',
    teamB: 'Net Warriors',
    venue: 'Gachibowli Indoor Stadium',
    scoreA: '2',
    scoreB: '1',
    setLabel: 'Set 4',
    timeLabel: '11:45 AM',
    setsWonA: 2,
    setsWonB: 1,
    currentSetScoreA: 15,
    currentSetScoreB: 12,
    targetSetPoints: 25,
    servingTeamB: false,
    refereeName: 'Suresh Reddy',
    setScores: ['25-19', '18-25', '25-22', '15-12', '0-0'],
    completedSetsCount: 3,
    statusNote: 'Set 4 · Ace Spikers lead 15-12',
  ),
];

const dummyVolleyballUpcomingMatches = [
  VolleyballMatchItem(
    id: 'vb-u-1',
    tournamentTitle: 'Beachside Volleyball Rally',
    roundLabel: 'Quarter Final',
    teamA: 'Karimnagar Kings',
    teamB: 'Nizamabad Ninjas',
    venue: 'Beach Court 2',
    timeLabel: '10:30 AM',
    refereeName: 'Suresh Reddy',
    statusNote: 'Starts in 1h 30m',
  ),
  VolleyballMatchItem(
    id: 'vb-u-2',
    tournamentTitle: 'Hyderabad Smash Cup',
    roundLabel: 'Group A',
    teamA: 'Falcon Volley',
    teamB: 'Metro Six',
    venue: 'LB Stadium Court 1',
    timeLabel: '06:00 PM',
    refereeName: 'Ramesh Goud',
    statusNote: 'Starts in 4h 15m',
  ),
  VolleyballMatchItem(
    id: 'vb-u-3',
    tournamentTitle: 'Deccan Spike League',
    roundLabel: 'Group C',
    teamA: 'Nizam Knights',
    teamB: 'Charminar VC',
    venue: 'Secunderabad Club',
    timeLabel: '05:15 PM',
    refereeName: 'Suresh Reddy',
    statusNote: 'Starts tomorrow',
  ),
];
