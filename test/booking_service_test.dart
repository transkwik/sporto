import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sporto/screens/referees/referee_extend_booking_screen.dart';
import 'package:sporto/screens/referees/referee_booking_details_screen.dart';
import 'package:sporto/screens/auth/providers/auth_provider.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:io';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sporto/core/apiServices/user_api.dart';
import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sporto/models/booking_service.dart';
import 'package:sporto/models/referee_info.dart';
import 'package:sporto/screens/Matches/captain_action.dart';
import 'package:sporto/screens/referees/booking_history.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  setUpAll(() async {
    temp = await Directory.systemTemp.createTemp('booking-tests-');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => temp.path,
    );
    await GetStorage('GetStorage', temp.path).initStorage;
  });
  tearDownAll(() async {
    await temp.delete(recursive: true);
  });
  void localFonts() {
    // Keep font loading local in the widget test.
    final fonts = [
      for (final variant in [
        'Regular',
        'Medium',
        'SemiBold',
        'Bold',
        'ExtraBold',
      ])
        'Quicksand-$variant.ttf',
    ];
    binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets', (
      message,
    ) async {
      final path = utf8.decode(message!.buffer.asUint8List());
      if (path == 'AssetManifest.bin') {
        return const StandardMessageCodec().encodeMessage({
          for (final f in fonts)
            f: [
              {'asset': f},
            ],
        });
      }
      if (fonts.contains(path)) return ByteData(8);
      return null;
    });
    addTearDown(
      () => binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        null,
      ),
    );
  }

  Widget app(Widget screen) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => RefereeBookingProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
    ],
    child: MaterialApp(home: screen),
  );
  http.Response ok(Json data) =>
      http.Response(jsonEncode({'success': true, 'data': data}), 200);
  final receiptData = <String, dynamic>{
    'id': 87,
    'booking_number': 'BK87',
    'booking_status': 'CONFIRMED',
    'session_status': 'NOT_STARTED',
    'payment_status': 'SUCCESS',
    'currency': 'INR',
    'referee_fee': 100,
    'platform_fee': 0,
    'total_amount': 100,
    'earning_wallet_transaction_id': 900,
    'earning_record_id': 901,
    'booking_group': {
      'original_booking_id': 87,
      'extension_duration_minutes': 60,
      'original_match_id': 502,
      'total_confirmed_duration_minutes': 120,
    },
  };
  testWidgets('extension 422 keeps the route and supports retry', (
    tester,
  ) async {
    localFonts();
    var attempts = 0;
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          app(
            Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RefereeExtendBookingScreen(
                        booking: RefereeBookingReceipt.fromJson(receiptData),
                      ),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        for (var i = 1; i <= 2; i++) {
          await tester.tap(find.text('Create and review extension'));
          await tester.pumpAndSettle();
          expect(find.byType(RefereeExtendBookingScreen), findsOneWidget);
          expect(find.text('Hours unavailable'), findsOneWidget);
          expect(attempts, i);
          await tester.pump(const Duration(seconds: 5));
          await tester.pumpAndSettle();
        }
      },
      () => MockClient((req) async {
        attempts++;
        expect(req.url.path, endsWith('/87/extend'));
        return http.Response(
          '{"errors":{"additional_hours":["Hours unavailable"]}}',
          422,
        );
      }),
    );
  });
  testWidgets(
    'failed details refresh retains booking, financial references and active OTP',
    (tester) async {
      localFonts();
      tester.view.physicalSize = const Size(480, 2800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      int details = 0;
      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            app(
              RefereeBookingDetailsScreen(
                bookingId: 87,
                initialBooking: RefereeBookingReceipt.fromJson(receiptData),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Earning wallet transaction #900'), findsOneWidget);
          expect(find.text('Earning record #901'), findsOneWidget);
          expect(find.text('Original match #502'), findsOneWidget);
          expect(find.text('Confirmed extensions · 60 min'), findsOneWidget);
          await tester.tap(find.text('Get Start Session OTP'));
          await tester.pumpAndSettle();
          expect(find.text('456123'), findsOneWidget);
          await tester
              .widget<RefreshIndicator>(find.byType(RefreshIndicator))
              .onRefresh();
          await tester.pumpAndSettle();
          expect(find.text('Temporary error'), findsOneWidget);
          expect(find.text('Retry'), findsOneWidget);
          expect(find.text('456123'), findsOneWidget);
          expect(find.text('Booking #87'), findsOneWidget);
          await tester.pumpWidget(const SizedBox.shrink());
        },
        () => MockClient((r) async {
          if (r.url.path.endsWith('/otp')) {
            return ok({
              'otp': '456123',
              'phase': 'start',
              'booking_id': 87,
              'expires_at': '2099-01-01T11:00:00Z',
            });
          }
          if (r.url.path.endsWith('/session')) {
            return ok({
              'booking_id': 87,
              'session_status': 'NOT_STARTED',
              'server_time': '2027-01-01T10:00:00Z',
              'scheduled_start_at': '2027-01-01T10:00:00Z',
              'scheduled_end_at': '2027-01-01T11:00:00Z',
            });
          }
          return ++details == 1
              ? ok(receiptData)
              : http.Response('{"message":"Temporary error"}', 503);
        }),
      );
    },
  );
  test(
    'wallet 400 same-method retry reuses key and switching to UPI creates another',
    () async {
      final data = {
        ...receiptData,
        'id': 88,
        'booking_status': 'PENDING_PAYMENT',
        'payment_status': 'PENDING',
      };
      final booking = RefereeBookingReceipt.fromJson(data);
      final keys = <String>[];
      final provider = RefereeBookingProvider();
      addTearDown(provider.dispose);
      await http.runWithClient(
        () async {
          for (final method in ['WALLET', 'WALLET', 'UPI']) {
            await expectLater(
              provider.payBooking(booking, method),
              throwsFormatException,
            );
          }
          expect(keys, hasLength(3));
          expect(keys[0], keys[1]);
          expect(keys[1], isNot(keys[2]));
        },
        () => MockClient((r) async {
          if (r.method == 'GET') return ok(data);
          keys.add(jsonDecode(r.body)['idempotency_key'] as String);
          return http.Response('{"message":"Insufficient funds"}', 400);
        }),
      );
    },
  );
  test(
    'Partner pre-match states are eligible but live and final are excluded',
    () {
      for (final status in [
        'TOSS',
        'TOSS_PENDING',
        'READY',
        'CONFIRMED',
        'LIVE',
        'COMPLETED',
      ]) {
        final teams = captainSides({
          'status_key': status,
          'booking_source': 'PARTNER',
          'team_a': {'id': 9, 'captain_user_id': 42},
        }, 42);
        expect(
          teams,
          {'LIVE', 'COMPLETED'}.contains(status) ? isEmpty : equals({9}),
        );
      }
    },
  );
  testWidgets(
    'captain uses profile fallback, refreshes on conflict, retains code only while visible',
    (tester) async {
      int reads = 0, issued = 0, parents = 0;
      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            app(
              Scaffold(
                body: CaptainAction(
                  matchId: 88,
                  score: const {},
                  refreshParent: () async {
                    parents++;
                  },
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Get Captain OTP'));
          await tester.pumpAndSettle();
          expect(parents, 1);
          expect(reads, 2);
          await tester.tap(find.text('Get Captain OTP'));
          await tester.pumpAndSettle();
          expect(find.text('123456'), findsOneWidget);
          binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
          await tester.pump();
          expect(find.text('123456'), findsOneWidget);
          binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
          // Hidden apps do not paint until frames are enabled again.
          binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
          binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
          await tester.pump();
          expect(find.text('123456'), findsNothing);
          await tester.pumpWidget(const SizedBox.shrink());
        },
        () => MockClient((req) async {
          if (req.url.path.endsWith('/profile')) {
            return ok({
              'user': {'id': 42},
            });
          }
          if (req.method == 'POST') {
            if (++issued == 1) {
              return http.Response('{"message":"Conflict"}', 409);
            }
            return ok({
              'match_id': 88,
              'team_id': 9,
              'team_slot': 'A',
              'verified': false,
              'otp': '123456',
              'expires_at': '2099-01-01T11:00:00Z',
            });
          }
          reads++;
          return ok({
            'id': 88,
            'status_key': 'TOSS_PENDING',
            'booking_source': 'PARTNER',
            'team_a': {'id': 9, 'captain_user_id': 42},
          });
        }),
      );
    },
  );
  test(
    'checkout detects fee changes and never retains nested payment secrets',
    () {
      final provider = RefereeBookingProvider();
      addTearDown(provider.dispose);
      final quote = {
        'currency': 'INR',
        'referee_fee': 100,
        'platform_fee': 0,
        'total_amount': 100,
      };
      final receipt = RefereeBookingReceipt.fromJson({
        ...quote,
        'id': 100,
        'booking_status': 'PENDING_PAYMENT',
        'payment_status': 'PENDING',
        'payment': {
          'gateway_payment_id': 'hidden',
          'idempotency_key': 'hidden',
          'status': 'PENDING',
        },
        'booking_group': {
          'services': [
            {'otp': 'hidden', 'booking_id': 100},
          ],
        },
      });
      expect(provider.matchesQuote(receipt, quote), isTrue);
      expect(
        provider.matchesQuote(receipt, {...quote, 'currency': 'USD'}),
        isFalse,
      );
      expect(
        provider.matchesQuote(receipt, {...quote, 'referee_fee': null}),
        isFalse,
      );
      expect(
        provider.matchesQuote(receipt, {...quote, 'total_amount': '101'}),
        isFalse,
      );
      expect(jsonEncode(receipt.serviceData), isNot(contains('hidden')));
      expect(receipt.serviceData['payment']['status'], 'PENDING');
    },
  );
  test(
    'Quick Book requires a complete quote before creating a pending booking',
    () async {
      final provider = RefereeBookingProvider();
      addTearDown(provider.dispose);
      final draft = RefereeBookingDraft(
        sport: 'Cricket',
        sportId: 7,
        autoMatch: true,
        location: 'Ground',
        venueName: 'Ground',
        city: 'Hyderabad',
        startAt: DateTime(2027, 1, 3, 10),
        durationMinutes: 60,
      );
      final paths = <String>[];
      final price = {
        'currency': 'INR',
        'referee_fee': 100,
        'platform_fee': 0,
        'total_amount': 100,
      };
      await http.runWithClient(
        () async {
          await expectLater(provider.readQuote(draft), throwsFormatException);
          expect(provider.errorMessage, isNotEmpty);
          final quote = await provider.readQuote(draft);
          expect(quote['platform_fee'], 0);
          expect(provider.errorMessage, isNull);
          expect(paths, ['quote', 'quote']);
          final created = await provider.createBooking(draft);
          expect(created.booking?.id, 51);
          expect(paths, ['quote', 'quote', 'create']);
          expect(provider.isLoading, isFalse);
        },
        () => MockClient((r) async {
          paths.add(r.url.pathSegments.last);
          expect(jsonDecode(r.body)['booking_method'], 'QUICK');
          return http.Response(
            jsonEncode({
              'success': true,
              'data': paths.length == 1
                  ? {
                      'quote': {'total_amount': null},
                    }
                  : paths.last == 'quote'
                  ? {'quote': price}
                  : {...price, 'id': 51, 'booking_status': 'PENDING_PAYMENT'},
            }),
            200,
          );
        }),
      );
    },
  );
  test(
    'booking pagination ignores superseded reads and duplicate rows, and retries failed pages',
    () async {
      final provider = RefereeBookingProvider();
      addTearDown(provider.dispose);
      final results = provider.bookings('all');
      final first = Completer<http.Response>(), started = Completer<void>();
      int calls = 0;
      http.Response page(int n, List<int> ids) => http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'data': [
              for (final id in ids) {'id': id},
            ],
            'current_page': n,
            'last_page': 2,
            'total': 2,
          },
        }),
        200,
      );
      await http.runWithClient(
        () async {
          final stale = results.fetch();
          await started.future;
          await results.fetch(isRefresh: true);
          first.complete(page(1, [99]));
          await stale;
          expect(results.items.single.id, 4);
          await results.fetch();
          expect(results.error, 'Invalid page');
          expect(results.currentPage, 1);
          expect(results.isFetchingMore, isFalse);
          await results.fetch();
          expect(results.items.map((b) => b.id), [4, 5]);
          expect(results.hasMore, isFalse);
          expect(results.error, isNull);
          expect(provider.isLoading, isFalse);
        },
        () => MockClient((req) async {
          calls++;
          if (calls == 1) {
            started.complete();
            return first.future;
          }
          if (calls == 2) return page(1, [4]);
          expect(jsonDecode(req.body)['page'], 2);
          if (calls == 3) {
            return http.Response(
              '{"errors":{"page":["","Invalid page"]},"message":"Rejected"}',
              422,
            );
          }
          return page(2, [4, 5]);
        }),
      );
    },
  );
  test(
    'missing official values remain unknown and real zeros remain visible',
    () {
      final empty = RefereeOfficial.tryParse({
        'id': 1,
        'rating_average': 'NaN',
        'distance_km': -2,
      }, fallbackSport: 'Cricket')!;
      expect(empty.available, isNull);
      expect(empty.matches, isNull);
      expect(empty.ratingDisplayLabel, '—');
      expect(empty.shortDistanceLabel, '—');
      final known = RefereeOfficial.tryParse({
        'id': 1,
        'rating_average': 0,
        'matches_handled_count': 0,
        'distance_km': 0,
        'available': false,
      }, fallbackSport: 'Cricket')!;
      expect(known.matches, 0);
      expect(known.ratingDisplayLabel, '0.0');
      expect(known.shortDistanceLabel, '0.0 km');
      expect(known.availabilityLabel, 'Busy');
    },
  );
  test('OTP errors retain status without storing a code or message', () async {
    final provider = RefereeBookingProvider();
    addTearDown(provider.dispose);
    await http.runWithClient(
      () async {
        final result = await provider.requestCaptainOtp(100);
        expect(result['httpStatus'], 409);
        expect(result['success'], false);
        expect(provider.errorMessage, isNull);
        expect(provider.successMessage, isNull);
      },
      () => MockClient(
        (_) async => http.Response('{"message":"Already verified"}', 409),
      ),
    );
  });
  test(
    'booking provider uses the guide routes without logging OTPs or checkout details',
    () async {
      final provider = RefereeBookingProvider();
      addTearDown(provider.dispose);
      final requests = <http.Request>[];
      final logs = <String>[];
      final original = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) =>
          logs.add(message ?? '');
      addTearDown(() => debugPrint = original);
      await http.runWithClient(
        () async {
          await provider.quoteBooking({'sport_id': 5});
          await provider.getRefereeBookings(
            filter: 'all',
            page: 1,
            perPage: 20,
          );
          await provider.getLastAssignedReferees(page: 2, perPage: 20);
          await provider.extendRefereeBooking(100, additionalHours: 1);
          await provider.getBookingSession(200);
          await provider.bookingPayments(200, 1);
          await provider.cancelBooking(200);
          await provider.requestCaptainOtp(301);
          await provider.requestStartOtp(100);
        },
        () => MockClient((request) async {
          requests.add(request);
          return http.Response('{"success":true,"data":{"otp":"678901"}}', 200);
        }),
      );
      expect(logs, isEmpty);
      expect(
        requests.map(
          (r) => '${r.method} ${r.url.path.replaceFirst("/api/v1/user/", "")}',
        ),
        [
          'POST referee-booking/quote',
          'POST referee-booking/list',
          'GET referee-booking/last-assigned',
          'POST referee-booking/100/extend',
          'GET referee-booking/200/session',
          'GET referee-booking/200/payments',
          'POST referee-booking/200/cancel',
          'POST matches/301/captain-otp',
          'POST referee-booking/100/session/otp',
        ],
      );
      expect(jsonDecode(requests[1].body), {
        'filter': 'all',
        'page': 1,
        'per_page': 20,
      });
      expect(requests[2].url.queryParameters, {'page': '2', 'per_page': '20'});
      expect(jsonDecode(requests[3].body), {'additional_hours': 1});
      expect(jsonDecode(requests[7].body), isEmpty);
      expect(jsonDecode(requests[8].body), {'phase': 'start'});
    },
  );

  test(
    'owner and captain requests use separate routes and retain HTTP errors',
    () async {
      final requests = <http.Request>[];
      await http.runWithClient(
        () async {
          final a = UserApis();
          final limited = await a.requestCaptainOtp(501);
          expect(limited['httpStatus'], 429);
          expect(apiMessage(limited, 'unknown'), 'Wait before retrying');
          expect(() => checked(limited), throwsFormatException);
          final empty = await a.requestStartOtp(101);
          expect(() => checked(empty), throwsFormatException);
          await a.endBookingSession(202);
        },
        () => MockClient((req) async {
          requests.add(req);
          return req.url.path.endsWith('captain-otp')
              ? http.Response('{"message":"Wait before retrying"}', 429)
              : http.Response('', 200);
        }),
      );
      expect(requests.map((r) => r.method), everyElement('POST'));
      expect(requests.map((r) => r.url.path), [
        '/api/v1/user/matches/501/captain-otp',
        '/api/v1/user/referee-booking/101/session/otp',
        '/api/v1/user/referee-booking/202/session/end',
      ]);
      expect(requests.map((r) => jsonDecode(r.body)), [
        {},
        {'phase': 'start'},
        {},
      ]);
    },
  );
  test(
    'interrupted extension checkout keeps its key and verifies only the child attempt',
    () async {
      final child = <String, dynamic>{
        'id': 202,
        'extension_of_booking_id': 101,
        'payment_status': 'PENDING',
        'booking_status': 'PENDING_PAYMENT',
        'total_amount': '220',
        'referee_fee': '200',
        'platform_fee': '20',
        'currency': 'INR',
      };
      final pending = RefereeBookingReceipt.fromJson(child);
      final calls = <http.Request>[];
      final payment = {
        'referee_booking_id': 202,
        'gateway_payment_id': 'p',
        'gateway_transaction_id': 't',
      };
      await http.runWithClient(
        () async {
          final provider = RefereeBookingProvider();
          await expectLater(
            provider.payBooking(pending, 'UPI'),
            throwsFormatException,
          );
          final result = await provider.payBooking(pending, 'UPI');
          expect(result.bookingStatus, 'REQUESTED');
          expect(result.extensionOfBookingId, 101);
        },
        () => MockClient((req) async {
          if (req.method == 'GET') {
            return http.Response(
              jsonEncode({'success': true, 'data': child}),
              200,
            );
          }
          calls.add(req);
          if (calls.length == 1) return http.Response('', 503);
          final verified = req.url.path.endsWith('/verify');
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'payment': payment,
                'booking': {
                  ...child,
                  if (verified) ...{
                    'payment_status': 'SUCCESS',
                    'booking_status': 'REQUESTED',
                  },
                },
              },
            }),
            200,
          );
        }),
      );
      expect(calls.length, 3);
      expect(
        calls.map((c) => c.url.path),
        everyElement(contains('/202/payment/')),
      );
      expect(jsonDecode(calls[0].body), jsonDecode(calls[1].body));
      expect(jsonDecode(calls[2].body), {
        'payment_id': 'p',
        'transaction_id': 't',
      });
    },
  );
  final data = <String, dynamic>{
    'booking_id': 101,
    'payment_status': 'SUCCESS',
    'booking_status': 'CONFIRMED',
    'session_status': 'NOT_STARTED',
    'scheduled_start_at': '2026-12-10T12:00:00Z',
    'scheduled_end_at': '2026-12-10T14:00:00Z',
    'server_time': '2026-12-10T11:45:00Z',
  };
  test('original OTP window and cancellation cutoff use server time', () {
    final before = BookingSession({
      ...data,
      'server_time': '2026-12-10T11:44:00Z',
    });
    expect(before.canIssue, false);
    expect(before.canCancel, true);
    expect(BookingSession(data).canIssue, true);
    final start = BookingSession({
      ...data,
      'server_time': data['scheduled_start_at'],
    });
    expect(start.canCancel, false);
    expect(start.canIssue, true);
    expect(start.remaining, isNull);
    expect(start.canEnd, false);
  });
  test(
    'child can cancel after schedule until started, never issues an OTP or extends',
    () {
      final child = {
        ...data,
        'booking_id': 202,
        'extension_of_booking_id': 101,
        'server_time': '2026-12-10T12:10:00Z',
      };
      final s = BookingSession(child);
      expect(s.canCancel, true);
      expect(s.canIssue, false);
      expect(s.canExtend(BookingGroup({})), false);
      final active = BookingSession({
        ...child,
        'session_status': 'STARTED',
        'booking_status': 'ONGOING',
        'can_end_session': true,
        'remaining_seconds': 120,
      });
      expect(active.canCancel, false);
      expect(active.canEnd, true);
      expect(
        BookingSession({
          ...active.data,
          'server_time': data['scheduled_end_at'],
        }).canEnd,
        false,
      );
      expect(
        BookingSession({...active.data, 'remaining_seconds': null}).canEnd,
        false,
      );
    },
  );
  test('invalid or missing session cannot start or end service', () {
    for (final t in [null, '', 'bad']) {
      final s = BookingSession({...data, 'server_time': t});
      expect(
        s.canIssue || s.canEnd || s.canCancel || s.canExtend(BookingGroup({})),
        false,
      );
    }
    for (final d in [
      null,
      {},
      [],
      {'success': true, 'data': null},
      {'success': true, 'data': {}},
    ]) {
      expect(() => checked(d), throwsFormatException);
    }
  });
  test(
    'group permits another extension only after failed or cleared terminal attempt',
    () {
      final s = BookingSession(data);
      BookingGroup group(String state, String payment) => BookingGroup({
        'extensions': [
          {
            'booking_id': 202,
            'booking_status': state,
            'payment_status': payment,
          },
        ],
      });
      expect(s.canExtend(group('REQUESTED', 'SUCCESS')), false);
      expect(s.canExtend(group('COMPLETED', 'SUCCESS')), false);
      expect(s.canExtend(group('EXPIRED', 'SUCCESS')), false);
      expect(s.canExtend(group('EXPIRED', 'REFUNDED')), true);
    },
  );
  test(
    'booking receipt does not turn missing amounts into zero or expose detail OTPs',
    () {
      final r = RefereeBookingReceipt.fromJson({
        'id': 202,
        'extension_of_booking_id': 101,
        'booking_number': '',
        'otp': '000123',
        'booking_group': null,
        'referee_fee': '',
        'platform_fee': '0',
        'total_amount': null,
      });
      expect(r.bookingNumber, '#202');
      expect(r.totalAmountLabel, '—');
      expect(r.platformFeeLabel, '₹0.00');
      expect(r.payable, false);
      expect(r.group.services, isEmpty);
      expect(r.serviceData.containsKey('otp'), false);
      expect(
        () => RefereeBookingReceipt.fromJson({'id': 2, 'booking_id': 1}),
        throwsFormatException,
      );
      expect(
        () => RefereeBookingReceipt.fromJson({
          'id': 2,
          'booking_source': 'PARTNER',
        }),
        throwsFormatException,
      );
    },
  );
  test('simulated refunds do not show a ledger reference', () {
    final text = refundLabel({
      'simulated': true,
      'status': 'REFUNDED',
      'wallet_transaction_reference': 'hidden',
      'amount': '210.00',
      'currency': 'INR',
    }, null);
    expect(text, contains('Simulated'));
    expect(text, isNot(contains('hidden')));
    expect(refundLabel({}, null), isEmpty);
  });
  test('captain visibility respects participant identity, scope and state', () {
    final m = {
      'status_key': 'UPCOMING',
      'teams': [
        {
          'id': 11,
          'players': [
            {'user_id': 7, 'is_captain': true},
          ],
        },
        {'id': 12, 'captain_user_id': 8},
      ],
    };
    expect(captainSides(m, 7), {11});
    expect(captainSides(m, 8), {12});
    expect(captainSides(m, 9), isEmpty);
    expect(captainSides({...m, 'booking_source': 'USER'}, 7), isEmpty);
    expect(captainSides({...m, 'status_key': 'LIVE'}, 7), isEmpty);
    expect(captainSides({}, 7), isEmpty);
  });
  test('stored timezone is independent from the device', () {
    final b = RefereeBookingReceipt.fromJson({
      'id': 1,
      'timezone': 'Asia/Kolkata',
      'scheduled_start_at': '2026-12-10T20:30:00Z',
    });
    expect(b.formattedDateLabel, '11 Dec 2026');
    expect(b.formattedStartTimeLabel, '2:00 AM');
  });
}
