import '../../../core/providers/api_state.dart';
import 'package:get_storage/get_storage.dart';
import '../../../models/booking_service.dart';
import '../../../models/referee_info.dart';
import '../../../core/apiServices/user_api.dart';
import '../create_referee_booking.dart';

class RefereeBookingProvider extends ApiState {
  final _api = UserApis();
  final _pending = <int>{};

  bool isUpdating(int bookingId) => _pending.contains(bookingId);

  // Guard the same booking across screens, including parent/child navigation.
  Future<T> _update<T>(int id, Future<T> Function() send) async {
    if (!_pending.add(id)) {
      throw const FormatException('This booking is already being updated.');
    }
    emit();
    try {
      return await send();
    } finally {
      _pending.remove(id);
      emit();
    }
  }

  Future<Json> _send(
    Future<dynamic> Function() call, {
    bool sensitive = false,
  }) => request(
    call,
    (response) => response,
    errorFor: apiMessage,
    sensitive: sensitive,
  );

  Future<Json> quoteBooking(Json payload) =>
      _send(() => _api.quoteBooking(payload));
  Future<Json> readQuote(RefereeBookingDraft draft) => request(
    () => _api.quoteBooking(draft.toCreateBookingPayload()),
    (response) {
      final data = checked(response, 'Price unavailable.');
      final q = obj(data['quote']).isEmpty ? data : obj(data['quote']);
      if (['referee_fee', 'platform_fee', 'total_amount'].any(
        (k) =>
            amount(q[k], q['currency']) == null ||
            (num.tryParse(field(q[k]) ?? '') ?? -1) < 0,
      )) {
        throw const FormatException('Price unavailable. Please refresh.');
      }
      return q;
    },
    errorFor: apiMessage,
  );
  bool matchesQuote(RefereeBookingReceipt receipt, Json quote) {
    if (!receipt.payable || field(quote['currency']) != receipt.currency) {
      return false;
    }
    return ['total_amount', 'referee_fee', 'platform_fee'].every(
      (key) =>
          num.tryParse(field(quote[key]) ?? '') ==
          num.tryParse(field(receipt.serviceData[key]) ?? ''),
    );
  }

  Future<RefereeBookingDraft> createBooking(RefereeBookingDraft draft) =>
      createQuickRefereeBooking(
        draft,
        (body) => _send(() => _api.createRefereeBooking(body)),
      );
  Future<RefereeOfficial> readOfficial(int id, RefereeBookingDraft draft) =>
      request(
        () => _api.getRefereeDetail(
          id,
          draft.copyWith(autoMatch: false).toBookingPayload(),
        ),
        (response) {
          final official = RefereeOfficial.tryParse(
            response['data'],
            fallbackSport: draft.sport,
          );
          if (official == null || official.id != id) {
            throw const FormatException('Referee details unavailable.');
          }
          return official;
        },
        errorFor: apiMessage,
      );
  Future<Json> getRefereeBookings({
    required String filter,
    required int page,
    required int perPage,
  }) => _send(
    () => _api.getRefereeBookings(filter: filter, page: page, perPage: perPage),
  );
  Future<Json> getLastAssignedReferees({
    required int page,
    required int perPage,
  }) => _send(() => _api.getLastAssignedReferees(page: page, perPage: perPage));
  Future<Json> bookingPayments(int id, int page) =>
      _send(() => _api.bookingPayments(id, page), sensitive: true);
  Future<Json> getBookingSession(int id) =>
      _send(() => _api.getBookingSession(id));
  Future<BookingSession> readSession(RefereeBookingReceipt b) async {
    final d = checked(
      await getBookingSession(b.id),
      'Session details are unavailable.',
    );
    if (validId(d['booking_id']) != b.id ||
        field(d['session_status']) == null ||
        (d['booking_source'] != null && d['booking_source'] != 'USER') ||
        (d['extension_of_booking_id'] != null &&
            validId(d['extension_of_booking_id']) != b.extensionOfBookingId)) {
      throw const FormatException('Incomplete session details.');
    }
    return BookingSession({
      ...b.serviceData,
      ...d,
      'extension_of_booking_id': b.extensionOfBookingId,
    });
  }

  Future<Json> getMatchDetail(int id) => _send(() => _api.getMatchDetail(id));
  Future<Json> getTeamPlayers(int id) => _send(() => _api.getTeamPlayers(id));
  Future<int?> captainUserId() async {
    try {
      final data = checked(
        await _send(() => _api.getProfile(), sensitive: true),
      );
      return validId(obj(data['user'])['id']) ??
          validId(data['user_id']) ??
          validId(obj(data['profile'])['user_id']) ??
          validId(data['id']);
    } on FormatException {
      return null;
    }
  }

  Future<Json> captainMatch(int id, Json score) async {
    try {
      final res = obj(await getMatchDetail(id));

      final data = res['success'] == true
          ? obj(res['data'])
          : <String, dynamic>{};
      final match = {...data, ...obj(data['match'])};
      if (validId(match['id'] ?? match['match_id']) != id) return {};
      final combined = {...score, ...match};
      final ids = <int>{
        for (final team in [
          obj(combined['team_a']),
          obj(combined['team_b']),
          ...rows(combined['teams']),
        ])
          if (validId(team['team_id'] ?? team['id']) case final int id) id,
      };
      final teams = rows(combined['teams']);
      final upcoming = preMatch(combined);
      if (upcoming &&
          ids.length == 2 &&
          teams.every(
            (team) =>
                rows(team['players']).isEmpty && rows(team['members']).isEmpty,
          )) {
        final rosters = await Future.wait(
          ids.map((id) async {
            final result = obj(await getTeamPlayers(id));
            final raw = result['data'];
            return <String, dynamic>{
              'team_id': id,
              'players': result['success'] == true
                  ? (raw is List ? raw : obj(raw)['players'])
                  : null,
            };
          }),
        );

        match['teams'] = [...teams, ...rosters];
      }

      return match;
    } on FormatException {
      return {};
    }
  }

  Future<Json> _otp(Future<dynamic> Function() send) async {
    int? status;
    try {
      return await _send(() async {
        final response = await send();
        status = integer(obj(response)['httpStatus']);
        return response;
      }, sensitive: true);
    } on FormatException catch (e) {
      return {'success': false, 'httpStatus': status, 'message': e.message};
    }
  }

  Future<Json> requestCaptainOtp(int id) =>
      _otp(() => _api.requestCaptainOtp(id));
  Future<Json> requestStartOtp(int id) => _otp(() => _api.requestStartOtp(id));
  Future<Json> extendRefereeBooking(int id, {required int additionalHours}) =>
      _update(
        id,
        () => _send(
          () => _api.extendRefereeBooking(id, additionalHours: additionalHours),
        ),
      );
  Future<RefereeBookingReceipt> extend(int id, int hours) async {
    final child = RefereeBookingReceipt.fromJson(
      checked(await extendRefereeBooking(id, additionalHours: hours)),
    );
    if (child.id == id || child.extensionOfBookingId != id) {
      throw const FormatException(
        'Could not confirm the linked booking. Check My Bookings.',
      );
    }
    return child;
  }

  Future<Json> endBookingSession(int id) =>
      _update(id, () => _send(() => _api.endBookingSession(id)));
  Future<Json> cancelBooking(int id) =>
      _update(id, () => _send(() => _api.cancelBooking(id)));

  ApiPage<RefereeBookingReceipt> bookings(String filter) => ApiPage(
    emit,
    (page) async => checked(
      await getRefereeBookings(filter: filter, page: page, perPage: 20),
    ),
    (row) => RefereeBookingReceipt.fromJson(row),
    (item) => item.id,
  );
  ApiPage<LastAssignedReferee> assigned({int limit = 20}) => ApiPage(
    emit,
    (page) async =>
        checked(await getLastAssignedReferees(page: page, perPage: limit)),
    LastAssignedReferee.tryParse,
    (item) => item.assignmentId,
  );
  ApiPage<RefereeOfficial> officials(RefereeBookingDraft draft) => ApiPage(
    emit,
    (page) async => checked(
      await _send(
        () => _api.getAvailableReferees(
          draft.copyWith(autoMatch: false).toBookingPayload(),
          page: page,
        ),
      ),
    ),
    (row) => RefereeOfficial.tryParse(row, fallbackSport: draft.sport),
    (item) => item.id,
  );
  ApiPage<Json> payments(int id) => ApiPage(
    emit,
    (page) async => checked(await bookingPayments(id, page)),
    (row) => row.isEmpty ? null : publicBookingFields(row),
    (row) => field(row['id']),
  );

  Future<RefereeBookingReceipt> payBooking(
    RefereeBookingReceipt booking,
    String method,
  ) => _update(booking.id, () => _checkout(booking, method));

  Future<(RefereeBookingReceipt, BookingSession?, String?)> details(
    int id,
  ) async {
    final b = await readReceipt(id);
    final linked = b.extensionOfBookingId;
    if (linked != null && b.group.id == null) {
      try {
        final parent = await readReceipt(linked);
        if (parent.group.id == linked &&
            parent.group.services.any(
              (entry) => validId(entry['booking_id']) == b.id,
            )) {
          b.serviceData['booking_group'] = parent.group.data;
        }
      } on FormatException {
        /* A child can still be viewed independently. */
      }
    }

    BookingSession? session;
    String? problem;
    if (!{
      'CANCELLED',
      'EXPIRED',
      'NO_REFEREE_AVAILABLE',
      'COMPLETED',
    }.contains(b.bookingStatus)) {
      try {
        session = await readSession(b);
      } on FormatException catch (e) {
        problem = e.message;
      }
    }

    return (b, session, problem);
  }

  Future<RefereeBookingReceipt> readReceipt(int id) async {
    final data = checked(await _send(() => _api.getRefereeBookingDetail(id)));
    final receipt = RefereeBookingReceipt.fromJson(data);
    if (receipt.id != id) {
      throw const FormatException('Unable to confirm the selected booking.');
    }
    return receipt;
  }

  Future<RefereeBookingReceipt> _checkout(
    RefereeBookingReceipt b,
    String method,
  ) async {
    final id = b.id;
    final store = GetStorage();
    final key = 'refereeAttempt.$id';
    final prior = obj(store.read(key));
    final current = await readReceipt(id);
    if (current.paymentStatus == 'SUCCESS') {
      await store.remove(key);
      return current;
    }
    if (!current.payable ||
        current.currency != b.currency ||
        current.totalAmountLabel != b.totalAmountLabel ||
        current.extensionOfBookingId != b.extensionOfBookingId ||
        current.scheduledStartAt != b.scheduledStartAt ||
        current.scheduledEndAt != b.scheduledEndAt) {
      throw const FormatException(
        'Booking or price changed. Reopen the booking to review it.',
      );
    }
    // The receipt check above protects against a completed but interrupted payment.
    final attempt = prior['method'] == method ? field(prior['key']) : null;
    final token =
        attempt ?? 'user-$id-$method-${DateTime.now().microsecondsSinceEpoch}';
    await store.write(key, {'method': method, 'key': token});
    try {
      final wallet = method == 'WALLET';
      final response = await _send(() async {
        final result = await _api.initiateBookingPayment(id, method, token);
        if (obj(result)['httpStatus'] == 422 &&
            obj(result)['success'] != true) {
          await store.remove(key);
        }
        return result;
      }, sensitive: true);
      var data = checked(response);
      if (!wallet) {
        final payment = obj(data['payment']);
        final paymentId = field(payment['gateway_payment_id']);
        final transactionId = field(payment['gateway_transaction_id']);
        if (paymentId == null ||
            transactionId == null ||
            (payment['referee_booking_id'] != null &&
                validId(payment['referee_booking_id']) != id) ||
            (data['booking'] != null &&
                RefereeBookingReceipt.fromJson(data).id != id)) {
          throw const FormatException(
            'Could not verify the payment reference.',
          );
        }
        data = checked(
          await _send(
            () => _api.verifyBookingPayment(id, paymentId, transactionId),
            sensitive: true,
          ),
        );
      }
      final result = RefereeBookingReceipt.fromJson(data);
      final paid = obj(data['payment']);
      if (result.id != id ||
          paid.isEmpty ||
          obj(data['booking']).isEmpty ||
          result.paymentStatus != 'SUCCESS' ||
          (paid['payment_status'] != null &&
              paid['payment_status'] != 'SUCCESS') ||
          (paid['referee_booking_id'] != null &&
              validId(paid['referee_booking_id']) != id)) {
        throw const FormatException(
          'Payment is not confirmed. Check payment history.',
        );
      }
      await store.remove(key);
      return result;
    } on FormatException {
      RefereeBookingReceipt? latest;
      try {
        latest = await readReceipt(id);
      } on FormatException {
        /* Keep the same key for recovery. */
      }
      if (latest?.paymentStatus == 'SUCCESS' ||
          latest?.paymentStatus == 'FAILED') {
        await store.remove(key);
      }
      if (latest?.paymentStatus == 'SUCCESS') return latest!;
      rethrow;
    }
  }
}
