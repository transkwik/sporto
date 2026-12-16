import 'dart:async';

import '../../models/referee_info.dart';

/// Creates a pending-payment booking (Quick or Direct) and attaches the server
/// response to the draft.
Future<RefereeBookingDraft> createQuickRefereeBooking(
  RefereeBookingDraft draft,
  Future<dynamic> Function(Map<String, dynamic>) create,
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
    response = await create(
      draft.toCreateBookingPayload(),
    ).timeout(const Duration(seconds: 20));
  } on TimeoutException {
    throw const FormatException(
      'Booking request timed out. Check your bookings before trying again.',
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
  if (booking.extensionOfBookingId != null ||
      (booking.sportId != null && booking.sportId != draft.sportId)) {
    throw const FormatException(
      'Unexpected booking returned. Check My Bookings.',
    );
  }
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
