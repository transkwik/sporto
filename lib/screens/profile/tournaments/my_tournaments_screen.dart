import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_back_button.dart';
import '../../../core/apiServices/user_api.dart';
import '../../../models/my_tournament_info.dart';
import '../../Matches/lmatch_detail_screen.dart';
import 'my_tournament_details_screen.dart';
import 'widgets/my_tournament_card.dart';

/// Profile → My Tournaments: sport filter plus Live / Upcoming / Completed.
class MyTournamentsScreen extends StatefulWidget {
  const MyTournamentsScreen({super.key});

  @override
  State<MyTournamentsScreen> createState() => _MyTournamentsScreenState();
}

class _MyTournamentsScreenState extends State<MyTournamentsScreen> {
  int _selectedSport = 0;
  MyTournamentStatus _tab = MyTournamentStatus.live;

  List<Map<String, dynamic>> _sports = [];
  final Map<String, int> _liveMatchIds = {};
  int _requestVersion = 0;
  static const _tabs = [
    (MyTournamentStatus.live, 'Live', 'live'),
    (MyTournamentStatus.upcoming, 'Upcoming', 'upcoming'),
    (MyTournamentStatus.completed, 'Completed', 'completed'),
  ];

  final List<MyTournamentInfo> _items = [];
  bool _isLoading = false;
  bool _isFetchingMore = false;
  String? _error;
  int _currentPage = 1;
  int _lastPage = 1;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchTournaments(isRefresh: true);
    _fetchSports();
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
      _fetchTournaments(isRefresh: false);
    }
  }

  String get _sportLabel =>
      _selectedSport == 0 || _selectedSport > _sports.length
      ? 'All'
      : (_sports[_selectedSport - 1]['name'] ?? 'Sport').toString();
  String? get _sportId => _selectedSport == 0 || _selectedSport > _sports.length
      ? null
      : _sports[_selectedSport - 1]['id']?.toString();
  String get _scope => _tabs.firstWhere((t) => t.$1 == _tab).$3;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDate(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return '';
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  Future<void> _fetchSports() async {
    try {
      final response = await UserApis().getSports();
      if (mounted &&
          response is Map &&
          response['success'] == true &&
          response['data'] is List) {
        setState(
          () => _sports = [
            for (final item in response['data'])
              if (item is Map) Map<String, dynamic>.from(item),
          ],
        );
      }
    } catch (_) {}
  }

  Future<void> _fetchTournaments({required bool isRefresh}) async {
    if (isRefresh) {
      _requestVersion++;
      _liveMatchIds.clear();
      _currentPage = 1;
      setState(() {
        _isLoading = true;
        _error = null;
      });
      _items.clear();
    } else {
      if (_currentPage > _lastPage || _isFetchingMore) return;
      setState(() => _isFetchingMore = true);
    }

    final requestVersion = _requestVersion;
    final page = _currentPage;
    try {
      final response = await UserApis().getMyTournaments(
        page,
        15,
        scope: _scope,
        sportId: _sportId,
      );
      if (!mounted || requestVersion != _requestVersion) return;

      if (response != null && response['success'] == true) {
        final resData = response['data'];
        List<dynamic>? data;
        if (resData is List) {
          data = resData;
        } else if (resData is Map) {
          data = resData['items'] ?? resData['data'];
        }

        if (data != null) {
          final mappedData = data.map((e) {
            final json = e as Map<String, dynamic>;
            final computedStatus = _tab;
            final matchId = int.tryParse(
              json['live_match']?['id']?.toString() ?? '',
            );
            if (matchId != null) _liveMatchIds[json['id'].toString()] = matchId;

            final teamA =
                json['my_participation']?['team_name']?.toString() ?? '';
            final teamB =
                json['next_match']?['opponent']?['name']?.toString() ?? '';
            final roundLabel =
                json['next_match']?['round']?['name']?.toString() ??
                (_tab == MyTournamentStatus.live ? 'Live' : 'Upcoming');
            final venue = json['venue'];
            final location =
                json['location']?.toString() ??
                (venue is Map
                    ? (venue['name'] ?? venue['venue_name'])?.toString()
                    : venue is String
                    ? venue
                    : null) ??
                '';
            final startDate = _formatDate(
              json['dates']?['tournament_start_at'],
            );
            final endDate = _formatDate(json['dates']?['tournament_end_at']);
            final dateRange = startDate.isEmpty
                ? endDate
                : endDate.isEmpty || endDate == startDate
                ? startDate
                : '$startDate – $endDate';

            return MyTournamentInfo(
              id: json['id']?.toString() ?? '0',
              sport: json['sport']?['name']?.toString() ?? 'Unknown',
              status: computedStatus,
              roundLabel: roundLabel,
              title: json['name']?.toString() ?? 'Unknown Tournament',
              location: location,
              teamA: teamA,
              teamB: teamB,
              statusLine: _tab == MyTournamentStatus.live
                  ? 'Tournament in progress'
                  : startDate,
              dateRange: dateRange,
              championTeam:
                  json['result']?['winner_team_name']?.toString() ?? '',
              ctaLabel: _tab == MyTournamentStatus.live
                  ? matchId == null
                        ? 'View Details'
                        : 'Watch Live'
                  : null,
            );
          }).toList();

          setState(() {
            if (isRefresh) {
              _items.clear();
            }
            _items.addAll(mappedData);
            _currentPage = page + 1;
            _lastPage =
                int.tryParse(
                  response['meta']?['last_page']?.toString() ?? '',
                ) ??
                1;
          });
        }
      } else if (isRefresh) {
        setState(() {
          _error = response is Map
              ? response['message']?.toString() ?? 'Could not load tournaments.'
              : 'Could not load tournaments.';
        });
      }
    } catch (e) {
      debugPrint('Error fetching my tournaments: $e');
      if (mounted && requestVersion == _requestVersion && isRefresh) {
        setState(() => _error = 'Could not load tournaments. Please retry.');
      }
    } finally {
      if (mounted && requestVersion == _requestVersion) {
        setState(() {
          _isLoading = false;
          _isFetchingMore = false;
        });
      }
    }
  }

  void _openDetails(MyTournamentInfo tournament) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MyTournamentDetailsScreen(tournament: tournament),
      ),
    );
  }

  void _onCta(MyTournamentInfo tournament) {
    if (tournament.status == MyTournamentStatus.live) {
      final matchId = _liveMatchIds[tournament.id];
      if (matchId == null) {
        _openDetails(tournament);
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LiveMatchDetailScreen(matchId: matchId),
        ),
      );
      return;
    }
    _openDetails(tournament);
  }

  @override
  Widget build(BuildContext context) {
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
                    Text(
                      'My Tournaments',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (var i = 0; i <= _sports.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              i == 0
                                  ? 'All'
                                  : (_sports[i - 1]['name'] ?? 'Sport')
                                        .toString(),
                            ),
                            selected: _selectedSport == i,
                            selectedColor: AppColors.mintGreen,
                            labelStyle: TextStyle(
                              color: _selectedSport == i
                                  ? Colors.black
                                  : Colors.white,
                            ),
                            backgroundColor: const Color(0xFF1A2230),
                            onSelected: (_) {
                              setState(() => _selectedSport = i);
                              _fetchTournaments(isRefresh: true);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    for (final (status, label, _) in _tabs)
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _tab = status);
                            _fetchTournaments(isRefresh: true);
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Column(
                            children: [
                              Text(
                                label,
                                style: GoogleFonts.quicksand(
                                  color: _tab == status
                                      ? Colors.white
                                      : Colors.white54,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 2.5,
                                decoration: BoxDecoration(
                                  color: _tab == status
                                      ? const Color(0xFFFF8A1E)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : _items.isEmpty
                    ? RefreshIndicator(
                        onRefresh: () async =>
                            _fetchTournaments(isRefresh: true),
                        color: AppColors.mintGreen,
                        backgroundColor: const Color(0xFF161A24),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.3,
                            ),
                            Center(
                              child: Text(
                                _error ??
                                    'No ${_tab.name} $_sportLabel tournaments.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.quicksand(
                                  color: Colors.white54,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            if (_error != null)
                              Center(
                                child: TextButton(
                                  onPressed: () =>
                                      _fetchTournaments(isRefresh: true),
                                  child: const Text('Retry'),
                                ),
                              ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async =>
                            _fetchTournaments(isRefresh: true),
                        color: AppColors.mintGreen,
                        backgroundColor: const Color(0xFF161A24),
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                          itemCount: _items.length + (_isFetchingMore ? 1 : 0),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            if (index == _items.length) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              );
                            }
                            final tournament = _items[index];
                            return MyTournamentCard(
                              tournament: tournament,
                              onTap: () => _openDetails(tournament),
                              onCta: () => _onCta(tournament),
                            );
                          },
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
