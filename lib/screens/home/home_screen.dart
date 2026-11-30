import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/apiServices/user_api.dart';
import 'providers/home_provider.dart';
import '../auth/providers/auth_provider.dart';
import '../auth/providers/location_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/match_info.dart';
import '../../models/match_data_parser.dart';
import '../Matches/lmatch_detail_screen.dart';
import '../Matches/Matches_screen.dart';
import '../live_matches/live_matches_screen.dart';
import '../playground/playground_screen.dart';
import '../playground/join_team_list_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/notifications/notifications_screen.dart';
import '../profile/notifications/providers/notification_provider.dart';
import '../celebrate/celebrate_screen.dart';
import '../sponsor/sponsor_screen.dart';
import '../referees/referee_hub_screen.dart';
import '../profile/wallet/wallet_transactions_screen.dart';
import '../profile/wallet/providers/wallet_provider.dart';
import '../../routes/app_routes.dart';
import 'attention_hub_screen.dart';
import '../tournament/tournament_detail_screen.dart';
import '../tournament/tournaments_list_screen.dart';
import 'widgets/ads_banner.dart';
import 'widgets/attention_banner.dart';
import 'widgets/completed_tournament_hero.dart';
import 'widgets/home_bottom_nav.dart';
import 'widgets/home_header.dart';
import 'widgets/home_shortcut_strip.dart';
import 'widgets/live_match_spotlight_card.dart';
import 'widgets/quick_action_button.dart';
import 'widgets/section_header.dart';
import 'widgets/sport_icon_button.dart';
import 'widgets/tournament_card.dart';

/// App shell shown after a successful onboarding flow. Hosts the bottom
/// navigation and swaps between the tournaments dashboard and other tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;

  Future<void> _showExitDialog() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E2128),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Exit App',
          style: GoogleFonts.quicksand(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to quit?',
          style: GoogleFonts.quicksand(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Quit',
              style: GoogleFonts.quicksand(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldExit == true) {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        _showExitDialog();
      },
      child: Scaffold(
        backgroundColor: AppColors.authBackgroundBottom,
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.authBackgroundGradient,
          ),
          child: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: _tabIndex,
              children: [
                const _HomeTabBody(),
                ChangeNotifierProvider(create: (_) => HomeProvider(), child: const LiveMatchesScreen()),
                ChangeNotifierProvider(create: (_) => HomeProvider(), child: const MatchesScreen()),
                const PlaygroundScreen(),
                const ProfileScreen(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: HomeBottomNav(
          selectedIndex: _tabIndex,
          onSelect: (index) => setState(() => _tabIndex = index),
        ),
      ),
    );
  }
}

class _HomeTabBody extends StatefulWidget {
  const _HomeTabBody();

  @override
  State<_HomeTabBody> createState() => _HomeTabBodyState();
}

class _HomeTabBodyState extends State<_HomeTabBody> {
  int _selectedCategory = 0;
  int _prizeRefresh = 0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeProvider = Provider.of<HomeProvider>(context, listen: false);
      homeProvider.fetchSports();

      final locProvider = Provider.of<LocationProvider>(context, listen: false);
      double? lat = locProvider.latitude != 0.0 ? locProvider.latitude : null;
      double? lng = locProvider.longitude != 0.0 ? locProvider.longitude : null;

      // Explicitly pass sportId: '' to clear any leftover state from previous logins
      homeProvider.fetchTournaments(
        isRefresh: true,
        lat: lat,
        lng: lng,
        sportId: '',
      );
      homeProvider.fetchLiveMatches('', isRefresh: true);
      homeProvider.fetchUpcomingMatches('', isRefresh: true);
      homeProvider.fetchInvitations(isRefresh: true, perPage: 1);
      homeProvider.fetchCaptainJoinRequests();
      _refreshProfile();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final homeProvider = Provider.of<HomeProvider>(context, listen: false);
      if (!homeProvider.isFetchingMoreTournaments) {
        final locProvider = Provider.of<LocationProvider>(
          context,
          listen: false,
        );
        double? lat = locProvider.latitude != 0.0 ? locProvider.latitude : null;
        double? lng = locProvider.longitude != 0.0
            ? locProvider.longitude
            : null;
        homeProvider.fetchTournaments(lat: lat, lng: lng);
      }
      if (!homeProvider.isFetchingLiveMatches &&
          !homeProvider.isFetchingMoreLiveMatches &&
          homeProvider.sportsList.isNotEmpty) {
        final sportId = _selectedCategory == 0
            ? ''
            : homeProvider.sportsList[_selectedCategory - 1]['id'];
        homeProvider.fetchLiveMatches(sportId, isRefresh: false);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    final locProvider = Provider.of<LocationProvider>(context, listen: false);
    final walletProvider = context.read<WalletProvider>();
    final notificationProvider = context.read<NotificationProvider>();

    // Refresh sports list
    await homeProvider.fetchSports();

    // Determine selected sport
    final sportId = _selectedCategory == 0 || homeProvider.sportsList.isEmpty
        ? ''
        : homeProvider.sportsList[_selectedCategory - 1]['id']?.toString() ??
              '';

    // Refresh matches
    final live = homeProvider.fetchLiveMatches(sportId, isRefresh: true);
    final upcoming = homeProvider.fetchUpcomingMatches(
      sportId,
      isRefresh: true,
    );

    // Refresh tournaments
    double? lat = locProvider.latitude != 0.0 ? locProvider.latitude : null;
    double? lng = locProvider.longitude != 0.0 ? locProvider.longitude : null;
    final tournaments = homeProvider.fetchTournaments(
      isRefresh: true,
      lat: lat,
      lng: lng,
      sportId: sportId,
    );

    // Refresh pending invitations
    final invitations = homeProvider.fetchInvitations(
      isRefresh: true,
      perPage: 1,
    );
    final joinRequests = homeProvider.fetchCaptainJoinRequests();
    final profile = _refreshProfile();
    final balance = walletProvider.fetchBalanceOnly();
    final unread = notificationProvider.fetchUnreadCount();

    // Reload the prize banner
    if (mounted) setState(() => _prizeRefresh++);
    await Future.wait([
      live,
      upcoming,
      tournaments,
      invitations,
      joinRequests,
      profile,
      balance,
      unread,
    ]);
  }

  Future<void> _refreshProfile() async {
    try {
      final response = await UserApis().getProfile();
      if (!mounted ||
          response is! Map ||
          response['success'] != true ||
          response['data'] is! Map) {
        return;
      }
      final auth = context.read<AuthProvider>();
      auth.saveCheckResponce({
        ...?auth.checkResponse,
        ...Map<String, dynamic>.from(response['data'] as Map),
      });
    } catch (_) {
      // The cached profile remains visible when this request fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final locationProvider = Provider.of<LocationProvider>(context);
    final userProfile = authProvider.checkResponse?['user']?['profile'] ?? {};
    final String city = userProfile['city'] ?? '';
    final String state = userProfile['state'] ?? '';

    String location = 'Unknown Location';
    if (locationProvider.address != 'Unknown location' &&
        locationProvider.address.isNotEmpty) {
      location = locationProvider.address;
    } else if (city.isNotEmpty && state.isNotEmpty) {
      location = '$city, $state';
    } else if (city.isNotEmpty) {
      location = city;
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppColors.mintGreen,
      backgroundColor: AppColors.secondary,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          HomeHeader(
            onAddFunds: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const WalletTransactionsScreen(),
                ),
              );
            },
            onNotificationsTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          Center(child: _LocationRow(location: location)),
          const SizedBox(height: 14),
          Consumer<HomeProvider>(
            builder: (context, homeProvider, _) {
              return AttentionBanner(
                count: homeProvider.attentionCount,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AttentionHubScreen(),
                    ),
                  );
                },
              );
            },
          ),

          const SizedBox(height: 12),
          CompletedTournamentHero(key: ValueKey(_prizeRefresh)),
          Consumer<HomeProvider>(
            builder: (context, homeProvider, child) {
              final liveMatches = homeProvider.liveMatchesList;
              final isLoadingLive = homeProvider.isFetchingLiveMatches;

              if (isLoadingLive) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      dotColor: AppColors.primary,
                      title: 'Live Now',
                    ),
                    const SizedBox(height: 14),
                    const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.mintGreen,
                      ),
                    ),
                    const SizedBox(height: 26),
                  ],
                );
              }

              if (liveMatches.isEmpty) {
                return const SizedBox.shrink(); // Pass empty container
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    dotColor: AppColors.primary,
                    title: 'Live Now',
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 185,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: liveMatches.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        final matchData = liveMatches[index];
                        final id = int.tryParse(
                          matchData['id']?.toString() ?? '',
                        );
                        if (id == null) return const SizedBox.shrink();
                        final status = MatchDataParser.liveStatus(matchData);

                        final sportName =
                            matchData['sport']?['name'] ?? 'Unknown Sport';
                        final tournamentName = matchData['tournament']?['name'];
                        final formatName = matchData['format']?['name'];

                        String title = 'Tournament';
                        if (tournamentName != null && formatName != null) {
                          title = '$tournamentName • $formatName';
                        } else if (tournamentName != null) {
                          title = tournamentName.toString();
                        } else if (formatName != null) {
                          title = formatName.toString();
                        }

                        final teamA = MatchDataParser.team(
                          matchData,
                          isA: true,
                        );
                        final teamB = MatchDataParser.team(
                          matchData,
                          isA: false,
                        );
                        final scoreA = MatchDataParser.score(
                          matchData,
                          teamA.id,
                        );
                        final scoreB = MatchDataParser.score(
                          matchData,
                          teamB.id,
                        );

                        final matchInfo = MatchInfo(
                          id: id,
                          sport: sportName,
                          title: title,
                          teamA: teamA.name,
                          teamB: teamB.name,
                          scoreA: scoreA.score,
                          scoreB: scoreB.score,
                          status: status,
                        );

                        return SizedBox(
                          width: MediaQuery.of(context).size.width * 0.85,
                          child: LiveMatchSpotlightCard(
                            match: matchInfo,
                            onWatch: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LiveMatchDetailScreen(
                                  matchId: matchInfo.id,
                                ),
                              ),
                            ),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LiveMatchDetailScreen(
                                  matchId: matchInfo.id,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 26),
                ],
              );
            },
          ),
          SizedBox(
            height: 84,
            child: Consumer<HomeProvider>(
              builder: (context, homeProvider, child) {
                if (homeProvider.isLoading && homeProvider.sportsList.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                final sports = [
                  <String, dynamic>{
                    'label': 'All',
                    'icon': Icons.apps_rounded,
                    'id': null,
                  },
                  ...homeProvider.sportsList,
                ];

                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: sports.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 18),
                  itemBuilder: (context, index) {
                    final category = sports[index] as Map<String, dynamic>;
                    return SportIconButton(
                      category: category,
                      selected: _selectedCategory == index,
                      onTap: () {
                        setState(() => _selectedCategory = index);
                        final locProvider = Provider.of<LocationProvider>(
                          context,
                          listen: false,
                        );
                        double? lat = locProvider.latitude != 0.0
                            ? locProvider.latitude
                            : null;
                        double? lng = locProvider.longitude != 0.0
                            ? locProvider.longitude
                            : null;

                        homeProvider.fetchTournaments(
                          isRefresh: true,
                          lat: lat,
                          lng: lng,
                          sportId: category['id'] != null
                              ? category['id'].toString()
                              : '',
                        );
                        homeProvider.fetchLiveMatches(
                          category['id'] != null
                              ? category['id'].toString()
                              : '',
                          isRefresh: true,
                        );
                        homeProvider.fetchUpcomingMatches(
                          category['id'] != null
                              ? category['id'].toString()
                              : '',
                          isRefresh: true,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: QuickActionButton(
                  icon: Icons.groups_rounded,
                  label: 'My Teams',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.myTeams),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: QuickActionButton(
                  icon: Icons.event_note_rounded,
                  label: 'Fixtures',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Matches')),
                        body: const MatchesScreen(),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: QuickActionButton(
                  icon: Icons.leaderboard_rounded,
                  label: 'Rankings',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.rankings),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),

          HomeShortcutStrip(
            onTeamUp: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const JoinTeamListScreen()),
              );
            },
            onVenues: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const TournamentsListScreen(),
                ),
              );
            },
            onWallet: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const WalletTransactionsScreen(),
                ),
              );
            },
            onStats: () => Navigator.of(context).pushNamed(AppRoutes.rankings),
            onCelebrate: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CelebrateScreen()),
              );
            },
            onSponsors: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SponsorScreen()));
            },
            onReferees: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RefereeHubScreen()),
              );
            },
          ),
          const SizedBox(height: 25),
          Consumer<HomeProvider>(
            builder: (context, homeProvider, child) {
              final upcomingMatches = homeProvider.upcomingMatchesList;
              final isLoadingUpcoming = homeProvider.isFetchingUpcomingMatches;

              if (isLoadingUpcoming) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upcoming Matches',
                      style: GoogleFonts.quicksand(
                        color: AppColors.amberAccent,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 25),
                  ],
                );
              }

              if (upcomingMatches.isEmpty) {
                return const SizedBox.shrink();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Upcoming Matches',
                    style: GoogleFonts.quicksand(
                      color: AppColors.amberAccent,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 185,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: upcomingMatches.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        final matchData = upcomingMatches[index];
                        final id = int.tryParse(
                          matchData['id']?.toString() ?? '',
                        );
                        if (id == null) return const SizedBox.shrink();
                        final status = MatchDataParser.startsIn(matchData);

                        final sportName =
                            matchData['sport']?['name'] ?? 'Unknown Sport';
                        final tournamentName = matchData['tournament']?['name'];
                        final formatName = matchData['format']?['name'];

                        String title = 'Tournament';
                        if (tournamentName != null && formatName != null) {
                          title = '$tournamentName • $formatName';
                        } else if (tournamentName != null) {
                          title = tournamentName.toString();
                        } else if (formatName != null) {
                          title = formatName.toString();
                        }

                        final teamA = MatchDataParser.team(
                          matchData,
                          isA: true,
                        );
                        final teamB = MatchDataParser.team(
                          matchData,
                          isA: false,
                        );
                        final scoreA = MatchDataParser.score(
                          matchData,
                          teamA.id,
                        );
                        final scoreB = MatchDataParser.score(
                          matchData,
                          teamB.id,
                        );
                        final matchInfo = MatchInfo(
                          id: id,
                          sport: sportName,
                          title: title,
                          teamA: teamA.name,
                          teamB: teamB.name,
                          scoreA: scoreA.score,
                          scoreB: scoreB.score,
                          status: status,
                        );

                        return SizedBox(
                          width: MediaQuery.of(context).size.width * 0.85,
                          child: LiveMatchSpotlightCard(
                            match: matchInfo,
                            onWatch: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    LiveMatchDetailScreen(matchId: id),
                              ),
                            ),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    LiveMatchDetailScreen(matchId: id),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 25),
                ],
              );
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Browse Tournaments',
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TournamentsListScreen(),
                    ),
                  );
                },
                child: Text(
                  'View All',
                  style: GoogleFonts.quicksand(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Consumer<HomeProvider>(
            builder: (context, homeProvider, child) {
              final list = homeProvider.tournamentsList;

              if (homeProvider.isLoading && list.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (list.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'No tournaments found',
                      style: GoogleFonts.quicksand(color: Colors.white54),
                    ),
                  ),
                );
              }

              final displayList = list.length > 3 ? list.sublist(0, 3) : list;

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: displayList.length,
                itemBuilder: (context, index) {
                  final t = displayList[index] as Map<String, dynamic>;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TournamentCard(
                      tournament: t,
                      onTap: () {
                        final id = t['id'];
                        if (id != null) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  TournamentDetailScreen(tournamentId: id),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 6),
          AdsBanner(onTap: () {}),
        ],
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.location_on_outlined, color: Colors.white38, size: 14),
        const SizedBox(width: 4),
        Text(
          location,
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
