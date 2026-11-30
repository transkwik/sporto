import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';
import 'referee_hub_screen.dart';

/// Final step after payment (design: "REFEREE FOUND!").
///
/// * Quick Book → "REFEREE FOUND!" (referee assigned, or "To Be Assigned").
/// * Browse     → "BOOKING CONFIRMED!" with the chosen referee.
///
/// The booking/payment screens are removed from the stack before this screen
/// is pushed, so every back action returns to Home.
class RefereeFoundScreen extends StatelessWidget {
  const RefereeFoundScreen({super.key, required this.draft});

  final RefereeBookingDraft draft;

  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _card = Color(0xFF161A22);
  static const _border = Color(0xFF242A34);
  static const _gold = Color(0xFFF0A93B);

  void _backToHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _viewMyBookings(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const RefereeHubScreen()),
      (route) => route.isFirst,
    );
  }

  /// "PENDING_PAYMENT" → "Pending Payment". Paid / confirmed → "Booking Confirmed".
  String _statusLabel(RefereeBookingReceipt? booking) {
    if (booking == null) return 'Booking Confirmed';
    final payment = booking.paymentStatus.toUpperCase();
    final status = (booking.displayStatus ?? booking.bookingStatus).toUpperCase();
    if (payment == 'PAID' ||
        payment == 'SUCCESS' ||
        status.contains('CONFIRMED') ||
        status.contains('SEARCHING') ||
        status.contains('ASSIGN')) {
      return 'Booking Confirmed';
    }
    return status
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0]}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  bool _isWarning(RefereeBookingReceipt? booking) {
    if (booking == null) return false;
    final s = '${booking.displayStatus ?? booking.bookingStatus} ${booking.paymentStatus}'
        .toUpperCase();
    return s.contains('EXPIRED') ||
        s.contains('CANCEL') ||
        s.contains('FAIL') ||
        s.contains('REFUND');
  }

  @override
  Widget build(BuildContext context) {
    final booking = draft.booking;
    final official = draft.official;
    final isQuick = draft.autoMatch;
    final sport = booking?.sportName ?? draft.sport;
    final bookingNumber = booking?.bookingNumber ?? 'Not found';
    final statusColor = _isWarning(booking) ? _gold : _mint;

    final location = draft.venueSubtitle.isNotEmpty
        ? '${booking?.venueName ?? draft.venueTitle}, ${draft.venueSubtitle}'
        : [
            booking?.venueName ?? draft.venueTitle,
            if ((booking?.city ?? draft.city).isNotEmpty)
              booking?.city ?? draft.city,
          ].join(', ');

    return PopScope(
      // Payment is done — never go back to the payment screen.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToHome(context);
      },
      child: Scaffold(
        backgroundColor: _pageBg,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: GlassBackButton(onTap: () => _backToHome(context)),
              ),
              const SizedBox(height: 22),

              // Hero card
              Container(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 30),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C2028),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 128,
                      height: 128,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E333C),
                        borderRadius: BorderRadius.circular(36),
                      ),
                      child: const Text('🎉', style: TextStyle(fontSize: 64)),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      isQuick ? 'REFEREE FOUND!' : 'BOOKING CONFIRMED!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Your registration for SPOTO Random $sport is confirmed.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.quicksand(
                        color: Colors.white54,
                        fontSize: 14.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Booking number + status
              _Card(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bookingNumber,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.quicksand(
                              color: Colors.white60,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            sport,
                            style: GoogleFonts.quicksand(
                              color: _mint,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _statusLabel(booking),
                      style: GoogleFonts.quicksand(
                        color: statusColor,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Referee
              _Card(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: official != null
                    ? Row(
                        children: [
                          _SquareAvatar(
                            name: official.name,
                            photoUrl: official.photoUrl,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  official.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white,
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      color: Color(0xFFFFC233),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 2),
                                    Flexible(
                                      child: Text(
                                        '${official.ratingDisplayLabel}  •  ${official.experienceYears} yrs  •  ${official.level}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.quicksand(
                                          color: Colors.white70,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${official.matches} ${official.matches == 1 ? 'match' : 'matches'}  •  ${official.shortDistanceLabel}',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white54,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF242A34),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.person_search_rounded,
                              color: _mint,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'To Be Assigned',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white,
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Your request has been sent to eligible nearby referees. The first to accept is assigned.',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white54,
                                    fontSize: 12.5,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 22),

              // Location + schedule
              _Card(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Location',
                      style: GoogleFonts.quicksand(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      location,
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F242D),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatCell(
                              label: 'Date',
                              value: booking?.formattedDateLabel ??
                                  draft.dateLabel,
                              align: CrossAxisAlignment.start,
                            ),
                          ),
                          const _StatDivider(),
                          Expanded(
                            child: _StatCell(
                              label: 'Start Time',
                              value: booking?.formattedStartTimeLabel ??
                                  draft.timeLabel,
                              align: CrossAxisAlignment.start,
                            ),
                          ),
                          const _StatDivider(),
                          Expanded(
                            child: _StatCell(
                              label: 'Duration',
                              value: booking?.formattedDurationLabel ??
                                  draft.durationLabel,
                              align: CrossAxisAlignment.end,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: Text.rich(
                        TextSpan(
                          text: 'Booking Type: ',
                          style: GoogleFonts.quicksand(
                            color: Colors.white54,
                            fontSize: 13.5,
                          ),
                          children: [
                            TextSpan(
                              text: booking != null
                                  ? booking.formattedBookingTypeLabel
                                  : draft.bookingTypeLabel,
                              style: GoogleFonts.quicksand(
                                color: _mint,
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
              const SizedBox(height: 34),

              // View My Bookings
              Center(
                child: GestureDetector(
                  onTap: () => _viewMyBookings(context),
                  child: Container(
                    width: 296,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _gold, width: 1.3),
                    ),
                    child: Text(
                      'View My Bookings',
                      style: GoogleFonts.quicksand(
                        color: _gold,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Back to Home
              Center(
                child: GestureDetector(
                  onTap: () => _backToHome(context),
                  child: Container(
                    width: 188,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F242D),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _border),
                    ),
                    child: Text(
                      'Back to Home',
                      style: GoogleFonts.quicksand(
                        color: Colors.white70,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

class _Card extends StatelessWidget {
  const _Card({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: RefereeFoundScreen._card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RefereeFoundScreen._border),
      ),
      child: child,
    );
  }
}

/// Rounded-square referee photo with an initials fallback.
class _SquareAvatar extends StatelessWidget {
  const _SquareAvatar({required this.name, this.photoUrl});

  final String name;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'
        : (name.isNotEmpty ? name[0] : 'R');
    final fallback = Container(
      width: 56,
      height: 56,
      color: const Color(0xFF2A241C),
      alignment: Alignment.center,
      child: Text(
        initials.toUpperCase(),
        style: GoogleFonts.quicksand(
          color: const Color(0xFFF0A93B),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: photoUrl != null && photoUrl!.isNotEmpty
          ? Image.network(
              photoUrl!,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          : fallback,
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    required this.align,
  });

  final String label;
  final String value;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Text(
            label,
            style: GoogleFonts.quicksand(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 34, color: const Color(0xFF353B46));
  }
}
