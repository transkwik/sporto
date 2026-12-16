import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

typedef Json = Map<String, dynamic>;
Json obj(dynamic x) => x is Json ? x : const {};
List<Json> rows(dynamic x) =>
    x is List ? x.whereType<Json>().where((e) => e.isNotEmpty).toList() : [];
String? field(dynamic v) {
  if (v is! String && v is! num) return null;
  final s = v.toString().trim();
  return s.isEmpty || s.toLowerCase() == 'null' ? null : s;
}

int? integer(dynamic v) => int.tryParse(field(v) ?? '');
int? validId(dynamic v) {
  final id = integer(v);
  return id != null && id > 0 ? id : null;
}

DateTime? stamp(dynamic v) => DateTime.tryParse(field(v) ?? '');
String human(dynamic v) => field(v)?.replaceAll('_', ' ') ?? 'Unavailable';
String? amount(dynamic v, dynamic currency) {
  final value = num.tryParse(field(v) ?? '');
  final code = field(currency);
  if (value == null || !value.isFinite || code == null) return null;
  return NumberFormat.currency(
    locale: 'en_IN',
    symbol: code == 'INR' ? '₹' : '$code ',
    decimalDigits: 2,
  ).format(value);
}

bool _loaded = false;
DateTime zoned(DateTime date, String? zone) {
  if (!_loaded) {
    zones.initializeTimeZones();
    _loaded = true;
  }
  if (zone != null) {
    try {
      return tz.TZDateTime.from(date, tz.getLocation(zone));
    } on tz.LocationNotFoundException {
      return date.toUtc();
    }
  }
  return date.toUtc();
}

String dateLabel(DateTime? date, String? zone) {
  if (date == null) return 'Unavailable';
  final d = zoned(date, zone);
  return '${DateFormat('dd MMM yyyy, h:mm a').format(d)} ${d.timeZoneName}';
}

// Checkout references and issued codes are only needed by their active request.
Json publicBookingFields(Json record) {
  dynamic copy(dynamic value) {
    if (value is Json) return publicBookingFields(value);
    if (value is List) return value.map(copy).toList();
    return value;
  }

  return {
    for (final e in record.entries)
      if (!RegExp(
        r'(^otp$|otp_code|otp_value|^start_otp$|^captain_otp$|token|password|secret|idempotency_key|gateway_payment_id|gateway_transaction_id|signature)',
        caseSensitive: false,
      ).hasMatch(e.key))
        e.key: copy(e.value),
  };
}

String apiMessage(dynamic response, String fallback) {
  final r = obj(response);
  for (final err in obj(r['errors']).values) {
    for (final item in err is List ? err : [err]) {
      final message = field(item);
      if (message != null) return message;
    }
  }
  return field(r['message']) ??
      field(r['error']) ??
      switch (r['httpStatus']) {
        401 => 'Please sign in again.',
        403 || 404 => 'This record is unavailable.',
        409 => 'The status has changed. Refresh and try again.',
        422 => 'Check your details and try again.',
        429 => 'Too many requests. Please wait before trying again.',
        _ => fallback,
      };
}

Json checked(
  dynamic response, [
  String fallback = 'No information returned. Please refresh.',
]) {
  final r = obj(response);
  if (r['success'] != true || obj(r['data']).isEmpty) {
    throw FormatException(apiMessage(r, fallback));
  }
  return obj(r['data']);
}

bool preMatch(Json match) {
  if (match['is_live'] == true || match['is_completed'] == true) return false;
  final states = [match['status_key'], match['status_label'], match['status']]
      .map(field)
      .whereType<String>()
      .map((v) => v.toUpperCase().replaceAll(RegExp(r'[ -]+'), '_'))
      .toSet();
  if (states.any(
    {
      '2',
      '3',
      '4',
      'LIVE',
      'IN_PROGRESS',
      'STARTED',
      'COMPLETED',
      'FINISHED',
      'CANCELLED',
      'CANCELED',
      'ABANDONED',
      'ENDED',
      'RESULT',
      'NO_RESULT',
    }.contains,
  )) {
    return false;
  }
  return states.any(
    {
      '1',
      'SCHEDULED',
      'UPCOMING',
      'PENDING',
      'NOT_STARTED',
      'PRE_MATCH',
      'TOSS',
      'TOSS_PENDING',
      'TOSS_COMPLETED',
      'AWAITING_TOSS',
      'READY',
      'CONFIRMED',
      'READY_TO_START',
      'AWAITING_START',
      'WARM_UP',
      'DELAYED',
    }.contains,
  );
}

class BookingGroup {
  BookingGroup(this.data);
  final Json data;
  int? get id =>
      validId(data['booking_group_id']) ?? validId(data['original_booking_id']);
  int? get active => validId(data['active_service_booking_id']);
  int? get originalMatchId => validId(data['original_match_id']);
  int? get extensionMinutes {
    final n = integer(data['extension_duration_minutes']);
    return n != null && n >= 0 ? n : null;
  }

  int? get minutes => integer(data['total_confirmed_duration_minutes']);
  List<Json> get extensions => rows(data['extensions']);
  List<Json> get services => [
    obj(data['original']),
    ...extensions,
  ].where((s) => validId(s['booking_id']) != null).toList();
  bool get blocked => extensions.any(
    (e) =>
        !({
              'EXPIRED',
              'CANCELLED',
              'NO_REFEREE_AVAILABLE',
            }.contains(e['booking_status']) &&
            {'REFUNDED', 'FAILED', 'PENDING'}.contains(e['payment_status'])),
  );
}

class BookingSession {
  BookingSession(this.data) : _elapsed = Stopwatch()..start();
  final Json data;
  final Stopwatch _elapsed;
  int? get parent => validId(data['extension_of_booking_id']);
  DateTime? get now => stamp(data['server_time'])?.add(_elapsed.elapsed);
  DateTime? get start => stamp(data['scheduled_start_at']);
  DateTime? get end => stamp(data['scheduled_end_at']);
  String? get state => field(data['session_status']);
  String? get status => field(data['booking_status']);
  bool get open => {
    'PENDING_PAYMENT',
    'SEARCHING',
    'REQUESTED',
    'CONFIRMED',
    'ONGOING',
  }.contains(status);
  bool get paid => data['payment_status'] == 'SUCCESS';
  bool get unstarted =>
      state == 'NOT_STARTED' &&
      stamp(data['started_at'] ?? data['session_started_at']) == null;
  bool get within => now != null && end != null && now!.isBefore(end!);
  int? get remaining {
    final seconds = integer(data['remaining_seconds']);
    if (seconds == null || now == null) return null;
    final left = seconds - _elapsed.elapsed.inSeconds;
    return left < 0 || end != null && !within ? 0 : left;
  }

  bool get canIssue =>
      parent == null &&
      unstarted &&
      paid &&
      status == 'CONFIRMED' &&
      within &&
      start != null &&
      !now!.isBefore(start!.subtract(const Duration(minutes: 15))) &&
      data['can_issue_start_otp'] != false;
  bool get canEnd =>
      state == 'STARTED' &&
      data['can_end_session'] == true &&
      within &&
      (remaining ?? 0) > 0;
  bool get canCancel =>
      open &&
      unstarted &&
      data['can_cancel'] != false &&
      (parent != null ||
          (now != null && start != null && now!.isBefore(start!)));
  bool canExtend(BookingGroup group) =>
      parent == null &&
      paid &&
      within &&
      !group.blocked &&
      data['can_extend'] != false &&
      ((status == 'CONFIRMED' && unstarted) ||
          (status == 'ONGOING' && state == 'STARTED' && (remaining ?? 0) > 0));
}
