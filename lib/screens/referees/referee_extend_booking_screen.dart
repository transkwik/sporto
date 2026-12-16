import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';

/// Screen 1 of the Extend Booking flow (`POST referee-booking/{id}/extend`).
class RefereeExtendBookingScreen extends StatefulWidget {
  const RefereeExtendBookingScreen({super.key, required this.booking});

  final RefereeBookingReceipt booking;

  @override
  State<RefereeExtendBookingScreen> createState() =>
      _RefereeExtendBookingScreenState();
}

class _RefereeExtendBookingScreenState
    extends State<RefereeExtendBookingScreen> {
  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _gold = Color(0xFFF0B429);
  static const _pink = Color(0xFFE056C1);

  int _extraHours = 1;
  bool _isSubmitting = false;
  RefereeBookingReceipt get _b => widget.booking;
  Future<void> _proceedToPayment() async {
    if (_isSubmitting || _b.extensionOfBookingId != null) return;
    setState(() => _isSubmitting = true);
    try {
      final child = await context.read<RefereeBookingProvider>().extend(
        _b.id,
        _extraHours,
      );
      if (!mounted) return;
      Navigator.of(context).pop(child);
    } on FormatException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final refName =
        _b.refereeName ??
        _b.selectedRefereeName ??
        (_b.refereeAssignmentPending ? 'To Be Assigned' : 'No data');
    final sport = _b.sportName ?? 'No data';
    final statusText = _ExtendStatusHelper.label(_b);
    final statusColor = _ExtendStatusHelper.color(_b);

    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        backgroundColor: _pageBg,
        body: ColoredBox(
          color: _pageBg,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Row(
                    children: [
                      GlassBackButton(
                        onTap: _isSubmitting
                            ? () {}
                            : () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Extend Booking',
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
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    children: [
                      const _ExtendStepperBar(activeStep: 1),
                      const SizedBox(height: 14),

                      // Referee Card
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF281534), Color(0xFF191224)],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF3E224F)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Referee  •  ${_b.bookingNumber.isNotEmpty ? _b.bookingNumber : 'No data'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white54,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 13,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  statusText,
                                  style: GoogleFonts.quicksand(
                                    color: statusColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                _ExtendRefereeAvatar(
                                  name: refName,
                                  photoUrl:
                                      _b.refereePhoto ??
                                      _b.selectedRefereePhoto,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        refName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.quicksand(
                                          color: _pink,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        sport,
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
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Scheduled Details Card
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF171612),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF5A4824)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Scheduled Details',
                              style: GoogleFonts.quicksand(
                                color: Colors.white54,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _KeyValueRow(
                              label: 'Date',
                              value: _b.formattedDateLabel ?? 'No data',
                            ),
                            const SizedBox(height: 6),
                            _KeyValueRow(
                              label: 'Start Time',
                              value: _b.formattedStartTimeLabel ?? 'No data',
                            ),
                            const SizedBox(height: 6),
                            _KeyValueRow(
                              label: 'Booking',
                              value: _b.formattedDurationLabel ?? 'No data',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      const Text(
                        'How many extra hours?',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        children: [
                          for (int h = 1; h <= 12; h++)
                            ChoiceChip(
                              label: Text('$h h'),
                              selected: h == _extraHours,
                              selectedColor: _gold,
                              onSelected: _isSubmitting
                                  ? null
                                  : (_) => setState(() => _extraHours = h),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'The referee’s availability and current rate will be checked. Review the separate booking and its price before paying. The referee must accept the extension.',
                        style: TextStyle(color: Colors.white70, height: 1.5),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                  child: GestureDetector(
                    onTap: _proceedToPayment,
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
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Create and review extension',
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

class _ExtendStepperBar extends StatelessWidget {
  const _ExtendStepperBar({required this.activeStep});

  final int activeStep;

  static const _gold = Color(0xFFF0B429);

  @override
  Widget build(BuildContext context) {
    Widget step(int num, String label) {
      final active = activeStep >= num;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? _gold : Colors.transparent,
              shape: BoxShape.circle,
              border: active ? null : Border.all(color: Colors.white38),
            ),
            child: Text(
              '$num',
              style: GoogleFonts.quicksand(
                color: active ? Colors.black : Colors.white54,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.quicksand(
              color: active ? _gold : Colors.white38,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF18141E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2D2238)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          step(1, 'Hours'),
          Icon(
            Icons.arrow_forward_rounded,
            size: 13,
            color: activeStep >= 2 ? _gold : Colors.white24,
          ),
          step(2, 'Review'),
          const Icon(
            Icons.arrow_forward_rounded,
            size: 13,
            color: Colors.white24,
          ),
          step(3, 'Payment'),
        ],
      ),
    );
  }
}

class _ExtendRefereeAvatar extends StatelessWidget {
  const _ExtendRefereeAvatar({required this.name, this.photoUrl});

  final String name;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final parts = trimmed.split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.elementAt(1)[0]}'
        : (trimmed.isNotEmpty ? trimmed[0] : 'R');

    final fallback = Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      color: const Color(0xFF2A241C),
      child: Text(
        initials.toUpperCase(),
        style: GoogleFonts.quicksand(
          color: AppColors.amberAccent,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    final url = photoUrl?.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: url != null && url.isNotEmpty
          ? Image.network(
              url,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          : fallback,
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ExtendStatusHelper {
  static String titleCase(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return 'No data';
    if (s.contains(' ') || s != s.toUpperCase()) return s;
    return s
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0]}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  static String label(RefereeBookingReceipt b) =>
      titleCase(b.displayStatus ?? b.bookingStatus);

  static Color color(RefereeBookingReceipt b) {
    final s = '${b.displayStatus ?? b.bookingStatus} ${b.paymentStatus}'
        .toUpperCase();
    if (s.contains('EXPIRED') ||
        s.contains('CANCEL') ||
        s.contains('FAIL') ||
        s.contains('REJECT')) {
      return const Color(0xFFE35A4A);
    }
    if (s.contains('ONGOING') ||
        s.contains('IN_PROGRESS') ||
        s.contains('STARTED')) {
      return AppColors.infoBlue;
    }
    return AppColors.mintGreen;
  }
}
