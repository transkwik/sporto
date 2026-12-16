import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';
import 'referee_booking_summary_screen.dart' show RefereeAvatar;
import 'referee_found_screen.dart';
import 'widgets/referee_venue_card.dart';

/// Payment for both flows.
///
/// * Quick Book: after paying, eligible referees nearby are notified.
/// * Browse: the chosen referee is booked.
class RefereePaymentScreen extends StatefulWidget {
  const RefereePaymentScreen({
    super.key,
    required this.draft,
    this.resume = false,
  });
  final bool resume;

  final RefereeBookingDraft draft;

  @override
  State<RefereePaymentScreen> createState() => _RefereePaymentScreenState();
}

class _RefereePaymentScreenState extends State<RefereePaymentScreen> {
  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _gold = Color(0xFFE3B34A);
  static const _card = Color(0xFF141820);

  int _tab = 1;
  bool _isPaying = false;

  bool get _isQuick => widget.draft.autoMatch;
  String get _method => ['CARD', 'UPI', 'WALLET'][_tab];

  Future<void> _pay() async {
    if (_isPaying) return;
    setState(() => _isPaying = true);

    // Processing / matching loader.
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (_) =>
          PopScope(canPop: false, child: _ProcessingDialog(isQuick: _isQuick)),
    );

    try {
      final currentDraft = widget.draft;
      final activeBooking = currentDraft.booking;
      if (activeBooking == null) {
        throw const FormatException(
          'Could not create the booking. Please try again.',
        );
      }

      final updatedReceipt = await context
          .read<RefereeBookingProvider>()
          .payBooking(activeBooking, _method);
      if (activeBooking.extensionOfBookingId != null || widget.resume) {
        if (!mounted) return;
        Navigator.pop(context);
        setState(() => _isPaying = false);
        Navigator.pop(context);
        return;
      }
      RefereeOfficial? assignedOfficial = currentDraft.official;
      if (assignedOfficial == null &&
          updatedReceipt.refereeName != null &&
          updatedReceipt.refereeId != null) {
        assignedOfficial = RefereeOfficial(
          id: updatedReceipt.refereeId!,
          name: updatedReceipt.refereeName!,
          sport: updatedReceipt.sportName ?? currentDraft.sport,
          experienceYears: null,
          level: 'Not found',
          rating: null,
          matches: null,
          feePerMatchLabel: updatedReceipt.refereeFeeLabel,
          photoUrl: updatedReceipt.refereePhoto,
        );
      }

      final bookedDraft = currentDraft.copyWith(
        booking: updatedReceipt,
        official: assignedOfficial,
        sportId: updatedReceipt.sportId ?? currentDraft.sportId,
        sport: updatedReceipt.sportName ?? currentDraft.sport,
        venueName: updatedReceipt.venueName ?? currentDraft.venueName,
        city: updatedReceipt.city ?? currentDraft.city,
        dateLabel: updatedReceipt.formattedDateLabel ?? currentDraft.dateLabel,
        timeLabel:
            updatedReceipt.formattedStartTimeLabel ?? currentDraft.timeLabel,
        durationLabel:
            updatedReceipt.formattedDurationLabel ?? currentDraft.durationLabel,
      );

      if (!mounted) return;
      Navigator.of(context).pop(); // close loader
      setState(() => _isPaying = false);

      // Clear the booking creation wizard stack so Back goes to Home.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => RefereeFoundScreen(draft: bookedDraft),
        ),
        (route) => route.isFirst,
      );
    } on FormatException catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // close loader
      setState(() => _isPaying = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // close loader
      setState(() => _isPaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment could not be completed. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final official = draft.official;
    final booking = draft.booking;
    final total = booking?.totalAmountLabel ?? 'Review before paying';
    final refereeLabel =
        booking?.refereeName ??
        booking?.selectedRefereeName ??
        (_isQuick ? 'To Be Assigned' : (official?.name ?? 'To Be Assigned'));

    return PopScope(
      canPop: !_isPaying,
      child: Scaffold(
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
                            onTap: _isPaying
                                ? () {}
                                : () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Payment',
                            style: GoogleFonts.quicksand(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (!_isQuick && official != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2A1638), Color(0xFF1A1228)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Referee',
                                style: GoogleFonts.quicksand(
                                  color: Colors.white54,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  RefereeAvatar(official: official, size: 52),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          official.name,
                                          style: GoogleFonts.quicksand(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          official.sport,
                                          style: GoogleFonts.quicksand(
                                            color: _mint,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    color: _mint,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      draft.location,
                                      style: GoogleFonts.quicksand(
                                        color: Colors.white70,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      else
                        RefereeVenueCard(draft: draft),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF252A33)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Referee',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    refereeLabel,
                                    textAlign: TextAlign.right,
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(
                                color: Color(0xFF2A3140),
                                height: 1,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  'Total Amount',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    total,
                                    textAlign: TextAlign.right,
                                    style: GoogleFonts.quicksand(
                                      color: _gold,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Select Your Payment Method',
                        style: GoogleFonts.quicksand(
                          color: Colors.white54,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final option in [
                            'Card (demo)',
                            'UPI (demo)',
                            'Wallet',
                          ].asMap().entries)
                            ChoiceChip(
                              label: Text(option.value),
                              selected: _tab == option.key,
                              onSelected: (_) =>
                                  setState(() => _tab = option.key),
                            ),
                        ],
                      ),
                      Text(
                        _tab == 2
                            ? 'This will debit your wallet.'
                            : 'Simulated payment. No bank charge.',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      if (booking != null) ...[
                        Text(
                          'Referee fee  ${booking.refereeFeeLabel}   ·   Platform fee  ${booking.platformFeeLabel}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        if (booking.formattedScheduledWindow != null)
                          Text(
                            '${booking.formattedScheduledWindow} · ${booking.timezone ?? 'UTC'}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                  child: GestureDetector(
                    onTap: booking?.payable == true ? _pay : null,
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
                        booking == null
                            ? 'Booking unavailable'
                            : booking.payable
                            ? 'Pay $total'
                            : 'Price or payment unavailable',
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
      ),
    );
  }
}

/// Loader shown while paying (and, for Quick Book, matching a referee).
class _ProcessingDialog extends StatelessWidget {
  const _ProcessingDialog({required this.isQuick});
  final bool isQuick;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 270,
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
            decoration: BoxDecoration(
              color: const Color(0xFF141820),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF252A33)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Color(0xFF3DDC97),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  isQuick ? 'Processing your request…' : 'Processing payment…',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isQuick
                      ? 'Checking your booking status…'
                      : 'Please wait while we confirm your booking.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
