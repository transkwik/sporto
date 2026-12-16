import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_back_button.dart';
import '../../playground/marketplace.dart' show Sport;
import '../../team/create_team_screen.dart';
import '../../team/widgets/add_player_sheet.dart';
import 'team_history_screen.dart';
import 'widgets/my_team_card.dart';
import '../widgets/profile_sport_chips.dart';
import 'package:provider/provider.dart';
import '../../home/providers/home_provider.dart';

/// Profile → My Teams: sport filter, complete squads, and action-required teams.
class MyTeamsScreen extends StatefulWidget {
  const MyTeamsScreen({super.key});

  @override
  State<MyTeamsScreen> createState() => _MyTeamsScreenState();
}

class _MyTeamsScreenState extends State<MyTeamsScreen> {
  int _selectedSport = 0;
  List<(IconData, String)> get _filters => [
    (Icons.all_inclusive_rounded, 'All'),
    for (final sport in Sport.parse(context.read<HomeProvider>().sportsList))
      (
        switch (sport.name.toLowerCase()) {
          'cricket' => Icons.sports_cricket_rounded,
          'football' => Icons.sports_soccer_rounded,
          'badminton' => Icons.sports_tennis_rounded,
          _ => Icons.sports_rounded,
        },
        sport.name,
      ),
  ];
  String get _sportLabel {
    final filters = _filters;
    return _selectedSport < filters.length ? filters[_selectedSport].$2 : 'All';
  }

  final ScrollController _scrollController = ScrollController();
  late final _results = context.read<HomeProvider>().teamResults();
  List<Map<String, dynamic>> get _allTeams => _results.items;
  bool _submitting = false;
  bool get _isLoading => _submitting || !_results.loaded || _results.isLoading;
  bool get _isFetchingMore => _results.isFetchingMore;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeProvider>().fetchSports();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchTeams();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoading &&
          !_isFetchingMore &&
          _results.hasMore &&
          _results.error == null) {
        _fetchTeams(isRefresh: false);
      }
    }
  }

  Future<void> _fetchTeams({bool isRefresh = true}) =>
      _results.fetch(isRefresh: isRefresh);
  List<Map<String, dynamic>> get _teamsForSport {
    final selected = _sportLabel;
    if (selected == 'All') return _allTeams;
    return _allTeams.where((team) {
      final sport = team['sport']?['name']?.toString() ?? '';
      return sport == selected;
    }).toList();
  }

  List<Map<String, dynamic>> get _complete => _teamsForSport
      .where((t) => t['completion']?['is_complete'] == true)
      .toList();
  List<Map<String, dynamic>> get _incomplete => _teamsForSport
      .where((t) => t['completion']?['is_complete'] != true)
      .toList();

  Future<void> _openCreate({String? name}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreateTeamScreen(initialTeamName: name ?? ''),
      ),
    );
    if (mounted) {
      _fetchTeams(isRefresh: true);
    }
  }

  void _completeTeam(Map<String, dynamic> team) {
    final teamId = team['id'] as int?;
    if (teamId == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (_) => AddPlayerSheet(
        playerNumber: (team['players']?['current'] ?? 0) + 1,
        onSend: (name, phone) => _submitCompletePlayer(teamId, name, phone),
      ),
    );
  }

  Future<void> _submitCompletePlayer(
    int teamId,
    String name,
    String phone,
  ) async {
    setState(() => _submitting = true);
    try {
      final response = await context.read<HomeProvider>().inviteTeamPlayer(
        teamId,
        {"mobile_number": phone, "country_code": "+91", "name": name},
      );

      if (response != null && response['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response['message'] ?? 'Player invited successfully.',
              ),
            ),
          );
        }
        await _fetchTeams(isRefresh: true);
      } else {
        throw Exception(response?['message'] ?? 'Failed to add player');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  void _openHistory(Map<String, dynamic> team) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TeamHistoryScreen(team: team)));
  }

  void _showTeamMenu(Map<String, dynamic> team) {
    final completion = team['completion'] ?? {};
    final showCompleteButton = completion['action'] == 'COMPLETE_TEAM';
    final actionLabel =
        completion['action_label']?.toString() ?? 'Complete Team';
    final teamName = team['team_name']?.toString() ?? '';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A1E28),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white70,
                  ),
                  title: const Text(
                    'Edit team',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _openCreate(name: teamName);
                  },
                ),
                if (showCompleteButton)
                  ListTile(
                    leading: const Icon(
                      Icons.group_add_outlined,
                      color: AppColors.mintGreen,
                    ),
                    title: Text(
                      actionLabel,
                      style: const TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _completeTeam(team);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<HomeProvider>();
    final complete = _complete;
    final incomplete = _incomplete;

    return Scaffold(
      backgroundColor: AppColors.authBackgroundBottom,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.authBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'My Teams',
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _openCreate(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mintGreen.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.mintGreen.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.add_rounded,
                              color: AppColors.mintGreen,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Create team',
                              style: GoogleFonts.quicksand(
                                color: AppColors.mintGreen,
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
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ProfileSportChips(
                  sports: _filters,
                  selectedIndex: _selectedSport,
                  onSelect: (index) => setState(() => _selectedSport = index),
                ),
              ),
              const SizedBox(height: 8),
              if (_results.error != null && _allTeams.isEmpty)
                Expanded(
                  child: Center(
                    child: TextButton(
                      onPressed: () => _fetchTeams(),
                      child: Text('${_results.error} Retry'),
                    ),
                  ),
                )
              else if (_isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async => _fetchTeams(isRefresh: true),
                    color: AppColors.mintGreen,
                    backgroundColor: const Color(0xFF161A24),
                    child: complete.isEmpty && incomplete.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.3,
                              ),
                              Center(
                                child: Text(
                                  'No $_sportLabel teams yet.\nTap Create team to start one.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white54,
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                            children: [
                              for (final team in complete) ...[
                                MyTeamCard(
                                  team: team,
                                  onTap: () => _openHistory(team),
                                  onMenu: () => _showTeamMenu(team),
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (incomplete.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  'Action Required',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white54,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                for (final team in incomplete) ...[
                                  MyTeamCard(
                                    team: team,
                                    onTap: () => _openHistory(team),
                                    onComplete: () => _completeTeam(team),
                                    onMenu: () => _showTeamMenu(team),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ],
                              if (_isFetchingMore)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Center(
                                    child: CircularProgressIndicator(),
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
}
