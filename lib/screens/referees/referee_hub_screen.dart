import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/screens/referees/referee_sport_location_screen.dart';
import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';
import 'last_assigned_referees_screen.dart';
import 'referee_booking_details_screen.dart';
import 'widgets/last_assigned_referee_card.dart';
import 'widgets/referee_booking_card.dart';

/// Bookings hub: the user's referee bookings (from `referee-booking/list`)
/// grouped by status, plus last assigned officials.
class RefereeHubScreen extends StatefulWidget {
  const RefereeHubScreen({super.key});

  @override
  State<RefereeHubScreen> createState() => _RefereeHubScreenState();
}

/// One status tab → the API `filter` value.
class _BookingTab {
  const _BookingTab(this.filter, this.label, this.color);
  final String filter;
  final String label;
  final Color color;
}

/// Bookings loaded for one filter (with pagination state).
class _FilterState {
  final List<RefereeBookingReceipt> items = [];
  int page = 0;
  bool hasMore = true;
  bool loading = false;
  bool loaded = false;
  String? error;
}

class _RefereeHubScreenState extends State<RefereeHubScreen> {
  static const int _perPage = 20;

  static const _tabs = [
    _BookingTab('all', 'All', AppColors.mintGreen),
    _BookingTab('upcoming', 'Upcoming', AppColors.mintGreen),
    _BookingTab('ongoing', 'Ongoing', AppColors.infoBlue),
    _BookingTab('completed', 'Completed', AppColors.mintGreen),
    _BookingTab('cancelled', 'Cancelled', Color(0xFFE35A4A)),
  ];

  final ScrollController _scrollController = ScrollController();
  final Map<String, _FilterState> _states = {
    for (final t in _tabs) t.filter: _FilterState(),
  };

  /// `data.counts` from the API, e.g. {all: 9, upcoming: 2, ...}.
  Map<String, int> _counts = {};
  int _tab = 0;

  // Last Assigned preview (first 3 from `referee-booking/last-assigned`).
  static const int _lastAssignedPreview = 3;
  List<LastAssignedReferee> _lastAssigned = [];
  int _lastAssignedTotal = 0;
  bool _lastAssignedLoading = false;
  bool _lastAssignedLoaded = false;
  String? _lastAssignedError;

  String get _filter => _tabs[_tab].filter;
  _FilterState get _current => _states[_filter]!;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load(refresh: true);
      _loadLastAssigned();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) _load();
  }

  static int _toInt(dynamic v, [int fallback = 0]) =>
      int.tryParse(v?.toString() ?? '') ?? fallback;

  static String _errorFrom(dynamic response) {
    if (response is Map) {
      final msg = (response['message'] ?? response['error'])?.toString().trim();
      if (msg != null && msg.isNotEmpty) return msg;
    }
    return 'Could not load your bookings. Please try again.';
  }

  /// Loads the next page for the selected tab, or the first page when
  /// [refresh] is true (pull-to-refresh / first open / after a new booking).
  Future<void> _load({bool refresh = false}) async {
    final filter = _filter;
    final state = _states[filter]!;
    if (state.loading) return;
    if (!refresh && (!state.hasMore || !state.loaded)) return;

    setState(() {
      state.loading = true;
      if (refresh) state.error = null;
    });

    final nextPage = refresh ? 1 : state.page + 1;
    try {
      final response = await UserApis().getRefereeBookings(
        filter: filter,
        page: nextPage,
        perPage: _perPage,
      );
      if (!mounted) return;

      if (response is! Map || response['success'] != true) {
        setState(() {
          state.error = _errorFrom(response);
          state.loading = false;
          state.loaded = true;
        });
        return;
      }

      final data = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'] as Map)
          : <String, dynamic>{};
      final rawList = data['data'] is List ? data['data'] as List : const [];

      final parsed = <RefereeBookingReceipt>[];
      for (final item in rawList) {
        if (item is! Map) continue;
        try {
          parsed.add(
            RefereeBookingReceipt.fromJson(Map<String, dynamic>.from(item)),
          );
        } catch (e) {
          log('Skipped invalid referee booking: $e', name: 'REFEREE_BOOKINGS');
        }
      }

      final counts = data['counts'];
      final currentPage = _toInt(data['current_page'], nextPage);
      final lastPage = _toInt(data['last_page'], currentPage);

      setState(() {
        if (counts is Map) {
          _counts = {
            for (final e in counts.entries)
              e.key.toString(): _toInt(e.value),
          };
        } else if (data['total'] != null) {
          _counts[filter] = _toInt(data['total']);
        }
        if (refresh) state.items.clear();
        // Avoid duplicates if the list shifted between pages.
        final ids = state.items.map((b) => b.id).toSet();
        state.items.addAll(parsed.where((b) => ids.add(b.id)));
        state.page = currentPage;
        state.hasMore =
            data['next_page_url'] != null && currentPage < lastPage;
        state.error = null;
        state.loading = false;
        state.loaded = true;
      });
    } catch (e) {
      log('Referee bookings error: $e', name: 'REFEREE_BOOKINGS');
      if (!mounted) return;
      setState(() {
        state.error = 'Could not load your bookings. Please try again.';
        state.loading = false;
        state.loaded = true;
      });
    }
  }

  void _selectTab(int index) {
    if (index == _tab) return;
    setState(() => _tab = index);
    if (!_current.loaded) _load(refresh: true);
  }

  /// Refreshes every tab that was already opened, starting with the current one.
  Future<void> _refreshAll() async {
    for (final entry in _states.entries) {
      if (entry.key != _filter && entry.value.loaded) {
        entry.value
          ..items.clear()
          ..page = 0
          ..hasMore = true
          ..loaded = false;
      }
    }
    await Future.wait([_load(refresh: true), _loadLastAssigned()]);
  }

  /// Loads page 1 of last-assigned and keeps the first [_lastAssignedPreview].
  Future<void> _loadLastAssigned() async {
    if (_lastAssignedLoading) return;
    setState(() {
      _lastAssignedLoading = true;
      _lastAssignedError = null;
    });
    try {
      final response = await UserApis().getLastAssignedReferees(
        page: 1,
        perPage: _lastAssignedPreview,
      );
      if (!mounted) return;
      if (response is! Map || response['success'] != true) {
        setState(() {
          _lastAssignedError = _errorFrom(response);
          _lastAssignedLoading = false;
          _lastAssignedLoaded = true;
        });
        return;
      }
      final data = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'] as Map)
          : <String, dynamic>{};
      final rawList = data['data'] is List ? data['data'] as List : const [];
      final parsed = rawList
          .map(LastAssignedReferee.tryParse)
          .whereType<LastAssignedReferee>()
          .take(_lastAssignedPreview)
          .toList();
      setState(() {
        _lastAssigned = parsed;
        _lastAssignedTotal = _toInt(data['total'], parsed.length);
        _lastAssignedLoading = false;
        _lastAssignedLoaded = true;
      });
    } catch (e) {
      log('Last assigned error: $e', name: 'LAST_ASSIGNED');
      if (!mounted) return;
      setState(() {
        _lastAssignedError = 'Could not load referees. Please try again.';
        _lastAssignedLoading = false;
        _lastAssignedLoaded = true;
      });
    }
  }

  Future<void> _openLastAssignedAll() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LastAssignedRefereesScreen()),
    );
  }

  Future<void> _bookNow() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RefereeSportLocationScreen()),
    );
    if (mounted) _refreshAll();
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
          child: RefreshIndicator(
            color: AppColors.mintGreen,
            backgroundColor: const Color(0xFF141820),
            onRefresh: _refreshAll,
            child: ListView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _header(),
                const SizedBox(height: 18),
                _bookNowBanner(),
                const SizedBox(height: 16),
                _bookingsPanel(),
                const SizedBox(height: 22),
                _lastAssignedHeader(),
                const SizedBox(height: 12),
                _lastAssignedBody(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: GlassBackButton(onTap: () => Navigator.of(context).pop()),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Book A Referee',
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Certified officials for your next match.',
                style: GoogleFonts.quicksand(
                  color: Colors.white54,
                  fontSize: 12.5,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bookNowBanner() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0C43D),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tournament',
                  style: GoogleFonts.quicksand(
                    color: Colors.black54,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Book A Referee',
                  style: GoogleFonts.quicksand(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _bookNow,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                'Book Now',
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookingsPanel() {
    final state = _current;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF3A4A28).withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _tabs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final tab = _tabs[i];
                final count = _counts[tab.filter];
                return _StatusChip(
                  label: count != null ? '${tab.label} ($count)' : tab.label,
                  selected: _tab == i,
                  selectedColor: tab.color,
                  onTap: () => _selectTab(i),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          _bookingsBody(state),
        ],
      ),
    );
  }

  Widget _bookingsBody(_FilterState state) {
    // First load for this tab.
    if (!state.loaded || (state.loading && state.items.isEmpty)) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: AppColors.mintGreen,
            ),
          ),
        ),
      );
    }

    // Error with nothing to show.
    if (state.error != null && state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: Colors.white38,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              state.error!,
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _load(refresh: true),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A3038),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            const Icon(
              Icons.event_busy_rounded,
              color: Colors.white30,
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(
              'No ${_tabs[_tab].label.toLowerCase()} bookings.',
              style: GoogleFonts.quicksand(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(
              'Pull down to refresh.',
              style: GoogleFonts.quicksand(color: Colors.white30, fontSize: 11.5),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        ...state.items.map(
          (b) => RefereeBookingCard(
            booking: b,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RefereeBookingDetailsScreen(
                    bookingId: b.bookingId ?? b.id,
                    initialBooking: b,
                  ),
                ),
              );
              if (mounted) _load(refresh: true);
            },
          ),
        ),
        if (state.loading)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.mintGreen,
              ),
            ),
          )
        else if (state.hasMore)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: _load,
              child: Text(
                'Load more',
                style: GoogleFonts.quicksand(
                  color: AppColors.infoBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _lastAssignedHeader() {
    return Row(
      children: [
        Text(
          _lastAssignedTotal > 0
              ? 'Last Assigned ($_lastAssignedTotal)'
              : 'Last Assigned',
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        if (_lastAssigned.isNotEmpty)
          GestureDetector(
            onTap: _openLastAssignedAll,
            child: Row(
            children: [
              Text(
                'View all',
                style: GoogleFonts.quicksand(
                  color: AppColors.infoBlue,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.infoBlue,
                size: 18,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// First 3 last-assigned referees (loader / error / empty handled).
  Widget _lastAssignedBody() {
    if (!_lastAssignedLoaded ||
        (_lastAssignedLoading && _lastAssigned.isEmpty)) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: AppColors.mintGreen,
            ),
          ),
        ),
      );
    }

    if (_lastAssignedError != null && _lastAssigned.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              _lastAssignedError!,
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(color: Colors.white54, fontSize: 13),
            ),
            TextButton(
              onPressed: _loadLastAssigned,
              child: Text(
                'Retry',
                style: GoogleFonts.quicksand(
                  color: AppColors.infoBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_lastAssigned.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          color: const Color(0xFF141820),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Text(
          'No referees assigned yet.',
          textAlign: TextAlign.center,
          style: GoogleFonts.quicksand(color: Colors.white54, fontSize: 13),
        ),
      );
    }

    return Column(
      children: _lastAssigned
          .map(
            (item) => LastAssignedRefereeCard(
              item: item,
              onTap: item.bookingId == null
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RefereeBookingDetailsScreen(
                            bookingId: item.bookingId!,
                          ),
                        ),
                      );
                    },
            ),
          )
          .toList(),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? selectedColor : const Color(0xFF1E232C),
          borderRadius: BorderRadius.circular(12),
          border: selected ? null : Border.all(color: AppColors.glassBorder),
        ),
        child: Text(
          label,
          style: GoogleFonts.quicksand(
            color: selected ? Colors.black : Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
