
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/globalefunction/global_functions.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import 'package:sporto/models/team_player_info.dart';
import 'package:sporto/screens/team/widgets/add_player_sheet.dart';
import 'package:sporto/screens/team/widgets/team_card.dart';
import 'package:sporto/screens/tournament_volleyball/create_new_team_vollyboll/create_team_volleyball_screen.dart';
import 'package:sporto/screens/tournament_volleyball/create_new_team_vollyboll/register_tournament_vollyboll.dart';
import 'package:sporto/screens/tournament_volleyball/dummy_volleyball_data.dart';
import 'payment_method_vollyboll.dart';

// import '../../core/constants/app_colors.dart';
// import '../../core/widgets/glass_back_button.dart';
// import '../../core/globalefunction/global_functions.dart';
// import 'widgets/team_card.dart';

int requiredPlayersForTournamentvollybolla(Map<String, dynamic> tournament) {
  final List<dynamic> allRules = [
    ...List<dynamic>.from(tournament['game_rules'] ?? []),
    ...List<dynamic>.from(tournament['sport_rules'] ?? []),
  ];

  int requiredPlayers = 5;

  for (final dynamic rule in allRules) {
    if (rule is Map &&
        rule['key']?.toString().toLowerCase() ==
            'minimum_players_per_team') {
      final overrideVal = rule['override_value']?.toString();
      final defaultVal = rule['default_value']?.toString();

      if (overrideVal != null &&
          overrideVal.trim().isNotEmpty &&
          overrideVal != '0' &&
          overrideVal != '0.0') {
        requiredPlayers = double.tryParse(overrideVal)?.toInt() ?? 5;
        break;
      } else if (defaultVal != null &&
          defaultVal.trim().isNotEmpty &&
          defaultVal != '0' &&
          defaultVal != '0.0') {
        requiredPlayers = double.tryParse(defaultVal)?.toInt() ?? 5;
        break;
      }
    }
  }

  if (requiredPlayers == 0) requiredPlayers = 5;

  return requiredPlayers;
}

// ============================================================
// VOLLEYBALL TEAM SELECTED SCREEN
// API integrations are commented/removed.
// This screen currently uses local dummy data.
// ============================================================

class VolleyballTeamSelectedScreen extends StatefulWidget {
  final Map<String, dynamic> tournament;

  const VolleyballTeamSelectedScreen({
    super.key,
    required this.tournament,
  });

  @override
  State<VolleyballTeamSelectedScreen> createState() =>
      _VolleyballTeamSelectedScreenState();
}

class _VolleyballTeamSelectedScreenState
    extends State<VolleyballTeamSelectedScreen> {
  int _selectedIndex = 0;

  Set<int> _selectedPlayerIds = {};

  Map<String, dynamic>? _selectedTeamDetails;

  bool _isFetchingTeam = false;

  // ------------------------------------------------------------
  // DUMMY DATA
  // ------------------------------------------------------------

  List<Map<String, dynamic>> get _teams => VolleyballTeamStore.teams;

  late List<Map<String, dynamic>> _dummyPlayers;

  @override
  void initState() {
    super.initState();

    final required = requiredPlayersForTournamentvollybolla(widget.tournament);

    _dummyPlayers = List.generate(
      required + 2,
      (index) => {
        'team_player_id': index + 1,
        'player_name': [
          'Rahul Sharma',
          'Amit Patel',
          'Rohit Verma',
          'Karan Singh',
          'Vikas Kumar',
          'Arjun Mehta',
          'Sahil Jain',
        ][index % 7],
        'role': index == 0 ? 'Captain' : 'Player',
        'is_captain': index == 0,
        'profile': {
          'full_name': [
            'Rahul Sharma',
            'Amit Patel',
            'Rohit Verma',
            'Karan Singh',
            'Vikas Kumar',
            'Arjun Mehta',
            'Sahil Jain',
          ][index % 7],
          'profile_picture_url': null,
        },
      },
    );

    if (_teams.isNotEmpty) {
      final initialRoster = (_teams.first['roster'] as List<dynamic>?)
              ?.cast<Map<String, dynamic>>() ??
          _dummyPlayers;
      _selectedTeamDetails = {'roster': initialRoster};
      _selectedPlayerIds = {
        for (int i = 0; i < required && i < initialRoster.length; i++)
          initialRoster[i]['team_player_id'] as int,
      };
    }
  }

  // ------------------------------------------------------------
  // DUMMY TEAM DETAILS
  // Previously: UserApis().getMyTeamDetails(teamId)
  // API integration commented out.
  // ------------------------------------------------------------

  Future<void> _fetchTeamDetails(dynamic teamId) async {
    if (!mounted) return;

    setState(() {
      _isFetchingTeam = true;
      _selectedTeamDetails = null;
      _selectedPlayerIds.clear();
    });

    await Future.delayed(const Duration(milliseconds: 300));

    // API INTEGRATION COMMENTED:
    // final res = await UserApis().getMyTeamDetails(teamId);
    // if (res != null && res['success'] == true) {
    //   _selectedTeamDetails = res['data'];
    // }

    if (!mounted) return;

    final matchedTeam = _teams.cast<Map<String, dynamic>?>().firstWhere(
          (t) => t?['id'] == teamId,
          orElse: () => null,
        );
    final roster = (matchedTeam?['roster'] as List<dynamic>?)
            ?.cast<Map<String, dynamic>>() ??
        _dummyPlayers;

    setState(() {
      _selectedTeamDetails = {
        'roster': roster,
      };

      final required = requiredPlayersForTournamentvollybolla(widget.tournament);

      _selectedPlayerIds = {
        for (int i = 0; i < required && i < roster.length; i++)
          roster[i]['team_player_id'] as int,
      };

      _isFetchingTeam = false;
    });
  }

  // ------------------------------------------------------------
  // CREATE TEAM - VOLLEYBALL FLOW
  // Navigates through:
  // VolleyballRegisterNewTeamScreen -> VolleyballCreateTeamScreen
  // -> VolleyballTeamCreatedScreen
  // ------------------------------------------------------------

  void _openCreateTeamVolleyball() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballRegisterNewTeamScreen(
          tournament: widget.tournament,
          maxPlayers: requiredPlayersForTournamentvollybolla(widget.tournament),
          onTeamCreated: _handleVolleyballTeamCreated,
        ),
      ),
    );
  }

  void _handleVolleyballTeamCreated(
    String teamName,
    List<TeamPlayerInfo> players,
  ) {
    if (!mounted || _teams.isEmpty) return;

    final latestTeam = _teams.last;
    final createdRoster = (latestTeam['roster'] as List<dynamic>?)
            ?.cast<Map<String, dynamic>>() ??
        _dummyPlayers;

    setState(() {
      _selectedIndex = _teams.length - 1;
      _selectedTeamDetails = {'roster': createdRoster};
      final required = requiredPlayersForTournamentvollybolla(widget.tournament);
      _selectedPlayerIds = {
        for (int i = 0; i < required && i < createdRoster.length; i++)
          createdRoster[i]['team_player_id'] as int,
      };
    });
  }

  // ------------------------------------------------------------
  // ADD PLAYERS - DUMMY
  // Previously navigated to AddPlayersScreen.
  // ------------------------------------------------------------

  void _openAddPlayers(Map<String, dynamic> team) {
    final index = _teams.indexWhere((e) => e['id'] == team['id']);
    if (index == -1) return;

    final rawRoster = (team['roster'] as List<dynamic>?) ?? [];
    final existingPlayers = rawRoster.map((p) {
      final map = p as Map<String, dynamic>;
      final profile = map['profile'] as Map<String, dynamic>?;
      return TeamPlayerInfo(
        name: profile?['full_name']?.toString() ??
            map['player_name']?.toString() ??
            'Player',
        phone: map['phone']?.toString() ?? '9876543210',
        isCaptain: map['is_captain'] == true,
      );
    }).toList();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballCreateTeamScreen(
          initialTeamName:
              team['team_name']?.toString() ?? team['name']?.toString() ?? '',
          initialPlayers: existingPlayers,
          existingTeamId: team['id'] as int?,
          maxPlayers: requiredPlayersForTournamentvollybolla(widget.tournament),
          tournament: widget.tournament,
          popCountOnDone: 1,
          onTeamCreated: (teamName, players) {
            if (!mounted) return;
            final updatedIndex =
                _teams.indexWhere((e) => e['id'] == team['id']);
            if (updatedIndex == -1) return;
            final updatedRoster = (_teams[updatedIndex]['roster']
                    as List<dynamic>?)
                ?.cast<Map<String, dynamic>>() ??
                _dummyPlayers;
            final required =
                requiredPlayersForTournamentvollybolla(widget.tournament);
            setState(() {
              _selectedIndex = updatedIndex;
              _selectedTeamDetails = {'roster': updatedRoster};
              _selectedPlayerIds = {
                for (int i = 0;
                    i < required && i < updatedRoster.length;
                    i++)
                  updatedRoster[i]['team_player_id'] as int,
              };
            });
          },
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // DELETE TEAM - LOCAL
  // ------------------------------------------------------------

  void _handleDelete(Map<String, dynamic> team) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.authBackgroundBottom,
        title: Text(
          'Delete Team',
          style: GoogleFonts.quicksand(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this team?',
          style: GoogleFonts.quicksand(color: Colors.white70),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.quicksand(color: Colors.white54),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);

              setState(() {
                VolleyballTeamStore.removeTeam(team['id']);

                if (_teams.isEmpty) {
                  _selectedIndex = 0;
                  _selectedTeamDetails = null;
                  _selectedPlayerIds.clear();
                } else {
                  _selectedIndex = 0;
                }
              });

              if (_teams.isNotEmpty) {
                _fetchTeamDetails(_teams.first['id']);
              }

              MCP.showMessage(
                context,
                'Team deleted successfully.',
                backgroundColor: Colors.green.shade600,
                icon: Icons.check_circle_rounded,
              );

              // API INTEGRATION COMMENTED:
              // provider.deleteTeam(team['id']);
            },
            child: Text(
              'Delete',
              style: GoogleFonts.quicksand(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // EDIT TEAM & EDIT PLAYER
  // ------------------------------------------------------------

  void _handleEdit(Map<String, dynamic> team) {
    final index = _teams.indexWhere((e) => e['id'] == team['id']);
    if (index == -1) return;

    final rawRoster = (team['roster'] as List<dynamic>?) ?? [];
    final existingPlayers = rawRoster.map((p) {
      final map = p as Map<String, dynamic>;
      final profile = map['profile'] as Map<String, dynamic>?;
      return TeamPlayerInfo(
        name: profile?['full_name']?.toString() ??
            map['player_name']?.toString() ??
            'Player',
        phone: map['phone']?.toString() ?? '9876543210',
        isCaptain: map['is_captain'] == true,
      );
    }).toList();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballCreateTeamScreen(
          initialTeamName:
              team['team_name']?.toString() ?? team['name']?.toString() ?? '',
          initialPlayers: existingPlayers,
          existingTeamId: team['id'] as int?,
          isEditMode: true,
          maxPlayers: requiredPlayersForTournamentvollybolla(widget.tournament),
          tournament: widget.tournament,
          onTeamCreated: (teamName, players) {
            if (!mounted) return;
            final updatedIndex =
                _teams.indexWhere((e) => e['id'] == team['id']);
            if (updatedIndex == -1) return;
            final updatedRoster = (_teams[updatedIndex]['roster']
                        as List<dynamic>?)
                    ?.cast<Map<String, dynamic>>() ??
                _dummyPlayers;
            final required =
                requiredPlayersForTournamentvollybolla(widget.tournament);
            setState(() {
              _selectedIndex = updatedIndex;
              _selectedTeamDetails = {'roster': updatedRoster};
              _selectedPlayerIds = {
                for (int i = 0; i < required && i < updatedRoster.length; i++)
                  updatedRoster[i]['team_player_id'] as int,
              };
            });
          },
        ),
      ),
    );
  }

  void _handleEditPlayer(
    Map<String, dynamic> team,
    Map<String, dynamic> player,
    int playerNumber,
  ) {
    final teamPlayerId = player['team_player_id'] as int?;
    if (teamPlayerId == null) return;

    final profile = player['profile'] as Map<String, dynamic>?;
    final currentName = profile?['full_name']?.toString() ??
        player['player_name']?.toString() ??
        '';
    final currentPhone = player['phone']?.toString() ?? '';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (_) => AddPlayerSheet(
        playerNumber: playerNumber,
        isEdit: true,
        initialName: currentName,
        initialPhone: currentPhone,
        onSend: (name, phone) {
          VolleyballTeamStore.updatePlayer(
            teamId: team['id'],
            teamPlayerId: teamPlayerId,
            name: name,
            phone: phone,
          );
          final updatedRoster =
              (team['roster'] as List<dynamic>?)?.cast<Map<String, dynamic>>();
          setState(() {
            if (updatedRoster != null) {
              _selectedTeamDetails = {'roster': updatedRoster};
            }
          });
          MCP.showMessage(
            context,
            'Player updated successfully!',
            backgroundColor: Colors.green.shade600,
            icon: Icons.check_circle_rounded,
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final requiredPlayers =
        requiredPlayersForTournamentvollybolla(widget.tournament);

    final teams = _teams;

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
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    GlassBackButton(
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Select Your Team',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: teams.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                        children: [
                          _CreateTeamButton(
                            onTap: _openCreateTeamVolleyball,
                          ),
                          const SizedBox(height: 40),
                          Text(
                            'No teams found.',
                            style: GoogleFonts.quicksand(
                              color: Colors.white54,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      )
                    : Builder(
                        builder: (context) {
                          final safeIndex =
                              _selectedIndex.clamp(0, teams.length - 1);

                          final selectedTeam = teams[safeIndex];

                          final selectedCount =
                              int.tryParse(
                                selectedTeam['total_players']?.toString() ??
                                    '0',
                              ) ??
                                  0;

                          final isComplete =
                              selectedCount >= requiredPlayers;

                          return ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              18,
                              20,
                              8,
                            ),
                            children: [
                              if (isComplete) ...[
                                _CreateTeamButton(
                                  onTap: _openCreateTeamVolleyball,
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'Select Squad',
                                  style: GoogleFonts.quicksand(
                                    color: AppColors.amberAccent,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ] else ...[
                                Text(
                                  'Select Team',
                                  style: GoogleFonts.quicksand(
                                    color: AppColors.amberAccent,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],

                              // TEAM LIST
                              ...teams.asMap().entries.map((entry) {
                                final i = entry.key;
                                final team = entry.value;

                                final count =
                                    int.tryParse(
                                      team['total_players']?.toString() ??
                                          '0',
                                    ) ??
                                        0;

                                final complete = count >= requiredPlayers;

                                return TeamCard(
                                  team: team,
                                  selected: safeIndex == i,
                                  isComplete: complete,
                                  requiredPlayers: requiredPlayers,
                                  onAddPlayers: () =>
                                      _openAddPlayers(team),
                                  onSelect: () {
                                    if (_selectedIndex != i) {
                                      setState(() {
                                        _selectedIndex = i;
                                      });

                                      _fetchTeamDetails(team['id']);
                                    }
                                  },
                                  onEdit: () => _handleEdit(team),
                                  onDelete: () => _handleDelete(team),
                                );
                              }),

                              if (isComplete) ...[
                                const SizedBox(height: 8),

                                // PLAYERS AVAILABLE HEADER
                                Row(
                                  children: [
                                    Text(
                                      'Players Available',
                                      style: GoogleFonts.quicksand(
                                        color: Colors.white70,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${_selectedPlayerIds.length}/$requiredPlayers',
                                      style: GoogleFonts.quicksand(
                                        color: AppColors.mintGreen,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                if (_isFetchingTeam)
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: CircularProgressIndicator(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  )
                                else if (_selectedTeamDetails == null)
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Text(
                                        'Failed to load team details.',
                                        style: TextStyle(
                                          color: Colors.white54,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  ...(_selectedTeamDetails!['roster']
                                          as List<dynamic>)
                                      .asMap()
                                      .entries
                                      .map((entry) {
                                    final playerIndex = entry.key;
                                    final player =
                                        entry.value as Map<String, dynamic>;

                                    final teamPlayerId =
                                        player['team_player_id'] as int?;

                                    if (teamPlayerId == null) {
                                      return const SizedBox.shrink();
                                    }

                                    final selected = _selectedPlayerIds
                                        .contains(teamPlayerId);

                                    final userProfile =
                                        player['profile'] ?? {};

                                    final name =
                                        userProfile['full_name']
                                                ?.toString() ??
                                            player['player_name']
                                                ?.toString() ??
                                            'Player';

                                    final isCaptain =
                                        player['is_captain'] == true;

                                    final roleStr =
                                        isCaptain ? 'Captain' : 'Player';

                                    return _SquadPlayerTile(
                                      name: name,
                                      role: roleStr,
                                      selected: selected,
                                      photoUrl: userProfile[
                                          'profile_picture_url'],
                                      onEdit: () => _handleEditPlayer(
                                        selectedTeam,
                                        player,
                                        playerIndex + 1,
                                      ),
                                      onTap: () {
                                        setState(() {
                                          if (selected) {
                                            _selectedPlayerIds.remove(
                                              teamPlayerId,
                                            );
                                          } else if (_selectedPlayerIds
                                                  .length <
                                              requiredPlayers) {
                                            _selectedPlayerIds.add(
                                              teamPlayerId,
                                            );
                                          } else {
                                            MCP.showMessage(
                                              context,
                                              'You can select only $requiredPlayers players.',
                                            );
                                          }
                                        });
                                      },
                                    );
                                  }),
                              ],
                            ],
                          );
                        },
                      ),
              ),

              // --------------------------------------------------
              // TEAM READY BUTTON
              // --------------------------------------------------

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: teams.isEmpty
                    ? const SizedBox.shrink()
                    : Builder(
                        builder: (context) {
                          final safeIndex =
                              _selectedIndex.clamp(0, teams.length - 1);

                          final team = teams[safeIndex];

                          final count =
                              int.tryParse(
                                team['total_players']?.toString() ?? '0',
                              ) ??
                                  0;

                          final isComplete = count >= requiredPlayers;

                          final label = isComplete
                              ? 'Team Ready'
                              : 'Add Team Players';

                          return GestureDetector(
                            onTap: () {
                              if (!isComplete ||
                                  _selectedPlayerIds.length !=
                                      requiredPlayers) {
                                if (isComplete) {
                                  MCP.showMessage(
                                    context,
                                    'Please select exactly $requiredPlayers players.',
                                  );
                                } else {
                                  _openAddPlayers(team);
                                }
                                return;
                              }

                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => VolleyballPaymentMethodScreen(
                                    tournament: widget.tournament,
                                    team: team,
                                    selectedPlayerIds:
                                        _selectedPlayerIds.toList(),
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              height: 54,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: AppColors.bannerGradient,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFF7A1E)
                                        .withValues(alpha: 0.45),
                                    blurRadius: 22,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    label,
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// CREATE TEAM BUTTON
// ============================================================

class _CreateTeamButton extends StatelessWidget {
  const _CreateTeamButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.mintGreen.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.mintGreen.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.add_rounded,
              color: AppColors.mintGreen,
              size: 19,
            ),
            const SizedBox(width: 6),
            Text(
              'Create new team',
              style: GoogleFonts.quicksand(
                color: AppColors.mintGreen,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// SQUAD PLAYER TILE
// ============================================================

class _SquadPlayerTile extends StatelessWidget {
  const _SquadPlayerTile({
    required this.name,
    required this.role,
    required this.selected,
    required this.onTap,
    this.onEdit,
    this.photoUrl,
  });

  final String name;
  final String role;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.glassBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF2A241C),
              borderRadius: BorderRadius.circular(12),
              image: photoUrl != null &&
                      photoUrl!.trim().isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(photoUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: photoUrl == null || photoUrl!.trim().isEmpty
                ? const Icon(
                    Icons.person_rounded,
                    color: Colors.white54,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  role,
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (onEdit != null) ...[
            GestureDetector(
              onTap: onEdit,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: const Icon(
                  Icons.edit_outlined,
                  color: Colors.white70,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: selected
                    ? null
                    : Border.all(
                        color: AppColors.glassBorderStrong,
                      ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    selected ? 'Selected' : 'Select',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
