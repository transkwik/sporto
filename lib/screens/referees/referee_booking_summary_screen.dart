import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:provider/provider.dart';
import '../../models/booking_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';
import 'referee_payment_screen.dart';
import 'widgets/referee_venue_card.dart';

/// Confirm Booking (Quick Book, referee "To Be Assigned") or
/// Booking Summary (Browse, a chosen referee). Both continue to Payment.
class RefereeBookingSummaryScreen extends StatefulWidget {
  const RefereeBookingSummaryScreen({super.key, required this.draft});

  final RefereeBookingDraft draft;

  @override
  State<RefereeBookingSummaryScreen> createState() => _SummaryState();
}

class _SummaryState extends State<RefereeBookingSummaryScreen> {
  RefereeBookingDraft? _created;
  bool _creating = false;
  RefereeBookingDraft get draft => _created ?? widget.draft;

  Future<void> _checkout() async {
    if (_creating || (draft.booking == null && quote == null)) return;
    setState(() => _creating = true);
    try {
      if (draft.booking == null) {
        _created = await context.read<RefereeBookingProvider>().createBooking(
          draft,
        );
        if (!mounted) return;
        final created = _created?.booking;
        if (created == null || !created.payable) {
          throw const FormatException(
            'Payment unavailable. Check My Bookings.',
          );
        }
        if (!context.read<RefereeBookingProvider>().matchesQuote(
          created,
          quote!,
        )) {
          throw const FormatException(
            'The price changed. Review the new amount before continuing.',
          );
        }
      }
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => RefereePaymentScreen(draft: draft)),
      );
    } on FormatException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Json? quote;
  String? quoteError;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && draft.booking == null) _quote();
    });
  }

  Future<void> _quote() async {
    setState(() => quoteError = null);
    try {
      final q = await context.read<RefereeBookingProvider>().readQuote(draft);
      if (mounted) setState(() => quote = q);
    } on FormatException catch (e) {
      if (mounted) setState(() => quoteError = e.message);
    }
  }

  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _gold = Color(0xFFE3B34A);
  static const _card = Color(0xFF141820);

  @override
  Widget build(BuildContext context) {
    final official = draft.official;
    final isQuick = draft.autoMatch || official == null;
    final booking = draft.booking;
    String price(String key) => amount(quote?[key], quote?['currency']) ?? '—';
    final total = booking?.totalAmountLabel ?? price('total_amount');
    final ready = booking?.payable ?? (quote != null);
    final locationText = draft.venueSubtitle.isNotEmpty
        ? draft.venueSubtitle
        : (booking?.city?.isNotEmpty == true
              ? booking!.city!
              : draft.venueTitle);

    return Scaffold(
      backgroundColor: _pageBg,
      body: ColoredBox(
        color: _pageBg,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  children: [
                    Row(
                      children: [
                        GlassBackButton(
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          isQuick ? 'Confirm Booking' : 'Booking Summary',
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (isQuick) ...[
                      RefereeVenueCard(draft: draft),
                      const SizedBox(height: 14),
                    ],

                    // Booking details card (matches Figma Confirm Booking & Booking Summary design)
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF252A33)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isQuick) ...[
                            Row(
                              children: [
                                const Icon(
                                  Icons.sports_cricket_rounded,
                                  color: _mint,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    booking?.sportName ?? draft.sport,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.quicksand(
                                      color: _mint,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const _MetaLabel('Referee'),
                            const SizedBox(height: 2),
                            _MetaValue(
                              '${official.name}${official.preferredCity?.isNotEmpty == true ? ' — ${official.preferredCity}' : ''}',
                            ),
                            const SizedBox(height: 12),
                            const _MetaLabel('Venue'),
                            const SizedBox(height: 2),
                            _MetaValue(booking?.venueName ?? draft.venueTitle),
                            const SizedBox(height: 12),
                          ],
                          const _MetaLabel('Location'),
                          const SizedBox(height: 2),
                          _MetaValue(locationText),
                          const SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF10141A),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _StatCell(
                                    label: 'Date',
                                    value:
                                        booking?.formattedDateLabel ??
                                        draft.dateLabel,
                                  ),
                                ),
                                const _StatDivider(),
                                Expanded(
                                  child: _StatCell(
                                    label: 'Start Time',
                                    value:
                                        booking?.formattedStartTimeLabel ??
                                        draft.timeLabel,
                                  ),
                                ),
                                const _StatDivider(),
                                Expanded(
                                  child: _StatCell(
                                    label: 'Duration',
                                    value:
                                        booking?.formattedDurationLabel ??
                                        draft.durationLabel,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Text.rich(
                              TextSpan(
                                text: 'Booking Type: ',
                                style: GoogleFonts.quicksand(
                                  color: Colors.white54,
                                  fontSize: 13,
                                ),
                                children: [
                                  TextSpan(
                                    text: booking != null
                                        ? booking.formattedBookingTypeLabel
                                        : draft.bookingTypeLabel,
                                    style: GoogleFonts.quicksand(
                                      color: _mint,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Info note
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A160C),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF6A5420)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.circle, size: 7, color: _gold),
                          const SizedBox(height: 6),
                          Text(
                            isQuick
                                ? 'This is a Quick Booking - your request goes out to eligible nearby referees after payment. The first to accept is assigned.'
                                : 'You have chosen ${official.name}. The referee is booked as soon as your payment succeeds.',
                            style: GoogleFonts.quicksand(
                              color: _gold,
                              fontSize: 13,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Payment breakdown
                    Text(
                      'Payment',
                      style: GoogleFonts.quicksand(
                        color: const Color(0xFF4EB4E8),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF252A33)),
                      ),
                      child: Column(
                        children: [
                          _PayRow(
                            'Referee Fee',
                            booking?.refereeFeeLabel ?? price('referee_fee'),
                          ),
                          const SizedBox(height: 10),
                          _PayRow(
                            'Platform Fee',
                            booking?.platformFeeLabel ?? price('platform_fee'),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(color: Color(0xFF2A3140), height: 1),
                          ),
                          Row(
                            children: [
                              Text(
                                'Booking total',
                                style: GoogleFonts.quicksand(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                total,
                                style: GoogleFonts.quicksand(
                                  color: _gold,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                child: !ready
                    ? Center(
                        child: quoteError != null
                            ? TextButton(
                                onPressed: _quote,
                                child: Text('$quoteError · Retry'),
                              )
                            : booking == null
                            ? const CircularProgressIndicator()
                            : const Text(
                                'Payment unavailable',
                                style: TextStyle(color: Colors.white70),
                              ),
                      )
                    : GestureDetector(
                        onTap: _creating ? null : _checkout,
                        child: Container(
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: AppColors.bannerGradient,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFFF7A1E,
                                ).withValues(alpha: 0.4),
                                blurRadius: 22,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Text(
                            _creating
                                ? 'Preparing booking…'
                                : 'Review payment · $total',
                            style: GoogleFonts.quicksand(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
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

/// Circular referee photo with an initials fallback (shared by booking screens).
class RefereeAvatar extends StatelessWidget {
  const RefereeAvatar({super.key, required this.official, this.size = 52});

  final RefereeOfficial official;
  final double size;

  @override
  Widget build(BuildContext context) {
    final parts = official.name.trim().split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'
        : official.name.isNotEmpty
        ? official.name[0]
        : 'R';
    final fallback = Container(
      width: size,
      height: size,
      color: const Color(0xFF2A241C),
      alignment: Alignment.center,
      child: Text(
        initials.toUpperCase(),
        style: GoogleFonts.quicksand(
          color: AppColors.amberAccent,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: official.photoUrl != null
          ? Image.network(
              official.photoUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          : fallback,
    );
  }
}

class _MetaLabel extends StatelessWidget {
  const _MetaLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.quicksand(color: Colors.white38, fontSize: 12),
    );
  }
}

class _MetaValue extends StatelessWidget {
  const _MetaValue(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.quicksand(
        color: Colors.white,
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.quicksand(color: Colors.white38, fontSize: 11.5),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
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
    return Container(width: 1, height: 44, color: const Color(0xFF2A3140));
  }
}

class _PayRow extends StatelessWidget {
  const _PayRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.quicksand(color: Colors.white54, fontSize: 13.5),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.quicksand(color: Colors.white70, fontSize: 13.5),
        ),
      ],
    );
  }
}
