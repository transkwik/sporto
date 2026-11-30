import 'dart:async';

import '../../core/apiServices/user_api.dart';
import '../../models/referee_info.dart';

/// Creates a pending-payment booking (Quick or Direct) and attaches the server
/// response to the draft.
Future<RefereeBookingDraft> createQuickRefereeBooking(
  RefereeBookingDraft draft,
) async {
  if (!draft.autoMatch && draft.official == null) {
    throw const FormatException('Please select a referee.');
  }
  if (draft.sportId == null || draft.sportId! <= 0) {
    throw const FormatException('Please select a sport.');
  }
  if (draft.bookingDate == null ||
      draft.startTime == null ||
      draft.durationMinutes == null ||
      draft.durationMinutes! <= 0) {
    throw const FormatException('Please select a valid booking time.');
  }
  if (draft.venueTitle == 'Selected Location' || draft.city.trim().isEmpty) {
    throw const FormatException('Please select a venue and city.');
  }

  dynamic response;
  try {
    response = await UserApis()
        .createRefereeBooking(draft.toCreateBookingPayload())
        .timeout(const Duration(seconds: 20));
  } on TimeoutException {
    throw const FormatException(
      'Booking request timed out. Check your bookings before trying again.',
    );
  }
  if (response is! Map || response['success'] != true) {
    String? message;
    if (response is Map) {
      final errors = response['errors'];
      if (errors is Map && errors.values.isNotEmpty) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          message = firstError.first?.toString();
        } else if (firstError != null) {
          message = firstError.toString();
        }
      }
      message ??= (response['message'] ?? response['error'])?.toString();
    }
    throw FormatException(
      message?.trim().isNotEmpty == true
          ? message!.trim()
          : 'Could not create the booking. Please try again.',
    );
  }
  final data = response['data'];
  if (data is! Map) {
    throw const FormatException('Booking response is incomplete.');
  }
  final booking = RefereeBookingReceipt.fromJson(
    Map<String, dynamic>.from(data),
    serverMessage: response['message']?.toString(),
  );
  return draft.copyWith(
    booking: booking,
    sportId: booking.sportId ?? draft.sportId,
    sport: booking.sportName?.trim().isNotEmpty == true
        ? booking.sportName!.trim()
        : draft.sport,
    venueName: booking.venueName?.trim().isNotEmpty == true
        ? booking.venueName!.trim()
        : draft.venueName,
    city: booking.city?.trim().isNotEmpty == true
        ? booking.city!.trim()
        : draft.city,
    location: draft.location.trim().isNotEmpty
        ? draft.location
        : booking.fullLocationLabel,
    hourly: booking.bookingType != null
        ? booking.bookingType!.toUpperCase() != 'DAILY'
        : draft.hourly,
    durationMinutes: booking.durationMinutes ?? draft.durationMinutes,
    timezone: booking.timezone ?? draft.timezone,
    dateLabel: booking.formattedDateLabel ?? draft.dateLabel,
    timeLabel: booking.formattedStartTimeLabel ?? draft.timeLabel,
    durationLabel: booking.formattedDurationLabel ?? draft.durationLabel,
  );
}
