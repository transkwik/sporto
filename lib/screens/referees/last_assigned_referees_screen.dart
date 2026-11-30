import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';
import 'referee_booking_details_screen.dart';
import 'widgets/last_assigned_referee_card.dart';

/// "View all" for Last Assigned — paginated `referee-booking/last-assigned`
/// with pull-to-refresh.
class LastAssignedRefereesScreen extends StatefulWidget {
  const LastAssignedRefereesScreen({super.key});

  @override
  State<LastAssignedRefereesScreen> createState() =>
      _LastAssignedRefereesScreenState();
}

class _LastAssignedRefereesScreenState
    extends State<LastAssignedRefereesScreen> {
  static const int _perPage = 20;

  final ScrollController _scrollController = ScrollController();
  final List<LastAssignedReferee> _items = [];
  int _page = 0;
  int? _total;
  bool _hasMore = true;
  bool _loading = false;
  bool _loaded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final pos = _scrollController.position;
      if (pos.pixels >= pos.maxScrollExtent - 200) _load();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(refresh: true));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  static int _toInt(dynamic v, int fallback) =>
      int.tryParse(v?.toString() ?? '') ?? fallback;

  Future<void> _load({bool refresh = false}) async {
    if (_loading) return;
    if (!refresh && (!_hasMore || !_loaded)) return;

    setState(() {
      _loading = true;
      if (refresh) _error = null;
    });
    final nextPage = refresh ? 1 : _page + 1;

    try {
      final response = await UserApis().getLastAssignedReferees(
        page: nextPage,
        perPage: _perPage,
      );
      if (!mounted) return;

      if (response is! Map || response['success'] != true) {
        final msg = response is Map
            ? (response['message'] ?? response['error'])?.toString()
            : null;
        setState(() {
          _error = (msg != null && msg.trim().isNotEmpty)
              ? msg.trim()
              : 'Could not load referees. Please try again.';
          _loading = false;
          _loaded = true;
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
          .toList();
      final currentPage = _toInt(data['current_page'], nextPage);
      final lastPage = _toInt(data['last_page'], currentPage);

      setState(() {
        if (refresh) _items.clear();
        final ids = _items.map((e) => e.assignmentId).toSet();
        _items.addAll(parsed.where((e) => ids.add(e.assignmentId)));
        _page = currentPage;
        _total = int.tryParse(data['total']?.toString() ?? '');
        _hasMore = data['next_page_url'] != null && currentPage < lastPage;
        _error = null;
        _loading = false;
        _loaded = true;
      });
    } catch (e) {
      log('Last assigned error: $e', name: 'LAST_ASSIGNED');
      if (!mounted) return;
      setState(() {
        _error = 'Could not load referees. Please try again.';
        _loading = false;
        _loaded = true;
      });
    }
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
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _total != null
                            ? 'Last Assigned ($_total)'
                            : 'Last Assigned',
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.mintGreen,
                  backgroundColor: const Color(0xFF141820),
                  onRefresh: () => _load(refresh: true),
                  child: _body(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body() {
    Widget message(IconData icon, String text, {bool retry = false}) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          Icon(icon, color: Colors.white30, size: 34),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.quicksand(color: Colors.white54, fontSize: 13.5),
          ),
          if (retry) ...[
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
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
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }

    if (!_loaded || (_loading && _items.isEmpty)) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 140),
          Center(
            child: CircularProgressIndicator(color: AppColors.mintGreen),
          ),
        ],
      );
    }
    if (_error != null && _items.isEmpty) {
      return message(Icons.wifi_off_rounded, _error!, retry: true);
    }
    if (_items.isEmpty) {
      return message(
        Icons.person_off_outlined,
        'No referees assigned yet.\nPull down to refresh.',
      );
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: _items.length + 1,
      itemBuilder: (context, index) {
        if (index < _items.length) {
          final item = _items[index];
          return LastAssignedRefereeCard(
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
          );
        }
        // Footer: loader / load more / end.
        if (_loading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.mintGreen,
                ),
              ),
            ),
          );
        }
        if (_hasMore) {
          return Center(
            child: TextButton(
              onPressed: _load,
              child: Text(
                'Load more',
                style: GoogleFonts.quicksand(
                  color: AppColors.infoBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        }
        return const SizedBox(height: 8);
      },
    );
  }
}

