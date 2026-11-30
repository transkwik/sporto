import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';
import 'referee_detail_screen.dart';
import 'widgets/referee_assignment_card.dart';
import 'widgets/referee_venue_card.dart';

/// Browse flow: Schedule → Choose Referee → Referee Profile.
class RefereeChooseListScreen extends StatefulWidget {
  const RefereeChooseListScreen({super.key, required this.draft});

  final RefereeBookingDraft draft;

  @override
  State<RefereeChooseListScreen> createState() =>
      _RefereeChooseListScreenState();
}

class _RefereeChooseListScreenState extends State<RefereeChooseListScreen> {
  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _sorts = ['Best Match', 'Top Rated', 'Closest', 'Lowest Price'];

  final ScrollController _scrollController = ScrollController();
  final List<RefereeOfficial> _items = <RefereeOfficial>[];

  int _sort = 0;
  int _currentPage = 0;
  bool _hasMore = true;
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  int? _totalCount;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchPage(reset: true);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 220) {
      _fetchPage();
    }
  }

  Future<void> _fetchPage({bool reset = false}) async {
    if (reset) {
      setState(() {
        _isInitialLoading = true;
        _isLoadingMore = false;
        _error = null;
        _currentPage = 0;
        _hasMore = true;
      });
    } else {
      if (_isInitialLoading || _isLoadingMore || !_hasMore) return;
      setState(() => _isLoadingMore = true);
    }

    final nextPage = _currentPage + 1;
    try {
      final payload = widget.draft.copyWith(autoMatch: false).toBookingPayload();
      final res = await UserApis().getAvailableReferees(
        payload,
        page: nextPage,
      );
      if (!mounted) return;

      if (res is! Map || res['success'] != true || res['data'] is! Map) {
        String? msg;
        if (res is Map) {
          final errors = res['errors'];
          if (errors is Map && errors.values.isNotEmpty) {
            final first = errors.values.first;
            if (first is List && first.isNotEmpty) {
              msg = first.first?.toString();
            } else if (first != null) {
              msg = first.toString();
            }
          }
          msg ??= (res['message'] ?? res['error'])?.toString();
        }
        setState(() {
          _isInitialLoading = false;
          _isLoadingMore = false;
          if (reset) {
            _error = msg?.trim().isNotEmpty == true
                ? msg!.trim()
                : 'Could not load available referees.';
          }
        });
        return;
      }

      final pageMap = Map<String, dynamic>.from(res['data'] as Map);
      final rawList = pageMap['data'];
      final parsed = <RefereeOfficial>[];
      if (rawList is List) {
        for (final item in rawList) {
          final official = RefereeOfficial.tryParse(
            item,
            fallbackSport: widget.draft.sport,
          );
          if (official != null) parsed.add(official);
        }
      }

      final currentPage =
          int.tryParse(pageMap['current_page']?.toString() ?? '') ?? nextPage;
      final lastPage =
          int.tryParse(pageMap['last_page']?.toString() ?? '') ?? currentPage;
      final nextUrl = pageMap['next_page_url']?.toString();
      final total = int.tryParse(pageMap['total']?.toString() ?? '');

      setState(() {
        if (reset) _items.clear();
        final existingIds = _items.map((e) => e.id).toSet();
        for (final o in parsed) {
          if (existingIds.add(o.id)) _items.add(o);
        }
        _currentPage = currentPage;
        _totalCount = total ?? _items.length;
        _hasMore =
            currentPage < lastPage ||
            (nextUrl != null && nextUrl.isNotEmpty && nextUrl != 'null');
        _isInitialLoading = false;
        _isLoadingMore = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isInitialLoading = false;
        _isLoadingMore = false;
        if (reset) {
          _error = 'Could not load available referees. Tap to retry.';
        }
      });
    }
  }

  List<RefereeOfficial> get _sortedOfficials {
    final list = List<RefereeOfficial>.from(_items);

    int price(RefereeOfficial o) => RefereeBookingDraft.parseRupees(
      o.totalAmountLabel ??
          o.refereeFeeLabel ??
          (widget.draft.hourly ? o.hourlyFeeLabel : o.dailyFeeLabel),
    );

    double distOrMax(RefereeOfficial o) => o.nullableDistanceKm ?? 999999.0;

    switch (_sort) {
      case 1:
        list.sort((a, b) {
          final r = b.rating.compareTo(a.rating);
          return r != 0 ? r : b.experienceYears.compareTo(a.experienceYears);
        });
      case 2:
        list.sort((a, b) => distOrMax(a).compareTo(distOrMax(b)));
      case 3:
        list.sort((a, b) => price(a).compareTo(price(b)));
      default:
        // Best match: available first, then rating, then experience, then distance.
        list.sort((a, b) {
          if (a.available != b.available) return a.available ? -1 : 1;
          final r = b.rating.compareTo(a.rating);
          if (r != 0) return r;
          final exp = b.experienceYears.compareTo(a.experienceYears);
          if (exp != 0) return exp;
          return distOrMax(a).compareTo(distOrMax(b));
        });
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final officials = _sortedOfficials;
    return Scaffold(
      backgroundColor: _pageBg,
      body: ColoredBox(
        color: _pageBg,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 10),
                    Text(
                      'Your Sponsorship',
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
                child: RefreshIndicator(
                  color: AppColors.amberAccent,
                  backgroundColor: const Color(0xFF141820),
                  onRefresh: () => _fetchPage(reset: true),
                  child: ListView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      RefereeVenueCard(
                        draft: widget.draft,
                        footer:
                            '${widget.draft.dateLabel}  •  ${widget.draft.timeRangeLabel}  •  ${widget.draft.durationLabel}',
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _totalCount != null && _totalCount! > 0
                            ? 'Choose Referee ($_totalCount)'
                            : 'Choose Referee',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.quicksand(
                          color: const Color(0xFF4EB4E8),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 34,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _sorts.length + 1,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Center(
                                child: Text(
                                  'Sort By',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white38,
                                    fontSize: 12.5,
                                  ),
                                ),
                              );
                            }
                            final i = index - 1;
                            final selected = _sort == i;
                            return GestureDetector(
                              onTap: () => setState(() => _sort = i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? _mint
                                      : const Color(0xFF1A1F28),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  _sorts[i],
                                  style: GoogleFonts.quicksand(
                                    color: selected
                                        ? Colors.black
                                        : Colors.white70,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_isInitialLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: SizedBox(
                              width: 26,
                              height: 26,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.amberAccent,
                              ),
                            ),
                          ),
                        )
                      else if (_error != null && officials.isEmpty)
                        GestureDetector(
                          onTap: () => _fetchPage(reset: true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 32,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF141820),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFF252A33),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Column(
                              children: [
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white60,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Tap to Retry',
                                  style: GoogleFonts.quicksand(
                                    color: const Color(0xFF4EB4E8),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (officials.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 36,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141820),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF252A33)),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'No available referees found for this slot.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.quicksand(
                              color: Colors.white54,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else ...[
                        for (final official in officials)
                          RefereeOfficialCard(
                            official: official,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => RefereeDetailScreen(
                                    official: official,
                                    draft: widget.draft,
                                  ),
                                ),
                              );
                            },
                          ),
                        if (_isLoadingMore)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: AppColors.amberAccent,
                                ),
                              ),
                            ),
                          ),
                      ],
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
