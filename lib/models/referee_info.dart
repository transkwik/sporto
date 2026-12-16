import 'booking_service.dart';
import 'package:intl/intl.dart';

enum RefereeBookingStatus { upcoming, ongoing }

/// Everything collected across the referee booking flow. Each screen adds its
/// values with [copyWith] and passes the draft to the next screen.
///
/// [toBookingPayload] returns the exact body for the booking API:
/// ```json
/// {
///   "sport_id": 1,
///   "booking_method": "QUICK",
///   "booking_type": "HOURLY",
///   "booking_date": "2026-11-04",
///   "start_time": "10:00",
///   "duration_minutes": 120,
///   "timezone": "Asia/Kolkata",
///   "venue_name": "Community sports ground",
///   "city": "Hyderabad"
/// }
/// ```
class RefereeBookingDraft {
  const RefereeBookingDraft({
    required this.sport,
    required this.location,
    this.sportId,
    this.venueName = '',
    this.city = '',
    this.latitude,
    this.longitude,
    this.autoMatch = false,
    this.hourly = true,
    this.startAt,
    this.endAt,
    this.durationMinutes,
    this.timezone = defaultTimezone,
    this.dateLabel = '',
    this.timeLabel = '',
    this.durationLabel = '',
    this.official,
    this.booking,
  });

  // ---------- API enum values ----------
  static const String defaultTimezone = 'Asia/Kolkata';
  static const String methodQuick = 'QUICK';
  static const String methodBrowse = 'DIRECT';
  static const String typeHourly = 'HOURLY';
  static const String typePerDay = 'DAILY';

  /// Hours treated as one full day when pricing a Per Day booking.
  static const int perDayBaseHours = 8;

  // Sport (Select Sport screen)
  final String sport;
  final int? sportId;

  // Location (Game Location screen)
  /// Full display address, e.g. "KPHB Indoor Stadium, Kompally, Hyderabad".
  final String location;

  /// `venue_name`, e.g. "KPHB Indoor Stadium".
  final String venueName;

  /// `city`, e.g. "Hyderabad".
  final String city;
  final double? latitude;
  final double? longitude;

  /// true = Quick Book (random referee), false = Browse / choose referee.
  final bool autoMatch;

  // Schedule (Your Sponsorship screen)
  /// true = Hourly booking, false = Per Day booking.
  final bool hourly;

  /// Exact start date-time picked by the user (device local time).
  final DateTime? startAt;

  /// Exact end date-time (start + duration).
  final DateTime? endAt;

  /// `duration_minutes` — Hourly: 60 × hours, Per Day: 480 (8 hrs) / 600 (10 hrs).
  final int? durationMinutes;

  /// `timezone` (IANA name).
  final String timezone;

  /// Display labels, e.g. "04 Nov 2026", "9:00 PM", "2 Hours" / "8 Hrs".
  final String dateLabel;
  final String timeLabel;
  final String durationLabel;

  // Referee (Browse flow, or assigned after payment in Quick Book)
  final RefereeOfficial? official;
  final RefereeBookingReceipt? booking;

  RefereeBookingDraft copyWith({
    String? sport,
    int? sportId,
    String? location,
    String? venueName,
    String? city,
    double? latitude,
    double? longitude,
    bool? autoMatch,
    bool? hourly,
    DateTime? startAt,
    DateTime? endAt,
    int? durationMinutes,
    String? timezone,
    String? dateLabel,
    String? timeLabel,
    String? durationLabel,
    RefereeOfficial? official,
    RefereeBookingReceipt? booking,
  }) {
    return RefereeBookingDraft(
      sport: sport ?? this.sport,
      sportId: sportId ?? this.sportId,
      location: location ?? this.location,
      venueName: venueName ?? this.venueName,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      autoMatch: autoMatch ?? this.autoMatch,
      hourly: hourly ?? this.hourly,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      timezone: timezone ?? this.timezone,
      dateLabel: dateLabel ?? this.dateLabel,
      timeLabel: timeLabel ?? this.timeLabel,
      durationLabel: durationLabel ?? this.durationLabel,
      official: official ?? this.official,
      booking: booking ?? this.booking,
    );
  }

  // ---------- API keys ----------

  /// `booking_method`: "QUICK" (Quick Book) or "BROWSE" (chosen referee).
  String get bookingMethod => autoMatch ? methodQuick : methodBrowse;

  /// `booking_type`: "HOURLY" or "DAILY" (shown as "Per Day" in the UI).
  String get bookingType => hourly ? typeHourly : typePerDay;

  /// `booking_date`: "yyyy-MM-dd".
  String? get bookingDate =>
      startAt == null ? null : DateFormat('yyyy-MM-dd').format(startAt!);

  /// `start_time`: "HH:mm" (24h).
  String? get startTime =>
      startAt == null ? null : DateFormat('HH:mm').format(startAt!);

  /// Exact request body for the referee list / detail APIs.
  Map<String, dynamic> toBookingPayload() {
    return {
      'sport_id': sportId,
      'booking_method': bookingMethod,
      'booking_type': bookingType,
      'booking_date': bookingDate,
      'start_time': startTime,
      'duration_minutes': durationMinutes,
      'timezone': timezone,
      'venue_name': venueTitle,
      'city': city,
    };
  }

  /// Request body for `POST referee-booking/create` (includes chosen referee ID
  /// when `booking_method` is `"DIRECT"`).
  Map<String, dynamic> toCreateBookingPayload() {
    final map = toBookingPayload();
    if (!autoMatch && official != null) {
      map['referee_id'] = official!.id;
      map['selected_referee_id'] = official!.id;
    }
    return map;
  }

  // ---------- Schedule helpers ----------

  String get bookingTypeLabel => hourly ? 'Hourly' : 'Per Day';

  /// Booked hours ([durationMinutes] / 60, or parsed from [durationLabel]).
  int get durationHours {
    final m = durationMinutes;
    if (m != null && m > 0) return (m / 60).ceil();
    final match = RegExp(r'\d+').firstMatch(durationLabel);
    final value = int.tryParse(match?.group(0) ?? '') ?? 1;
    return value <= 0 ? 1 : value;
  }

  /// "04 Nov 2026, 6:00 PM" (empty when no end time is set).
  String get endLabel =>
      endAt == null ? '' : DateFormat('dd MMM yyyy, h:mm a').format(endAt!);

  /// "9:00 AM – 5:00 PM", or "11:00 PM – 7:00 AM (next day)" past midnight.
  String get timeRangeLabel {
    final s = startAt;
    final e = endAt;
    if (s == null || e == null) return timeLabel;
    final nextDay =
        DateTime(e.year, e.month, e.day) != DateTime(s.year, s.month, s.day);
    return '${DateFormat('h:mm a').format(s)} – ${DateFormat('h:mm a').format(e)}'
        '${nextDay ? ' (next day)' : ''}';
  }

  // ---------- Venue helpers ----------

  /// Venue name, e.g. "KPHB Indoor Stadium".
  String get venueTitle {
    if (venueName.trim().isNotEmpty) return venueName.trim();
    final parts = location
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return parts.isNotEmpty ? parts.first : 'Selected Location';
  }

  /// Rest of the address, e.g. "Kompally, Hyderabad".
  String get venueSubtitle {
    final parts = location
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length > 1) return parts.sublist(1).join(', ');
    return city;
  }

  // ---------- Pricing helpers ----------

  String get refereeFeeLabel =>
      booking?.refereeFeeLabel ?? official?.refereeFeeLabel ?? '0';
  String get platformFeeLabel =>
      booking?.platformFeeLabel ?? official?.platformFeeLabel ?? '0';
  String get totalAmountLabel =>
      booking?.totalAmountLabel ?? official?.totalAmountLabel ?? '0';

  static int parseRupees(String label) {
    final cleaned = label.replaceAll(RegExp(r'[^0-9.]'), '');
    return num.tryParse(cleaned)?.round() ?? 0;
  }

  /// "₹1,250" style formatting (Indian grouping).
  static String rupees(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return '₹$s';
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '₹${parts.join(',')},$last3';
  }
}

/// Booking created by the server, awaiting or after payment.
class RefereeBookingReceipt {
  const RefereeBookingReceipt({
    required this.id,
    required this.bookingNumber,
    required this.refereeFeeLabel,
    required this.platformFeeLabel,
    required this.totalAmountLabel,
    required this.paymentStatus,
    required this.bookingStatus,
    this.bookingId,
    this.uuid,
    this.serverMessage,
    this.bookingSource,
    this.bookingMethod,
    this.bookingType,
    this.partnerProfileId,
    this.sportId,
    this.sportName,
    this.teamName,
    this.venueName,
    this.addressLine,
    this.area,
    this.city,
    this.state,
    this.country,
    this.latitude,
    this.longitude,
    this.durationMinutes,
    this.timezone,
    this.currency = 'INR',
    this.refereeWalletCreditLabel,
    this.additionalHours = 0,
    this.dailyBaseMinutes,
    this.dailyBaseFeeLabel,
    this.extraHoursFeeLabel,
    this.extensionOfBookingId,
    this.earningStatus,
    this.earningWalletTransactionId,
    this.earningRecordId,
    this.displayStatus,
    this.sessionStatus,
    this.serviceData = const {},
    this.sessionTossVerifiedAt,
    this.sessionStartedAt,
    this.sessionEndedAt,
    this.matchId,
    this.cancellationReason,
    this.bookedByUserId,
    this.bookedById,
    this.bookedByName,
    this.bookedByPhoto,
    this.refereeAssignmentPending = false,
    this.selectedRefereeId,
    this.confirmedRefereeId,
    this.selectedRefereeName,
    this.selectedRefereePhoto,
    this.refereeId,
    this.refereeName,
    this.refereePhoto,
    this.bookingDate,
    this.startTime,
    this.scheduledStartAt,
    this.scheduledEndAt,
    this.expiresAt,
    this.confirmedAt,
    this.cancelledAt,
    this.completedAt,
    this.paymentRecordId,
    this.paymentMethod,
    this.paymentProvider,
    this.paymentReference,
    this.failureReason,
    this.verifiedAt,
    this.refundedAt,
  });

  final int id;
  final int? bookingId;
  final String? uuid;
  final String bookingNumber;
  final String? serverMessage;
  final String? bookingSource;
  final String? bookingMethod;
  final String? bookingType;
  final int? partnerProfileId;
  final int? sportId;
  final String? sportName;
  final String? teamName;
  final String? venueName;
  final String? addressLine;
  final String? area;
  final String? city;
  final String? state;
  final String? country;
  final double? latitude;
  final double? longitude;
  final int? durationMinutes;
  final String? timezone;
  final String currency;
  final String refereeFeeLabel;
  final String platformFeeLabel;
  final String totalAmountLabel;
  final String? refereeWalletCreditLabel;
  final int additionalHours;
  final int? dailyBaseMinutes;
  final String? dailyBaseFeeLabel;
  final String? extraHoursFeeLabel;
  final int? extensionOfBookingId;
  final String? earningStatus;
  final int? earningWalletTransactionId;
  final int? earningRecordId;
  final String paymentStatus;
  final String bookingStatus;
  final String? displayStatus;
  final String? sessionStatus;
  final Json serviceData;
  BookingGroup get group => BookingGroup(obj(serviceData['booking_group']));
  bool get payable =>
      bookingStatus == 'PENDING_PAYMENT' &&
      {'PENDING', 'FAILED'}.contains(paymentStatus) &&
      field(serviceData['currency']) != null &&
      ['referee_fee', 'platform_fee', 'total_amount'].every((k) {
        final value = num.tryParse(field(serviceData[k]) ?? '');
        return value != null && value.isFinite && value >= 0;
      });
  final DateTime? sessionTossVerifiedAt;
  final DateTime? sessionStartedAt;
  final DateTime? sessionEndedAt;
  final int? matchId;
  final String? cancellationReason;
  final int? bookedByUserId;
  final int? bookedById;
  final String? bookedByName;
  final String? bookedByPhoto;
  final bool refereeAssignmentPending;
  final int? selectedRefereeId;
  final int? confirmedRefereeId;
  final String? selectedRefereeName;
  final String? selectedRefereePhoto;
  final int? refereeId;
  final String? refereeName;
  final String? refereePhoto;
  final String? bookingDate;
  final String? startTime;
  final DateTime? scheduledStartAt;
  final DateTime? scheduledEndAt;
  final DateTime? expiresAt;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;
  final DateTime? completedAt;

  // Payment record fields (from payment/initiate & payment/verify)
  final int? paymentRecordId;
  final String? paymentMethod;
  final String? paymentProvider;
  final String? paymentReference;
  final String? failureReason;
  final DateTime? verifiedAt;
  final DateTime? refundedAt;

  static String _money(dynamic value, String currency) {
    final amount = num.tryParse(value?.toString() ?? '');
    if (amount == null || !amount.isFinite) {
      return '—';
    }
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: currency == 'INR' ? '₹' : '$currency ',
      decimalDigits: 2,
    ).format(amount);
  }

  static String? _optionalMoney(dynamic value, String currency) {
    final amount = num.tryParse(value?.toString() ?? '');
    if (amount == null || !amount.isFinite) return null;
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: currency == 'INR' ? '₹' : '$currency ',
      decimalDigits: 2,
    ).format(amount);
  }

  static String? _nonEmpty(dynamic value) {
    return field(value);
  }

  /// Human-readable status text, e.g. `"PENDING_PAYMENT"` → `"PENDING PAYMENT"`.
  static String formatStatus(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Not found';
    return raw.trim().replaceAll('_', ' ');
  }

  /// `"2026-11-16"` → `"16 Nov 2026"`.
  String? get formattedDateLabel {
    if (scheduledStartAt != null) {
      return DateFormat(
        'dd MMM yyyy',
      ).format(zoned(scheduledStartAt!, timezone));
    }
    final raw = bookingDate;
    if (raw == null) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat('dd MMM yyyy').format(parsed);
  }

  /// `"10:00"` → `"10:00 AM"`.
  String? get formattedStartTimeLabel {
    if (scheduledStartAt != null) {
      return DateFormat('h:mm a').format(zoned(scheduledStartAt!, timezone));
    }
    final raw = startTime;
    if (raw == null) return null;
    final parts = raw.split(':');
    if (parts.length >= 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null) {
        final dt = DateTime(2026, 1, 1, h, m);
        return DateFormat('h:mm a').format(dt);
      }
    }
    return raw;
  }

  /// `"120"` mins → `"2 Hours (120 mins)"` or `"2 Hours"`.
  String? get formattedDurationLabel {
    final mins = durationMinutes;
    if (mins == null || mins <= 0) return null;
    final isDaily = bookingType?.toUpperCase() == 'DAILY';
    if (mins % 60 == 0) {
      final hrs = mins ~/ 60;
      if (isDaily) return '$hrs Hrs';
      return '$hrs ${hrs == 1 ? 'Hour' : 'Hours'}';
    }
    return '$mins Mins';
  }

  /// `"HOURLY"` → `"Hourly"`, `"DAILY"` → `"Per Day"`.
  String get formattedBookingTypeLabel {
    final t = bookingType?.toUpperCase();
    if (t == 'DAILY') return 'Per Day';
    if (t == 'HOURLY') return 'Hourly';
    return _nonEmpty(bookingType) ?? 'Hourly';
  }

  /// Formatted scheduled window in local time, e.g. `"16 Nov 2026, 10:00 AM – 12:00 PM"`.
  String? get formattedScheduledWindow {
    final start = scheduledStartAt == null
        ? null
        : zoned(scheduledStartAt!, timezone);
    final end = scheduledEndAt == null
        ? null
        : zoned(scheduledEndAt!, timezone);
    if (start == null && end == null) return null;
    final dateFmt = DateFormat('dd MMM yyyy');
    final timeFmt = DateFormat('h:mm a');
    if (start != null && end != null) {
      final sameDay =
          start.year == end.year &&
          start.month == end.month &&
          start.day == end.day;
      if (sameDay) {
        return '${dateFmt.format(start)}, ${timeFmt.format(start)} – ${timeFmt.format(end)}';
      }
      return '${dateFmt.format(start)} ${timeFmt.format(start)} → ${dateFmt.format(end)} ${timeFmt.format(end)}';
    }
    final single = (start ?? end)!;
    return '${dateFmt.format(single)}, ${timeFmt.format(single)}';
  }

  /// Formatted expiry timestamp in local time, e.g. `"10 Nov 2026, 6:46 PM"`.
  String? get formattedExpiresAt {
    final exp = expiresAt?.toLocal();
    if (exp == null) return null;
    return DateFormat('dd MMM yyyy, h:mm a').format(exp);
  }

  /// Full venue + area/address/city string.
  String get fullLocationLabel {
    final parts = <String>[
      if (_nonEmpty(venueName) != null) _nonEmpty(venueName)!,
      if (_nonEmpty(addressLine) != null) _nonEmpty(addressLine)!,
      if (_nonEmpty(area) != null) _nonEmpty(area)!,
      if (_nonEmpty(city) != null) _nonEmpty(city)!,
      if (_nonEmpty(state) != null) _nonEmpty(state)!,
      if (_nonEmpty(country) != null) _nonEmpty(country)!,
    ];
    final unique = <String>[];
    for (final p in parts) {
      if (!unique.any((u) => u.toLowerCase() == p.toLowerCase())) {
        unique.add(p);
      }
    }
    return unique.join(', ');
  }

  factory RefereeBookingReceipt.fromJson(
    Map<String, dynamic> rawJson, {
    String? serverMessage,
  }) {
    final payment = rawJson['payment'] is Map
        ? Map<String, dynamic>.from(rawJson['payment'] as Map)
        : null;
    final json = rawJson['booking'] is Map
        ? Map<String, dynamic>.from(rawJson['booking'] as Map)
        : rawJson;

    final id = validId(json['id'] ?? json['booking_id']);
    final number = field(json['booking_number']) ?? '#$id';
    if (id == null ||
        (json['extension_of_booking_id'] != null &&
            validId(json['extension_of_booking_id']) == null) ||
        (json['booking_id'] != null && validId(json['booking_id']) != id) ||
        (json['booking_source'] != null && json['booking_source'] != 'USER')) {
      throw const FormatException('Booking response is incomplete.');
    }
    final currency =
        _nonEmpty(json['currency'] ?? payment?['currency']) ?? 'INR';
    final unassigned =
        json['booking_method'] == 'QUICK' &&
        validId(json['confirmed_referee_id']) == null;
    final bookedBy = json['booked_by'] is Map
        ? Map<String, dynamic>.from(json['booked_by'] as Map)
        : null;

    return RefereeBookingReceipt(
      id: id,
      bookingId: int.tryParse(json['booking_id']?.toString() ?? '') ?? id,
      uuid: _nonEmpty(json['uuid']),
      bookingNumber: number,
      serverMessage: _nonEmpty(serverMessage),
      bookingSource: _nonEmpty(json['booking_source']),
      bookingMethod: _nonEmpty(json['booking_method']),
      bookingType: _nonEmpty(json['booking_type']),
      partnerProfileId: int.tryParse(
        json['partner_profile_id']?.toString() ?? '',
      ),
      sportId: int.tryParse(json['sport_id']?.toString() ?? ''),
      sportName: _nonEmpty(json['sport_name']),
      teamName: _nonEmpty(
        json['team_name'] ??
            (json['team'] is Map ? (json['team'] as Map)['name'] : null),
      ),
      venueName: _nonEmpty(json['venue_name']),
      addressLine: _nonEmpty(json['address_line']),
      area: _nonEmpty(json['area']),
      city: _nonEmpty(json['city']),
      state: _nonEmpty(json['state']),
      country: _nonEmpty(json['country']),
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
      durationMinutes: int.tryParse(json['duration_minutes']?.toString() ?? ''),
      timezone: _nonEmpty(json['timezone']),
      currency: currency,
      refereeFeeLabel: _money(
        json['referee_fee'] ?? payment?['referee_fee'],
        currency,
      ),
      platformFeeLabel: _money(
        json['platform_fee'] ?? payment?['platform_fee'],
        currency,
      ),
      totalAmountLabel: _money(
        json['total_amount'] ?? payment?['total_amount'],
        currency,
      ),
      refereeWalletCreditLabel: _optionalMoney(
        json['referee_wallet_credit_amount'],
        currency,
      ),
      additionalHours:
          int.tryParse(json['additional_hours']?.toString() ?? '') ?? 0,
      dailyBaseMinutes: int.tryParse(
        json['daily_base_minutes']?.toString() ?? '',
      ),
      dailyBaseFeeLabel: _optionalMoney(json['daily_base_fee'], currency),
      extraHoursFeeLabel: _optionalMoney(json['extra_hours_fee'], currency),
      extensionOfBookingId: int.tryParse(
        json['extension_of_booking_id']?.toString() ?? '',
      ),
      earningStatus: _nonEmpty(json['earning_status']),
      earningWalletTransactionId: validId(
        json['earning_wallet_transaction_id'],
      ),
      earningRecordId: validId(json['earning_record_id']),
      paymentStatus:
          _nonEmpty(json['payment_status'] ?? payment?['payment_status']) ??
          'UNKNOWN',
      bookingStatus: _nonEmpty(json['booking_status']) ?? 'UNKNOWN',
      displayStatus:
          _nonEmpty(json['display_status']) ??
          _nonEmpty(json['booking_status']),
      sessionStatus: _nonEmpty(json['session_status']),
      serviceData: publicBookingFields(json),
      sessionTossVerifiedAt: DateTime.tryParse(
        json['session_toss_verified_at']?.toString() ?? '',
      ),
      sessionStartedAt: DateTime.tryParse(
        json['session_started_at']?.toString() ?? '',
      ),
      sessionEndedAt: DateTime.tryParse(
        json['session_ended_at']?.toString() ?? '',
      ),
      matchId: int.tryParse(json['match_id']?.toString() ?? ''),
      cancellationReason: _nonEmpty(json['cancellation_reason']),
      bookedByUserId: int.tryParse(json['booked_by_user_id']?.toString() ?? ''),
      bookedById: int.tryParse(
        (bookedBy?['id'] ??
                    json['booked_by_user_id'] ??
                    payment?['payer_user_id'])
                ?.toString() ??
            '',
      ),
      bookedByName: _nonEmpty(bookedBy?['display_name']),
      bookedByPhoto: _nonEmpty(bookedBy?['profile_photo']),
      refereeAssignmentPending:
          unassigned || json['referee_assignment_pending'] == true,
      selectedRefereeId: int.tryParse(
        json['selected_referee_id']?.toString() ?? '',
      ),
      confirmedRefereeId: int.tryParse(
        json['confirmed_referee_id']?.toString() ?? '',
      ),
      selectedRefereeName: unassigned
          ? null
          : _nonEmpty(json['selected_referee_name']),
      selectedRefereePhoto: unassigned
          ? null
          : _nonEmpty(json['selected_referee_photo']),
      refereeId: int.tryParse(
        (json['referee_id'] ??
                    json['confirmed_referee_id'] ??
                    json['selected_referee_id'])
                ?.toString() ??
            '',
      ),
      refereeName: unassigned
          ? null
          : _nonEmpty(json['referee_name'] ?? json['selected_referee_name']),
      refereePhoto: unassigned
          ? null
          : _nonEmpty(json['referee_photo'] ?? json['selected_referee_photo']),
      bookingDate: _nonEmpty(json['booking_date']),
      startTime: _nonEmpty(json['start_time']),
      scheduledStartAt: DateTime.tryParse(
        json['scheduled_start_at']?.toString() ?? '',
      ),
      scheduledEndAt: DateTime.tryParse(
        json['scheduled_end_at']?.toString() ?? '',
      ),
      expiresAt: DateTime.tryParse(json['expires_at']?.toString() ?? ''),
      confirmedAt: DateTime.tryParse(json['confirmed_at']?.toString() ?? ''),
      cancelledAt: DateTime.tryParse(json['cancelled_at']?.toString() ?? ''),
      completedAt: DateTime.tryParse(json['completed_at']?.toString() ?? ''),
      paymentRecordId: int.tryParse(payment?['id']?.toString() ?? ''),
      paymentMethod: _nonEmpty(payment?['payment_method']),
      paymentProvider: _nonEmpty(payment?['payment_provider']),
      paymentReference: _nonEmpty(payment?['payment_reference']),
      failureReason: _nonEmpty(payment?['failure_reason']),
      verifiedAt: DateTime.tryParse(payment?['verified_at']?.toString() ?? ''),
      refundedAt: DateTime.tryParse(payment?['refunded_at']?.toString() ?? ''),
    );
  }
}

class RefereeAssignment {
  const RefereeAssignment({
    required this.id,
    required this.name,
    required this.sport,
    required this.venue,
    required this.durationLabel,
    required this.dateTimeLabel,
    required this.feeLabel,
    required this.status,
    this.photoUrl,
  });

  final int id;
  final String name;
  final String sport;
  final String venue;
  final String durationLabel;
  final String dateTimeLabel;
  final String feeLabel;
  final RefereeBookingStatus status;
  final String? photoUrl;
}

class RefereeReview {
  const RefereeReview({required this.author, required this.text});
  final String author;
  final String text;
}

class RefereeOfficial {
  const RefereeOfficial({
    required this.id,
    required this.name,
    required this.sport,
    required this.experienceYears,
    required this.level,
    required this.rating,
    required this.matches,
    required this.feePerMatchLabel,
    this.available,
    this.photoUrl,
    this.distanceKm,
    this.nullableDistanceKm,
    this.nullableRating,
    this.preferredCity,
    this.locationBasis,
    this.unitAmountLabel,
    this.rateScope,
    this.refereeFeeLabel,
    this.platformFeeLabel,
    this.totalAmountLabel,
    this.priceBookingType,
    this.priceBookingDate,
    this.scheduledStartAt,
    this.scheduledEndAt,
    this.priceDurationMinutes,
    this.priceTimezone,
    this.additionalHours,
    this.dailyBaseMinutes,
    this.dailyBaseFeeLabel,
    this.extraHoursFeeLabel,
    this.extraHourlyRateLabel,
    this.rateId,
    this.personalRateId,
    this.platformFeeBps,
    this.dailyMinutes,
    this.feeSubtitle = '',
    this.sportsList = const [],
    this.about = 'Not found',
    this.hourlyFeeLabel = '—',
    this.dailyFeeLabel = '—',
    this.reviewCount,
    this.reviews = const [],
  });

  final int id;
  final String name;
  final String sport;
  final int? experienceYears;
  final String level;
  final double? rating;
  final int? matches;
  final String feePerMatchLabel;
  final bool? available;
  final String? photoUrl;
  final double? distanceKm;
  final double? nullableDistanceKm;
  final double? nullableRating;
  final String? preferredCity;
  final String? locationBasis;
  final String? unitAmountLabel;
  final String? rateScope;
  final String? refereeFeeLabel;
  final String? platformFeeLabel;
  final String? totalAmountLabel;
  final String? priceBookingType;
  final String? priceBookingDate;
  final DateTime? scheduledStartAt;
  final DateTime? scheduledEndAt;
  final int? priceDurationMinutes;
  final String? priceTimezone;
  final int? additionalHours;
  final int? dailyBaseMinutes;
  final String? dailyBaseFeeLabel;
  final String? extraHoursFeeLabel;
  final String? extraHourlyRateLabel;
  final int? rateId;
  final int? personalRateId;
  final int? platformFeeBps;
  final int? dailyMinutes;
  final String feeSubtitle;
  final List<String> sportsList;
  final String about;
  final String hourlyFeeLabel;
  final String dailyFeeLabel;
  final int? reviewCount;
  final List<RefereeReview> reviews;

  String get ratingDisplayLabel =>
      (nullableRating ?? rating)?.toStringAsFixed(1) ?? '—';
  String get availabilityLabel => available == null
      ? 'No data'
      : available!
      ? 'Available'
      : 'Busy';
  String get shortDistanceLabel {
    final km = nullableDistanceKm ?? distanceKm;
    return km == null ? '—' : '${km.toStringAsFixed(1)} km';
  }

  String get distanceDisplayLabel => [
    if (shortDistanceLabel != '—') shortDistanceLabel,
    if (_str(preferredCity) != null) preferredCity!,
    if (shortDistanceLabel == '—' && _str(preferredCity) == null) '—',
  ].join('  •  ');

  /// Subtitle for the distance stat box on `RefereeDetailScreen`.
  String get distanceStatSubtitle => 'Distance';

  static String? _str(dynamic v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty || s == 'null') ? null : s;
  }

  static String? _money(dynamic value, String currency) {
    final amount = num.tryParse(value?.toString() ?? '');
    if (amount == null || !amount.isFinite) return null;
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: currency == 'INR' ? '₹' : '$currency ',
      decimalDigits: 2,
    ).format(amount);
  }

  /// Parses an item from `POST referee-booking/referees`.
  static RefereeOfficial? tryParse(
    dynamic raw, {
    String fallbackSport = 'Cricket',
  }) {
    if (raw is! Map) return null;
    final json = Map<String, dynamic>.from(raw);
    final id = int.tryParse(
      (json['referee_id'] ?? json['id'])?.toString() ?? '',
    );
    if (id == null || id <= 0) return null;

    final price = json['price'] is Map
        ? Map<String, dynamic>.from(json['price'] as Map)
        : null;
    final snapshot = price?['pricing_snapshot'] is Map
        ? Map<String, dynamic>.from(price!['pricing_snapshot'] as Map)
        : null;
    final currency = _str(price?['currency']) ?? 'INR';

    final sportsNames = <String>[];
    final rawSports = json['sports'];
    if (rawSports is List) {
      for (final item in rawSports) {
        if (item is Map) {
          final n = _str(item['name']);
          if (n != null) sportsNames.add(n);
        } else {
          final n = _str(item);
          if (n != null) sportsNames.add(n);
        }
      }
    }
    final primarySport = sportsNames.isNotEmpty
        ? sportsNames.join(', ')
        : (_str(json['sport_name']) ?? fallbackSport);

    int? count(String key) {
      final n = int.tryParse('${json[key]}');
      return n != null && n >= 0 ? n : null;
    }

    double? metric(String key) {
      final n = double.tryParse('${json[key]}');
      return n != null && n.isFinite && n >= 0 ? n : null;
    }

    final expYears = count('experience_years');
    final distKm = metric('distance_km');
    final ratingAvg = metric('rating_average');
    final revCount = count('reviews_count');
    final matchesCount = count('matches_handled_count');
    final available = json['available'] is bool
        ? json['available'] as bool
        : null;
    final prefCity = _str(json['preferred_city']);
    final locBasis = _str(json['location_basis']);
    final scope = _str(json['rate_scope'] ?? snapshot?['scope']);
    final explanation = _str(json['eligibility_explanation']);

    final unitNum = num.tryParse(
      (json['unit_amount'] ?? snapshot?['unit_amount'])?.toString() ?? '',
    );
    final dailyMinutes =
        int.tryParse(snapshot?['daily_minutes']?.toString() ?? '') ?? 480;
    final durationMinutes = int.tryParse(
      price?['duration_minutes']?.toString() ?? '',
    );
    final bookingType = _str(price?['booking_type'])?.toUpperCase();

    final unitLabel = _money(unitNum, currency);
    final refFeeLabel = _money(price?['referee_fee'], currency);
    final platFeeLabel = _money(price?['platform_fee'], currency);
    final totLabel = _money(price?['total_amount'], currency);
    final dailyBaseLabel = _money(
      price?['daily_base_fee'] ?? snapshot?['daily_base_fee'],
      currency,
    );

    final hourlyLabel = unitLabel ?? '—';
    final dailyLabel = dailyBaseLabel ?? '—';

    String subtitle = '';
    if (durationMinutes != null && durationMinutes > 0) {
      final hrs = (durationMinutes / 60).ceil();
      subtitle = unitLabel != null
          ? '$unitLabel/hr • $hrs ${hrs == 1 ? 'hr' : 'hrs'}'
          : '$hrs ${hrs == 1 ? 'hr' : 'hrs'}';
    } else if (unitLabel != null) {
      subtitle = '$unitLabel/hr';
    }

    final levelLabel = _str(json['level']) ?? scope ?? 'Not found';

    return RefereeOfficial(
      id: id,
      name: _str(json['display_name'] ?? json['name']) ?? 'Not found',
      sport: primarySport.isNotEmpty ? primarySport : 'Not found',
      sportsList: sportsNames,
      experienceYears: expYears,
      level: levelLabel,
      rating: ratingAvg,
      nullableRating: ratingAvg,
      matches: matchesCount,
      feePerMatchLabel: refFeeLabel ?? unitLabel ?? '—',
      feeSubtitle: subtitle,
      available: available,
      photoUrl: _str(json['profile_photo'] ?? json['photo_url']),
      distanceKm: distKm,
      nullableDistanceKm: distKm,
      preferredCity: prefCity,
      locationBasis: locBasis,
      unitAmountLabel: unitLabel,
      rateScope: scope,
      refereeFeeLabel: refFeeLabel,
      platformFeeLabel: platFeeLabel,
      totalAmountLabel: totLabel,
      priceBookingType: bookingType,
      priceBookingDate: _str(price?['booking_date']),
      scheduledStartAt: DateTime.tryParse(
        price?['scheduled_start_at']?.toString() ?? '',
      ),
      scheduledEndAt: DateTime.tryParse(
        price?['scheduled_end_at']?.toString() ?? '',
      ),
      priceDurationMinutes: durationMinutes,
      priceTimezone: _str(price?['timezone']),
      additionalHours: int.tryParse(
        (price?['additional_hours'] ?? snapshot?['additional_hours'])
                ?.toString() ??
            '',
      ),
      dailyBaseMinutes: int.tryParse(
        (price?['daily_base_minutes'] ?? snapshot?['daily_base_minutes'])
                ?.toString() ??
            '',
      ),
      dailyBaseFeeLabel: dailyBaseLabel,
      extraHoursFeeLabel: _money(
        price?['extra_hours_fee'] ?? snapshot?['extra_hours_fee'],
        currency,
      ),
      extraHourlyRateLabel: _money(snapshot?['extra_hourly_rate'], currency),
      rateId: int.tryParse(snapshot?['rate_id']?.toString() ?? ''),
      personalRateId: int.tryParse(
        snapshot?['personal_rate_id']?.toString() ?? '',
      ),
      platformFeeBps: int.tryParse(
        snapshot?['platform_fee_bps']?.toString() ?? '',
      ),
      dailyMinutes: dailyMinutes,
      about: explanation ?? 'Not found',
      hourlyFeeLabel: hourlyLabel,
      dailyFeeLabel: dailyLabel,
      reviewCount: revCount,
      reviews: const [],
    );
  }
}

/// One item from `GET referee-booking/last-assigned`.
class LastAssignedReferee {
  const LastAssignedReferee({
    required this.assignmentId,
    required this.refereeId,
    required this.displayName,
    this.profilePhoto,
    this.assignmentStatus,
    this.assignmentStatusCode,
    this.assignedAt,
    this.lastAssignedAt,
    this.acceptedAt,
    this.rejectedAt,
    this.bookingId,
    this.bookingNumber,
    this.bookingMethod,
    this.bookingType,
    this.bookingStatus,
    this.bookingDate,
    this.scheduledStartAt,
    this.scheduledEndAt,
    this.sportId,
    this.sportName,
  });

  final int assignmentId;
  final int? refereeId;
  final String displayName;
  final String? profilePhoto;
  final String? assignmentStatus;
  final int? assignmentStatusCode;
  final DateTime? assignedAt;
  final DateTime? lastAssignedAt;
  final DateTime? acceptedAt;
  final DateTime? rejectedAt;
  final int? bookingId;
  final String? bookingNumber;
  final String? bookingMethod;
  final String? bookingType;
  final String? bookingStatus;
  final String? bookingDate;
  final DateTime? scheduledStartAt;
  final DateTime? scheduledEndAt;
  final int? sportId;
  final String? sportName;

  static String? _str(dynamic v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty || s == 'null') ? null : s;
  }

  static int? _int(dynamic v) => int.tryParse(v?.toString() ?? '');

  static DateTime? _date(dynamic v) => DateTime.tryParse(v?.toString() ?? '');

  /// Returns null when the item has no usable id.
  static LastAssignedReferee? tryParse(dynamic raw) {
    if (raw is! Map) return null;
    final json = Map<String, dynamic>.from(raw);
    final assignmentId = _int(json['assignment_id'] ?? json['id']);
    if (assignmentId == null ||
        assignmentId <= 0 ||
        (json['booking_source'] != null && json['booking_source'] != 'USER')) {
      return null;
    }
    return LastAssignedReferee(
      assignmentId: assignmentId,
      refereeId: _int(json['referee_id']),
      displayName: _str(json['display_name']) ?? 'Referee',
      profilePhoto: _str(json['profile_photo']),
      assignmentStatus: _str(json['assignment_status']),
      assignmentStatusCode: _int(json['assignment_status_code']),
      assignedAt: _date(json['assigned_at']),
      lastAssignedAt: _date(json['last_assigned_at']),
      acceptedAt: _date(json['accepted_at']),
      rejectedAt: _date(json['rejected_at']),
      bookingId: validId(json['booking_id']),
      bookingNumber: _str(json['booking_number']),
      bookingMethod: _str(json['booking_method']),
      bookingType: _str(json['booking_type']),
      bookingStatus: _str(json['booking_status']),
      bookingDate: _str(json['booking_date']),
      scheduledStartAt: _date(json['scheduled_start_at']),
      scheduledEndAt: _date(json['scheduled_end_at']),
      sportId: _int(json['sport_id']),
      sportName: _str(json['sport_name']),
    );
  }

  /// "ASSIGNED" → "Assigned".
  static String titleCase(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    return raw
        .trim()
        .split(RegExp(r'[_\s]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  String get statusLabel => titleCase(assignmentStatus);

  /// "HOURLY" → "Hourly", "DAILY" → "Per Day".
  String get bookingTypeLabel {
    final t = bookingType?.toUpperCase();
    if (t == 'DAILY') return 'Per Day';
    if (t == 'HOURLY') return 'Hourly';
    return titleCase(bookingType);
  }

  /// "11 Nov 2026  •  8:00 PM" (local time), falling back to booking_date.
  String get scheduleLabel {
    final start = scheduledStartAt?.toLocal();
    if (start != null) {
      return '${DateFormat('dd MMM yyyy').format(start)}  •  ${DateFormat('h:mm a').format(start)}';
    }
    final d = DateTime.tryParse(bookingDate ?? '');
    if (d != null) return DateFormat('dd MMM yyyy').format(d);
    return bookingDate ?? '—';
  }

  /// "Assigned 11 Nov, 6:36 PM".
  String? get assignedLabel {
    final at = (lastAssignedAt ?? assignedAt)?.toLocal();
    if (at == null) return null;
    return 'Assigned ${DateFormat('dd MMM, h:mm a').format(at)}';
  }
}
