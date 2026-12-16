import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
  int _sort = 0;
  late final _results = context.read<RefereeBookingProvider>().officials(
    widget.draft,
  );
  List<RefereeOfficial> get _items => _results.items;
  bool get _isInitialLoading => !_results.loaded || _results.isLoading;
  bool get _isLoadingMore => _results.isFetchingMore;
  String? get _error => _results.error;
  int? get _totalCount => _results.total;
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchPage(reset: true);
    });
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

  Future<void> _fetchPage({bool reset = false}) =>
      _results.fetch(isRefresh: reset);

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
          final r = (b.rating ?? -1).compareTo(a.rating ?? -1);
          return r != 0
              ? r
              : (b.experienceYears ?? -1).compareTo(a.experienceYears ?? -1);
        });
      case 2:
        list.sort((a, b) => distOrMax(a).compareTo(distOrMax(b)));
      case 3:
        list.sort((a, b) => price(a).compareTo(price(b)));
      default:
        // Best match: available first, then rating, then experience, then distance.
        list.sort((a, b) {
          if ((a.available == true) != (b.available == true)) {
            return a.available == true ? -1 : 1;
          }
          final r = (b.rating ?? -1).compareTo(a.rating ?? -1);
          if (r != 0) return r;
          final exp = (b.experienceYears ?? -1).compareTo(
            a.experienceYears ?? -1,
          );
          if (exp != 0) return exp;
          return distOrMax(a).compareTo(distOrMax(b));
        });
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    context.watch<RefereeBookingProvider>();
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
