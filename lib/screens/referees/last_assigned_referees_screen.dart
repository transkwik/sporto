import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:provider/provider.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
  final ScrollController _scrollController = ScrollController();
  late final _results = context.read<RefereeBookingProvider>().assigned();
  List<LastAssignedReferee> get _items => _results.items;
  int? get _total => _results.total;
  bool get _hasMore => _results.hasMore;
  bool get _loading => _results.loading;
  bool get _loaded => _results.loaded;
  String? get _error => _results.error;
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final pos = _scrollController.position;
      if (pos.pixels >= pos.maxScrollExtent - 200) _load();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load(refresh: true);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load({bool refresh = false}) =>
      _results.fetch(isRefresh: refresh);
  @override
  Widget build(BuildContext context) {
    context.watch<RefereeBookingProvider>();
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
          Center(child: CircularProgressIndicator(color: AppColors.mintGreen)),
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
