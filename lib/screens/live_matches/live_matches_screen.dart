import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/completed_match_detail_info.dart';
import '../../models/match_info.dart';
import '../../models/match_data_parser.dart';
import '../Matches/completed_match_detail_screen.dart';
import '../Matches/lmatch_detail_screen.dart';
import '../Matches/widgets/match_feed_card.dart';
import '../home/providers/home_provider.dart';
import '../home/widgets/tournament_card.dart';
import '../playground/widgets/playground_filter_chip.dart';
import '../tournament/tournament_detail_screen.dart';
import '../tournament_volleyball/volleyball_tournament_hub.dart';
import 'tournament_cricket_overview_screen.dart';
import 'widgets/tournament_cricket_live_card.dart';
import 'widgets/tournament_hub_tabs.dart';

/// Tournaments bottom-nav tab: browse tournaments plus live / upcoming /
/// history match feeds. Layout matches the tournament hub design; lists
/// come from the existing APIs.
class LiveMatchesScreen extends StatefulWidget {
  const LiveMatchesScreen({super.key});

  @override
  State<LiveMatchesScreen> createState() => _LiveMatchesScreenState();
}

class _LiveMatchesScreenState extends State<LiveMatchesScreen> {
  int _selectedFilter = 0;
  int _tabIndex = 0;
  bool _searchOpen = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAll(isRefresh: true);
    });
    _searchController.addListener(_onSearchChanged);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _fetchAll(isRefresh: true);
    });
  }

  String _sportId(HomeProvider provider) {
    final sports = _sports(provider);
    if (sports.isEmpty) return '';
    if (_selectedFilter >= sports.length) return '';
    return sports[_selectedFilter]['id']?.toString() ?? '';
  }

  List<dynamic> _sports(HomeProvider provider) {
    if (provider.sportsList.isEmpty) return [];
    final sports = <dynamic>[
      {'name': 'All', 'id': null},
      ...provider.sportsList,
    ];
    final hasVolleyball = sports.any((item) {
      final name = item is Map ? item['name']?.toString() ?? '' : '';
      return name.toLowerCase() == 'volleyball';
    });
    if (!hasVolleyball) {
      sports.add({'name': 'Volleyball', 'id': 'volleyball-dummy'});
    }
    return sports;
  }

  bool _isVolleyballSport(dynamic category) {
    if (category is! Map) return false;
    return (category['name']?.toString() ?? '').toLowerCase() == 'volleyball';
  }

  void _onScroll() {
    if (_scrollController.position.pixels <
        _scrollController.position.maxScrollExtent - 200) {
      return;
    }
    final provider = context.read<HomeProvider>();
    final sports = _sports(provider);
    if (sports.isNotEmpty &&
        _selectedFilter < sports.length &&
        _isVolleyballSport(sports[_selectedFilter])) {
      return;
    }
    final sportId = _sportId(provider);
    if (_tabIndex == 0) {
      provider.fetchTournaments(isRefresh: false, sportId: sportId, search: _searchController.text);
    } else if (_tabIndex == 1) {
      provider.fetchLiveMatches(
        sportId,
        isRefresh: false,
        search: _searchController.text,
      );
    } else if (_tabIndex == 2) {
      provider.fetchUpcomingMatches(
        sportId,
        isRefresh: false,
        search: _searchController.text,
      );
    } else {
      provider.fetchAllMatches(
        sportId,
        isRefresh: false,
        search: _searchController.text,
      );
    }
  }

  void _fetchAll({required bool isRefresh}) {
    final provider = context.read<HomeProvider>();
    if (isRefresh && provider.sportsList.isEmpty) {
      provider.fetchSports();
    }
    final sportId = _sportId(provider);
    provider.fetchTournaments(isRefresh: isRefresh, sportId: sportId, search: _searchController.text);
    provider.fetchLiveMatches(
      sportId,
      isRefresh: isRefresh,
      search: _searchController.text,
    );
    provider.fetchUpcomingMatches(
      sportId,
      isRefresh: isRefresh,
      search: _searchController.text,
    );
    provider.fetchAllMatches(
      sportId,
      isRefresh: isRefresh,
      search: _searchController.text,
    );
  }

  List<Map<String, dynamic>> _tournamentItems(HomeProvider provider) {
    return provider.tournamentsList
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  List<Map<String, dynamic>> _liveItems(HomeProvider provider) {
    return _filterMatchMaps(provider.liveMatchesList, provider);
  }

  List<Map<String, dynamic>> _upcomingItems(HomeProvider provider) {
    return _filterMatchMaps(provider.upcomingMatchesList, provider);
  }

  List<Map<String, dynamic>> _historyItems(HomeProvider provider) {
    return _filterMatchMaps(provider.allMatchesList, provider);
  }

  List<Map<String, dynamic>> _filterMatchMaps(
    List<Map<String, dynamic>> source,
    HomeProvider provider,
  ) {
    return source;
  }

  IconData _iconForSport(String name) {
    switch (name.toLowerCase()) {
      case 'cricket':
        return Icons.sports_cricket_rounded;
      case 'football':
        return Icons.sports_soccer_rounded;
      case 'badminton':
        return Icons.sports_tennis_rounded;
      case 'kabaddi':
        return Icons.sports_martial_arts_rounded;
      case 'volleyball':
        return Icons.sports_volleyball_rounded;
      default:
        return Icons.sports_rounded;
    }
  }

  void _openTournament(Map<String, dynamic> tournament) {
    final id = int.tryParse(tournament['id']?.toString() ?? '');
    if (id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TournamentDetailScreen(
          tournamentId: id,
          fallbackTournament: tournament,
        ),
      ),
    );
  }

  void _openLive(Map<String, dynamic> matchData) {
    final id = int.tryParse(matchData['id']?.toString() ?? '');
    if (id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LiveMatchDetailScreen(matchId: id)),
    );
  }

  void _openCompleted(Map<String, dynamic> matchData) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CompletedMatchDetailScreen(
          match: CompletedMatchDetailInfo.fromMatchData(matchData),
        ),
      ),
    );
  }

  Widget _matchCard(Map<String, dynamic> matchData, MatchFeedKind kind) {
    final match = MatchInfo.fromJson(matchData);
    return MatchFeedCard(
      match: match,
      kind: kind,
      roundLabel:
          matchData['round']?['name']?.toString() ??
          matchData['stage']?['name']?.toString() ??
          match.title,
      timeLabel: MatchDataParser.timeLabel(matchData),
      venue: matchData['venue']?['name']?.toString() ?? '',
      winnerName: MatchDataParser.winnerName(matchData),
      prizeLabel: '',
      onTap: () => kind == MatchFeedKind.completed
          ? _openCompleted(matchData)
          : _openLive(matchData),
      onCta: () => kind == MatchFeedKind.completed
          ? _openCompleted(matchData)
          : _openLive(matchData),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        final sports = _sports(provider);
        final volleyballSelected =
            sports.isNotEmpty &&
            _selectedFilter < sports.length &&
            _isVolleyballSport(sports[_selectedFilter]);
        final tournaments = _tournamentItems(provider);
        final live = _liveItems(provider);
        final upcoming = _upcomingItems(provider);
        final history = _historyItems(provider);

        final bool loading;
        final bool loadingMore;
        final List<Widget> cards;
        if (_tabIndex == 0) {
          loading = provider.isLoading && provider.tournamentsList.isEmpty;
          loadingMore = provider.isFetchingMoreTournaments;
          cards = [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Browse Tournaments',
                style: GoogleFonts.quicksand(
                  color: Colors.white70,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ...tournaments.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TournamentCard(
                  tournament: item,
                  onTap: () => _openTournament(item),
                ),
              ),
            ),
          ];
        } else if (_tabIndex == 1) {
          loading =
              provider.isFetchingLiveMatches &&
              provider.liveMatchesList.isEmpty;
          loadingMore = provider.isFetchingMoreLiveMatches;
          final cricketSelected =
              sports.isNotEmpty &&
              _selectedFilter < sports.length &&
              (sports[_selectedFilter]['name']?.toString().toLowerCase() ==
                  'cricket');
          cards = live
              .map(
                (item) {
                  final sportName =
                      (item['sport']?['name'] ?? item['sport_name'] ?? '')
                          .toString()
                          .toLowerCase();
                  final useCricketCard =
                      cricketSelected || sportName == 'cricket';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: useCricketCard
                        ? TournamentCricketLiveCard(
                            matchData: item,
                            onCardTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TournamentCricketOverviewScreen(
                                        matchData: item,
                                        relatedMatches: live,
                                      ),
                                ),
                              );
                            },
                            onOpenLiveMatch: () => _openLive(item),
                          )
                        : _matchCard(item, MatchFeedKind.live),
                  );
                },
              )
              .toList();
        } else if (_tabIndex == 2) {
          loading =
              provider.isFetchingUpcomingMatches &&
              provider.upcomingMatchesList.isEmpty;
          loadingMore = provider.isFetchingMoreUpcomingMatches;
          cards = upcoming
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _matchCard(item, MatchFeedKind.upcoming),
                ),
              )
              .toList();
        } else {
          loading =
              provider.isFetchingAllMatches && provider.allMatchesList.isEmpty;
          loadingMore = provider.isFetchingMoreAllMatches;
          cards = history
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _matchCard(item, MatchFeedKind.completed),
                ),
              )
              .toList();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tournaments',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _searchOpen = !_searchOpen),
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.glassFillLighter,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            color: Colors.white70,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Search',
                            style: GoogleFonts.quicksand(
                              color: Colors.white70,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_searchOpen) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search tournaments & matches',
                    hintStyle: GoogleFonts.quicksand(
                      color: Colors.white38,
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: AppColors.glassFillLighter,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: AppColors.glassBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: AppColors.glassBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.mintGreen),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 38,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: sports.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final category = sports[index];
                  final name = category['name']?.toString() ?? 'Sport';
                  return PlaygroundFilterChip(
                    label: name,
                    icon: _iconForSport(name),
                    selected: _selectedFilter == index,
                    onTap: () {
                      setState(() => _selectedFilter = index);
                      if (!_isVolleyballSport(category)) {
                        _fetchAll(isRefresh: true);
                      }
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            if (volleyballSelected)
              const Expanded(child: VolleyballTournamentHub())
            else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TournamentHubTabs(
                index: _tabIndex,
                upcomingCount: upcoming.length,
                onChanged: (index) {
                  setState(() => _tabIndex = index);
                  if (_scrollController.hasClients) {
                    _scrollController.jumpTo(0);
                  }
                },
              ),
            ),
            Expanded(
              child: loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => _fetchAll(isRefresh: true),
                      color: AppColors.mintGreen,
                      backgroundColor: AppColors.secondary,
                      child: cards.length <= (_tabIndex == 0 ? 1 : 0)
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.3,
                                ),
                                Center(
                                  child: Text(
                                    'Nothing to show yet.',
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white54,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              controller: _scrollController,
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                16,
                                20,
                                24,
                              ),
                              children: [
                                ...cards,
                                if (loadingMore)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
            ),
            ],
          ],
        );
      },
    );
  }
}
