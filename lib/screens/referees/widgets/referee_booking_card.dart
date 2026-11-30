import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/referee_info.dart';

/// One booking row on the "Book A Referee" hub, built from the
/// `referee-booking/list` API item ([RefereeBookingReceipt]).
class RefereeBookingCard extends StatelessWidget {
  const RefereeBookingCard({super.key, required this.booking, this.onTap});

  final RefereeBookingReceipt booking;
  final VoidCallback? onTap;

  static const _orange = Color(0xFFFF8A4C);
  static const _red = Color(0xFFE35A4A);
  static const _gold = Color(0xFFF0B429);

  String get _rawStatus =>
      (booking.displayStatus ?? booking.bookingStatus).trim();

  /// "EXPIRED" → "Expired", "Finding Referee" stays as is.
  String get _statusLabel {
    final raw = _rawStatus;
    if (raw.isEmpty) return 'No data';
    if (raw.contains(' ') || raw != raw.toUpperCase()) return raw;
    return raw
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0]}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  Color get _statusColor {
    final s = '$_rawStatus ${booking.bookingStatus}'.toUpperCase();
    if (s.contains('EXPIRED') ||
        s.contains('CANCEL') ||
        s.contains('FAIL') ||
        s.contains('REJECT')) {
      return _red;
    }
    if (s.contains('COMPLETED') || s.contains('CONFIRMED')) {
      return AppColors.mintGreen;
    }
    if (s.contains('ONGOING') ||
        s.contains('IN_PROGRESS') ||
        s.contains('STARTED')) {
      return AppColors.infoBlue;
    }
    return _orange; // upcoming / searching / pending
  }

  IconData get _statusIcon {
    final c = _statusColor;
    if (c == _red) return Icons.cancel_outlined;
    if (c == AppColors.mintGreen) return Icons.check_circle_outline_rounded;
    return Icons.access_time_rounded;
  }

  String get _title {
    final name = (booking.refereeName ?? booking.selectedRefereeName)?.trim();
    if (name != null && name.isNotEmpty) return name;
    return booking.refereeAssignmentPending ? 'To Be Assigned' : 'No data';
  }

  String get _durationLabel {
    if (booking.bookingType?.toUpperCase() == 'DAILY') {
      return 'Full Day';
    }
    return booking.formattedDurationLabel ?? 'No data';
  }

  String get _dateTimeLabel {
    final parts = [
      booking.formattedDateLabel,
      booking.formattedStartTimeLabel,
    ].whereType<String>().where((s) => s.isNotEmpty).toList();
    return parts.isEmpty ? 'No data' : parts.join('  •  ');
  }

  String get _venueLabel {
    final venue = booking.venueName?.trim() ?? '';
    final city = booking.city?.trim() ?? '';
    if (venue.isEmpty) return city.isEmpty ? 'No data' : city;
    if (city.isEmpty || venue.toLowerCase().contains(city.toLowerCase())) {
      return venue;
    }
    return '$venue, $city';
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF181C24),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF2A303A)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BookingAvatar(
              name: booking.refereeName ?? booking.selectedRefereeName,
              photoUrl: booking.refereePhoto ?? booking.selectedRefereePhoto,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_statusIcon, size: 12, color: statusColor),
                            const SizedBox(width: 4),
                            Text(
                              _statusLabel,
                              style: GoogleFonts.quicksand(
                                color: statusColor,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: booking.sportName ?? 'No data',
                          style: GoogleFonts.quicksand(
                            color: AppColors.mintGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(text: '  •  $_venueLabel'),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: _durationLabel,
                                style: GoogleFonts.quicksand(
                                  color: _gold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(text: '  •  $_dateTimeLabel'),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: Colors.white60,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        booking.totalAmountLabel,
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 14,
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
    );
  }
}

/// Rounded-square referee photo; initials when a name exists, otherwise a
/// "searching" icon (referee not assigned yet).
class _BookingAvatar extends StatelessWidget {
  const _BookingAvatar({this.name, this.photoUrl});

  final String? name;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final trimmed = name?.trim() ?? '';
    Widget fallback;
    if (trimmed.isEmpty) {
      fallback = Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        color: const Color(0xFF242A34),
        child: const Icon(
          Icons.person_search_rounded,
          color: AppColors.mintGreen,
          size: 24,
        ),
      );
    } else {
      final parts = trimmed.split(RegExp(r'\s+'));
      final initials = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'
          : trimmed[0];
      fallback = Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        color: const Color(0xFF2A241C),
        child: Text(
          initials.toUpperCase(),
          style: GoogleFonts.quicksand(
            color: AppColors.amberAccent,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    final url = photoUrl?.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: url != null && url.isNotEmpty
          ? Image.network(
              url,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          : fallback,
    );
  }
}
