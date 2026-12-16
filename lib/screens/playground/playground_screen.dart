import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import 'marketplace.dart';
import '../profile/wallet/providers/wallet_provider.dart';
import '../auth/providers/location_provider.dart';
import '../home/providers/home_provider.dart';
import '../home/widgets/home_search_bar.dart';
import '../team/playground_create_team_screen.dart';
import '../team/team_detail_screen.dart';
import 'join_team_list_screen.dart';
import 'find_player_screen.dart';
import 'my_team_screen.dart';
import 'widgets/playground_action_button.dart';
import 'widgets/playground_filter_chip.dart';
import 'widgets/playground_header.dart';
import 'widgets/playground_player_card.dart';
import 'widgets/playground_team_card.dart';
import '../profile/notifications/notifications_screen.dart';

/// Playground tab: discover teams looking for players and players available
/// nearby, plus quick actions for creating/joining a team.
class PlaygroundScreen extends StatefulWidget {
  const PlaygroundScreen({super.key});

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen> {
  int _selectedFilter = 0; // 0 = All, 1.. = sport index + 1
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final provider = context.read<HomeProvider>();
      await provider.fetchSports();
      if (!mounted) return;
      if (!provider.isFetchingAvailableTeams &&
          provider.availableTeamsList.isEmpty) {
        _fetchAvailableTeams(isRefresh: true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final provider = context.read<HomeProvider>();
      if (provider.availableTeamsError == null &&
          !provider.isFetchingAvailableTeams &&
          !provider.isFetchingMoreAvailableTeams) {
        _fetchAvailableTeams(isRefresh: false);
      }
    }
  }

  int? get _sportId {
    final list = context.read<HomeProvider>().sportsList;
    if (_selectedFilter == 0 || _selectedFilter > list.length) return null;
    return positiveId(fields(list[_selectedFilter - 1])['id']);
  }

  Future<void> _refreshPreview() async {
    final loc = context.read<LocationProvider>();
    await context.read<HomeProvider>().refreshPlayerPreview(
      _sportId,
      loc.latitude != 0 && loc.longitude != 0
          ? (latitude: loc.latitude, longitude: loc.longitude)
          : null,
    );
  }

  Future<void> _browse(bool players) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => players
            ? FindPlayerScreen(initialSport: _sportId)
            : JoinTeamListScreen(initialSport: _sportId),
      ),
    );
    if (mounted) _fetchAvailableTeams(isRefresh: true);
  }

  Future<void> _fetchAvailableTeams({bool isRefresh = false}) async {
    final provider = context.read<HomeProvider>();
    final locProvider = context.read<LocationProvider>();

    final sportId = _sportId;
    final preview = isRefresh ? _refreshPreview() : null;

    double? lat = locProvider.latitude != 0.0 ? locProvider.latitude : null;
    double? lng = locProvider.longitude != 0.0 ? locProvider.longitude : null;

    await provider.fetchAvailableTeams(
      isRefresh: isRefresh,
      sportId: sportId,
      latitude: lat,
      longitude: lng,
    );
    await preview;
  }

  List<Map<String, dynamic>> _getFilteredTeams(HomeProvider provider) {
    return provider.availableTeamsList;
  }

  Future<void> _openTeamDetail(
    BuildContext context,
    Map<String, dynamic> team,
  ) async {
    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => TeamDetailScreen(team: team)),
    );
    if (mounted && sent == true) _fetchAvailableTeams(isRefresh: true);
  }

  Future<void> _joinTeam(Map<String, dynamic> team) async {
    final provider = context.read<HomeProvider>();
    final teamId = positiveId(team['id']);
    if (teamId == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.mintGreen),
      ),
    );

    final response = await provider.joinTeamRequest(teamId);
    final success = response != null && response['success'] == true;

    if (mounted) {
      Navigator.pop(context); // Close loading dialog
      if (success) {
        _fetchAvailableTeams(isRefresh: true);
        Fluttertoast.showToast(
          msg: "Join request sent successfully.",
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
      } else {
        Fluttertoast.showToast(
          msg: provider.errorMessage ?? 'Failed to send join request.',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeProvider = context.watch<HomeProvider>();
    final isLoading = homeProvider.isFetchingAvailableTeams;
    final filteredTeams = _getFilteredTeams(homeProvider);

    return RefreshIndicator(
      onRefresh: () async => _fetchAvailableTeams(isRefresh: true),
      color: AppColors.mintGreen,
      backgroundColor: const Color(0xFF161A24),
      child: ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          PlaygroundHeader(
            location: context.watch<LocationProvider>().address,
            walletBalance: context.watch<WalletProvider>().balanceLabel,
            onLocationTap: () {},
            onAddFunds: () {},
            onNotificationsTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
          const SizedBox(height: 18),
          const HomeSearchBar(
            hintText: 'Search players, teams or tournaments...',
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: PlaygroundActionButton(
                  icon: Icons.add_rounded,
                  label: 'Create Team',
                  isPrimary: true,
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute(
                          builder: (_) => const PlaygroundCreateTeamScreen(),
                        ),
                      )
                      .then((_) {
                        if (mounted) {
                          _fetchAvailableTeams(isRefresh: true);
                        }
                      }),
                ),
              ),
              Expanded(
                child: PlaygroundActionButton(
                  icon: Icons.group_add_rounded,
                  label: 'Join Team',
                  onTap: () => _browse(false),
                ),
              ),
              Expanded(
                child: PlaygroundActionButton(
                  icon: Icons.groups_rounded,
                  label: 'My Team',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MyTeamScreen()),
                  ),
                ),
              ),
              Expanded(
                child: PlaygroundActionButton(
                  icon: Icons.person_search_rounded,
                  label: 'Find Player',
                  onTap: () => _browse(true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                PlaygroundFilterChip(
                  label: 'All',
                  selected: _selectedFilter == 0,
                  onTap: () {
                    setState(() => _selectedFilter = 0);
                    _fetchAvailableTeams(isRefresh: true);
                  },
                ),
                if (homeProvider.isFetchingSports)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: AppColors.mintGreen,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < homeProvider.sportsList.length; i++) ...[
                    const SizedBox(width: 10),
                    PlaygroundFilterChip(
                      label: homeProvider.sportsList[i]['name'] ?? '',
                      icon: Icons.sports_rounded,
                      selected: _selectedFilter == i + 1,
                      onTap: () {
                        setState(() => _selectedFilter = i + 1);
                        _fetchAvailableTeams(isRefresh: true);
                      },
                    ),
                  ],
              ],
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            'Public teams',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(color: AppColors.mintGreen),
            )
          else if (homeProvider.availableTeamsError != null)
            TextButton(
              onPressed: () => _fetchAvailableTeams(isRefresh: true),
              child: Text('${homeProvider.availableTeamsError} Retry'),
            )
          else if (filteredTeams.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'No teams found for the selected filter.',
                  style: TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ),
            )
          else
            for (final team in filteredTeams)
              PlaygroundTeamCard(
                team: team,
                onTap: () => _openTeamDetail(context, team),
                onJoin: () => _joinTeam(team),
              ),
          if (homeProvider.isFetchingMoreAvailableTeams)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.mintGreen),
              ),
            ),
          const SizedBox(height: 12),
          if (_sportId != null) ...[
            const Text(
              'Available players',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            if (homeProvider.playerPreview.loading)
              const LinearProgressIndicator()
            else if (homeProvider.playerPreview.error != null)
              TextButton(
                onPressed: _refreshPreview,
                child: Text('${homeProvider.playerPreview.error} Retry'),
              )
            else if (homeProvider.playerPreview.items.isEmpty)
              const Text(
                'No players available.',
                style: TextStyle(color: Colors.white60),
              )
            else
              for (final player in homeProvider.playerPreview.items.take(3))
                PlaygroundPlayerCard(player: player),
          ],
          TextButton(
            onPressed: () => _browse(true),
            child: const Text(
              'Find players by sport',
              style: TextStyle(color: AppColors.mintGreen),
            ),
          ),
        ],
      ),
    );
  }
}
