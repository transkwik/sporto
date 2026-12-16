import 'package:geolocator/geolocator.dart';
import 'package:sporto/screens/playground/widgets/marketplace_filters.dart';
import 'package:sporto/screens/home/team_invitations_screen.dart';
import 'package:sporto/screens/auth/providers/location_provider.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:sporto/core/apiServices/user_api.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sporto/screens/auth/providers/auth_provider.dart';
import 'package:sporto/screens/playground/join_team_list_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sporto/screens/playground/marketplace.dart';
import 'package:sporto/screens/playground/providers/marketplace_provider.dart';

import 'package:sporto/screens/playground/widgets/playground_team_card.dart';
import 'package:sporto/screens/home/providers/home_provider.dart';

http.Response ok(Object? data, {int status = 200, RowData? meta}) =>
    http.Response(
      jsonEncode({
        'success': true,
        'data': data,
        if (meta != null) 'meta': meta,
      }),
      status,
    );
RowData player(int id) => {'user_id': id, 'is_available': true};

class _Gps extends LocationProvider {
  @override
  Future<Position> searchPosition() async => Position(
    latitude: 17.44,
    longitude: 78.33,
    timestamp: DateTime.utc(2026),
    accuracy: 10,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  setUpAll(() async {
    temp = await Directory.systemTemp.createTemp('marketplace-tests-');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => temp.path,
    );
    await GetStorage('GetStorage', temp.path).initStorage;
    GetStorage().writeInMemory('authToken', 'test-token');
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

  testWidgets('profile location failure still applies city, GPS and radius', (
    tester,
  ) async {
    final location = _Gps();
    addTearDown(location.dispose);
    location.setLocation(await location.searchPosition(), 'Kondapur');
    BrowseFilters? result;
    final pendingSave = Completer<http.Response>();
    int puts = 0;
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          ChangeNotifierProvider<LocationProvider>.value(
            value: location,
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () async {
                      result = await showModalBottomSheet<BrowseFilters>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => const MarketplaceFilters(
                          players: true,
                          initial: (
                            city: 'Hyderabad',
                            origin: (latitude: 1.0, longitude: 1.0),
                            radius: 10.0,
                          ),
                        ),
                      );
                    },
                    child: const Text('Filters'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Filters'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(Checkbox));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();
        expect(puts, 1);
        expect(result, (
          city: 'Hyderabad',
          origin: (latitude: 17.44, longitude: 78.33),
          radius: 10.0,
        ));
        pendingSave.complete(http.Response('{"message":"Unavailable"}', 503));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Could not save your profile location'),
          findsOneWidget,
        );
        await location.saveMarketplaceLocation(await location.searchPosition());
        expect(location.address, 'Kondapur');
      },
      () => MockClient((r) async {
        expect(r.method, 'PUT');
        expect(r.url.path, endsWith('/location'));
        if (++puts == 1) return pendingSave.future;
        return ok({});
      }),
    );
  });
  test(
    'captain invite keeps page two and marks only the confirmed player sent',
    () async {
      final model = MarketplaceProvider(players: true, user: 31);
      addTearDown(model.dispose);
      int searches = 0;
      await http.runWithClient(
        () async {
          await model.refresh();
          await Future<void>.delayed(Duration.zero);
          await model.fetch();
          expect(model.results.currentPage, 2);
          expect(await model.sendInvite(22), isTrue);
          expect(model.invited, contains((1, 22)));
          expect(model.results.currentPage, 2);
          expect(model.results.items.map((r) => r['user_id']), [21, 22]);
          expect(searches, 2);
        },
        () => MockClient((r) async {
          switch (r.url.pathSegments.last) {
            case 'sports':
              return ok([
                {'id': 4, 'name': 'Cricket'},
              ]);
            case 'player-availability':
              return ok([]);
            case 'my-teams':
              return ok([
                {'id': 1, 'name': 'A', 'captain_user_id': 31, 'sport_id': 4},
              ]);
            case 'search':
              return ok({
                'players': [player(20 + ++searches)],
                'pagination': {'last_page': 3},
              });
            case 'invitations':
              return ok({}, status: 201);
            default:
              throw StateError('Unexpected marketplace request');
          }
        }),
      );
    },
  );
  test(
    'captain requests accept flat and paginated responses with independent totals',
    () async {
      final home = HomeProvider();
      addTearDown(home.dispose);
      final envelope = [
        ok([
          {'id': 8},
        ]),
        ok({
          'data': [
            {'id': 1},
          ],
          'total': 2,
          'current_page': 1,
          'last_page': 2,
        }),
        ok({
          'data': [
            {'id': 2},
          ],
          'total': 2,
          'current_page': 2,
          'last_page': 2,
        }),
      ];
      await http.runWithClient(
        () async {
          await home.fetchCaptainJoinRequests();
          expect(home.pendingJoinRequestCount, 1);
          expect(home.captainHasMore, false);
          await home.fetchCaptainJoinRequests();
          expect(home.captainHasMore, true);
          expect(home.pendingJoinRequestCount, 2);
          await home.fetchCaptainJoinRequests(isRefresh: false);
          expect(home.captainRequests.map((row) => row['id']), [1, 2]);
          expect(home.captainHasMore, false);
        },
        () => MockClient((req) async {
          expect(
            req.url.queryParameters['page'],
            envelope.length == 1 ? '2' : null,
          );
          return envelope.removeAt(0);
        }),
      );
    },
  );
  testWidgets('invitation count uses metadata even with one loaded item', (
    tester,
  ) async {
    localFonts();
    final home = HomeProvider();
    addTearDown(home.dispose);
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: home,
            child: const MaterialApp(home: TeamInvitationsScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('You have 32 pending invitations'), findsOneWidget);
        expect(home.pendingInvitationsCount, 32);
      },
      () => MockClient(
        (_) async => ok(
          [
            {'id': 1},
          ],
          meta: {'total': '32', 'last_page': 4},
        ),
      ),
    );
  });
  test(
    'toggle rejects contradictory server confirmation and releases its lock',
    () async {
      final model = MarketplaceProvider();
      addTearDown(model.dispose);
      final responses = [
        ok([]),
        ok({'sport_id': 9, 'is_available': false}),
        ok({'sport_id': 9, 'is_available': true}),
      ];
      await http.runWithClient(() async {
        await model.refreshAvailability();
        await model.updateAvailability(9, true);
        expect(model.availability.value(9)?.available, false);
        expect(model.availability.error(9), isNotNull);
        expect(model.availability.busy, false);
        await model.updateAvailability(9, true);
        expect(model.availability.value(9)?.available, true);
        expect(model.availability.error(9), isNull);
      }, () => MockClient((_) async => responses.removeAt(0)));
    },
  );
  test(
    'Maps lookup encodes user text and never sends a Sporto session',
    () async {
      final provider = LocationProvider();
      addTearDown(provider.dispose);
      const input = 'Ground & Park #2';
      final storage = GetStorage();
      final previous = storage.read('authToken');
      await storage.write('authToken', 'mock-session');
      addTearDown(() async {
        if (previous == null) {
          await storage.remove('authToken');
        } else {
          await storage.write('authToken', previous);
        }
      });
      await http.runWithClient(
        () async {
          expect(await provider.predictions(' '), isNull);
          expect((await provider.predictions(input))?['predictions'], isEmpty);
          expect(provider.isLoading, false);
        },
        () => MockClient((r) async {
          expect(r.url.host, 'maps.googleapis.com');
          expect(r.url.queryParameters['input'], input);
          expect(r.headers.containsKey('Authorization'), false);
          return http.Response(
            '{"status":"ZERO_RESULTS","predictions":[]}',
            200,
          );
        }),
      );
    },
  );
  test(
    'empty or malformed invitations do not retain stale actionable records',
    () async {
      final home = HomeProvider();
      addTearDown(home.dispose);
      final page = home.invitationResults(() => '');
      final responses = [
        ok([
          null,
          {
            'id': 1,
            'team': {'team_name': ' ', 'logo_url': false},
          },
        ]),
        ok(null),
        ok([]),
      ];
      await http.runWithClient(() async {
        await page.fetch();
        expect(page.items.single.teamName, 'No data');
        expect(page.items.single.logoUrl, isNull);
        await page.fetch(isRefresh: true);
        expect(page.items, isEmpty);
        expect(page.error, isNotEmpty);
        await page.fetch(isRefresh: true);
        expect(page.error, isNull);
        expect(page.items, isEmpty);
        expect(page.hasMore, isFalse);
      }, () => MockClient((_) async => responses.removeAt(0)));
    },
  );
  test(
    'availability starts off without writes, locks per sport and preserves roles',
    () async {
      final provider = MarketplaceProvider();
      addTearDown(provider.dispose);
      final state = provider.availability;
      final pending = Completer<http.Response>();
      final started = Completer<void>();
      final bodies = <RowData>[];
      await http.runWithClient(
        () async {
          await state.refresh();
          expect(state.value(8)?.available, false);
          expect(state.value(9)?.available, true);
          expect(bodies, isEmpty);
          final first = state.save(9, false);
          await started.future;
          await state.save(9, false);
          await state.refresh();
          expect(state.saving(9), true);
          await state.save(8, true);
          expect(state.value(8)?.available, true);
          expect(bodies.length, 2);
          expect(bodies.first, {'sport_id': 9, 'is_available': false});
          pending.complete(
            ok({
              ...bodies.first,
              'player_role': {'id': 3, 'name': 'Batter'},
            }),
          );
          await first;
          expect(state.value(9)?.available, false);
          expect(state.value(9)?.roleId, 3);
          expect(state.value(8)?.available, true);
          await state.save(8, true, changeRole: true, roleId: 1);
          expect(bodies.last['sport_player_role_id'], 1);
          await state.save(8, true, changeRole: true);
          expect(bodies.last, {
            'sport_id': 8,
            'is_available': true,
            'sport_player_role_id': null,
          });
        },
        () => MockClient((req) async {
          expect(req.url.path, '/api/v1/user/player-availability');
          expect(req.headers['Authorization'], 'Bearer test-token');
          if (req.method == 'GET') {
            return ok([
              {
                'sport_id': 9,
                'is_available': true,
                'player_role': {'id': 3},
              },
            ]);
          }
          expect(req.method, 'PUT');
          final body = jsonDecode(req.body) as RowData;
          bodies.add(body);
          if (body['sport_id'] == 9) {
            started.complete();
            return pending.future;
          }
          return ok(body);
        }),
      );
    },
  );

  test(
    'bad reads do not become off, failed or mismatched writes retain confirmed value',
    () async {
      final provider = MarketplaceProvider();
      addTearDown(provider.dispose);
      final state = provider.availability;
      final responses = [
        ok(null),
        ok([]),
        http.Response(
          '{"errors":{"sport_player_role_id":["Invalid role"]}}',
          422,
        ),
        ok({'sport_id': 7, 'is_available': true}),
        http.Response('', 503),
      ];
      await http.runWithClient(() async {
        await state.refresh();
        expect(state.value(9), isNull);
        await state.save(9, true);
        await state.refresh();
        await state.save(9, true);
        expect(state.error(9), 'Invalid role');
        await state.save(9, true);
        expect(state.value(7)?.available, false);
        await state.save(9, true);
        expect(state.value(9)?.available, false);
        expect(state.busy, false);
        expect(responses, isEmpty);
      }, () => MockClient((r) async => responses.removeAt(0)));
    },
  );

  test('sport catalog tolerates missing roles and excludes invalid IDs', () {
    final list = Sport.parse([
      null,
      {},
      {'id': 0, 'name': 'Fake'},
      {
        'id': 42,
        'name': 'Football',
        'player_roles': [
          null,
          {'id': 5, 'name': 'Forward'},
        ],
      },
      {'id': '6', 'name': 'Other', 'player_roles': null},
    ]);
    expect(list.first.roles, {5: 'Forward'});
    expect(list.last.roles, isEmpty);
  });

  test(
    'player filters omit empty values, reject late reads and paginate independently of teams',
    () async {
      final results = BrowseResults();
      final pending = Completer<http.Response>();
      final started = Completer<void>();
      final requests = <RowData>[];
      await http.runWithClient(
        () async {
          final late = results.fetch(sport: 9, players: true);
          await started.future;
          results.reset();
          await results.fetch(
            sport: 5,
            players: true,
            role: 3,
            name: ' Asha ',
            city: ' Hyderabad ',
            origin: (latitude: 17.0, longitude: 78.0),
            radius: 20,
            self: 44,
          );
          expect(requests.first, {'sport_id': 9, 'page': 1, 'per_page': 20});
          expect(requests.last, {
            'sport_id': 5,
            'page': 1,
            'per_page': 20,
            'sport_player_role_id': 3,
            'search': 'Asha',
            'city': 'Hyderabad',
            'latitude': 17,
            'longitude': 78,
            'radius_km': 20,
          });
          pending.complete(
            ok({
              'players': [player(99)],
            }),
          );
          await late;
          expect(results.items.single['user_id'], 11);
          expect(results.more, true);
          await results.fetch(sport: 5, players: true, self: 44);
          expect(requests.last['page'], 2);
          expect(results.more, false);
          results.reset();
          await results.fetch(
            sport: 5,
            players: false,
            role: 9,
            city: 'Hyderabad',
            radius: 10,
          );
          expect(requests.last, {'sport_id': 5, 'page': 1, 'per_page': 20});
          expect(results.more, true);
        },
        () => MockClient((req) async {
          final body = jsonDecode(req.body) as RowData;
          requests.add(body);
          if (req.url.path.endsWith('/teams/available')) {
            return ok([], meta: {'last_page': 2});
          }
          expect(req.url.path.endsWith('/players/search'), true);
          if (body['sport_id'] == 9) {
            started.complete();
            return pending.future;
          }
          return ok({
            'players': [
              null,
              player(11),
              player(44),
              {'user_id': 8, 'is_available': false},
            ],
            'pagination': {'last_page': 2},
          });
        }),
      );
    },
  );

  test(
    'captain scope, invite payload, duplicate and non-201 handling',
    () async {
      final api = MarketplaceProvider();
      final responses = [
        ok({}, status: 201),
        http.Response('{"message":"Already invited"}', 400),
        ok({}),
      ];
      await http.runWithClient(
        () async {
          expect(await api.ownedTeams(4, 31), {1: 'A'});
          await api.invite(1, 22);
          await expectLater(
            api.invite(1, 22),
            throwsA(
              isA<FormatException>().having(
                (e) => e.message,
                'message',
                'Already invited',
              ),
            ),
          );
          await expectLater(api.invite(1, 22), throwsFormatException);
        },
        () => MockClient((req) async {
          if (req.method == 'GET') {
            expect(req.url.queryParameters, {
              'role': 'CAPTAIN',
              'sport_id': '4',
              'page': '1',
              'per_page': '20',
            });
            return ok([
              {'id': 1, 'name': 'A', 'captain_user_id': 31, 'sport_id': 4},
              {'id': 2, 'captain_user_id': 32},
              {'id': 3, 'is_captain': true, 'sport_id': 8},
              {
                'id': 4,
                'captain_user_id': 31,
                'permissions': {'can_invite': false},
              },
              {'id': 5},
            ]);
          }
          expect(req.url.path.endsWith('/teams/1/invitations'), true);
          expect(jsonDecode(req.body), {'user_id': 22});
          return responses.removeAt(0);
        }),
      );
    },
  );

  test('join needs 201 and membership takes precedence over pending', () async {
    final home = HomeProvider();
    var status = 200;
    await http.runWithClient(() async {
      await home.joinTeamRequest(8);
      expect(home.hasRequestedToJoin(8), false);
      status = 201;
      await home.joinTeamRequest(8);
      expect(teamAction({}, home.hasRequestedToJoin(8)), 'Request Sent');
      expect(
        teamAction({
          'membership': {'is_member': true},
        }, true),
        'Joined',
      );
      expect(teamAction({}, false), 'Join Team');
    }, () => MockClient((req) async => ok({}, status: status)));
  });

  test('toggle logs and confirmed state survive rejected OFF then retry', () async {
    final model = MarketplaceProvider();
    addTearDown(model.dispose);
    final logs = <String>[];
    final oldPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => logs.add(message ?? '');
    addTearDown(() => debugPrint = oldPrint);
    final states = <bool?>[];
    model.addListener(
      () => states.add(model.availability.value(42)?.available),
    );
    final responses = [
      ok([]),
      ok({'sport_id': 42, 'is_available': true}),
      http.Response('{"message":"Try again"}', 503),
      ok({'sport_id': 42, 'is_available': false}),
      ok([
        {'sport_id': 42, 'is_available': false},
      ]),
    ];
    await http.runWithClient(() async {
      await model.refreshAvailability();
      await model.updateAvailability(42, true);
      expect(states.last, true);
      await model.updateAvailability(42, false);
      expect(states.last, true);
      expect(model.availability.error(42), 'Try again');
      await model.updateAvailability(42, false);
      expect(states.last, false);
      expect(model.availability.error(42), isNull);
      await model.refreshAvailability();
      expect(states.last, false);
    }, () => MockClient((req) async => responses.removeAt(0)));
    expect(responses, isEmpty);
    expect(
      logs,
      contains(
        '[Marketplace] PUT /api/v1/user/player-availability request sport_id=42 is_available=true',
      ),
    );
    expect(
      logs,
      contains(
        '[Marketplace] PUT /api/v1/user/player-availability HTTP 200 success=true sport_id=42 is_available=false',
      ),
    );
    expect(logs.join(), contains('HTTP 503 success=false'));
    expect(logs.join(), isNot(contains('test-token')));
  });

  test(
    'location, invite and join decision routes hide private fields in debug logs',
    () async {
      final api = UserApis();
      final routes = <String>[];
      final logs = <String>[];
      final oldPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) =>
          logs.add(message ?? '');
      addTearDown(() => debugPrint = oldPrint);
      await http.runWithClient(
        () async {
          await api.updateLatLong({
            'latitude': 17.123456,
            'longitude': 78.123456,
          });
          await api.getInvitations(1, 20, 'private-query');
          await api.acceptInvitation(1);
          await api.rejectInvitation(2);
          await api.getCaptainJoinRequests();
          await api.acceptCaptainJoinRequest(3);
          await api.rejectCaptainJoinRequest(4);
          await api.searchPlayers({'sport_id': 42, 'search': 'private-query'});
        },
        () => MockClient((req) async {
          routes.add(
            '${req.method} ${req.url.path.replaceFirst("/api/v1/user/", "")}',
          );
          return ok({'display_name': 'private-response'});
        }),
      );
      expect(routes, [
        'PUT location',
        'GET invitations',
        'POST invitations/1/accept',
        'POST invitations/2/reject',
        'GET team-join-requests',
        'POST team-join-requests/3/accept',
        'POST team-join-requests/4/reject',
        'POST players/search',
      ]);
      expect(
        logs.where((s) => s.contains('HTTP 200')),
        hasLength(routes.length),
      );
      for (final secret in [
        '17.123456',
        '78.123456',
        'private-query',
        'private-response',
        'test-token',
      ]) {
        expect(logs.join(), isNot(contains(secret)));
      }
    },
  );

  test(
    'debug logs show request JSON, GET filters, nested data and errors without private fields',
    () async {
      final api = UserApis();
      final output = <String>[];
      final original = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) =>
          output.add(message ?? '');
      addTearDown(() => debugPrint = original);
      await http.runWithClient(
        () async {
          final res = await api.searchPlayers({
            'sport_id': 9,
            'page': 1,
            'search': 'private search',
          });
          expect(res['data']['players'][0]['display_name'], 'private name');
          await api.getMyTeams(1, 20, sportId: 9, role: 'CAPTAIN');
          await api.updatePlayerAvailability(
            9,
            true,
            changeRole: true,
            roleId: null,
          );
        },
        () => MockClient((request) async {
          if (request.method == 'PUT') {
            return http.Response(
              jsonEncode({
                'success': false,
                'message': 'Validation failed.',
                'errors': {
                  'sport_player_role_id': ['Wrong sport'],
                },
              }),
              422,
            );
          }
          return ok({
            'players': [
              {
                'display_name': 'private name',
                'sport_id': 9,
                'is_available': true,
                'mobile_number': 'private phone',
                'otp': '123456',
                'token': 'private token',
                'player_role': {'name': 'Bowler', 'id': 4},
                'latitude': 15.411,
              },
            ],
            'pagination': {'last_page': 3},
          });
        }),
      );
      final logs = output.join('\n');
      expect(logs, contains('BODY -> {"sport_id":9,"page":1'));
      expect(logs, contains('QUERY -> {"role":"CAPTAIN","sport_id":9'));
      expect(logs, contains('RESPONSE -> {"success":true,"data":{"players":'));
      expect(logs, contains('"player_role":{"name":"Bowler","id":4}'));
      expect(logs, contains('"sport_player_role_id":null'));
      expect(logs, contains('"sport_player_role_id":["Wrong sport"]'));
      expect(
        logs,
        isNot(contains(RegExp('private|123456|15[.]411|test-token'))),
      );
    },
  );

  test('verified roster size ignores total_players as capacity', () {
    expect(
      activeRosterCount({
        'members': {'current_count': 0},
        'total_players': 11,
      }),
      0,
    );
    expect(activeRosterCount({'total_players': 11}), isNull);
  });

  test(
    'one invalid sport cannot block other sports or send an unconfirmed toggle',
    () async {
      final provider = MarketplaceProvider();
      addTearDown(provider.dispose);
      final state = provider.availability;
      final methods = <String>[];
      await http.runWithClient(
        () async {
          await state.refresh();
          expect(state.value(8)?.available, true);
          expect(state.value(9), isNull);
          expect(state.error(9), isNotNull);
          await state.save(9, true);
          expect(state.value(10)?.available, false);
        },
        () => MockClient((request) async {
          methods.add(request.method);
          return ok([
            null,
            {'sport_id': 8, 'is_available': true},
            {'sport_id': 9, 'is_available': null},
          ]);
        }),
      );
      expect(methods, ['GET']);
    },
  );

  testWidgets(
    'Join Team places availability below sports and switches independently',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      localFonts();
      final puts = <RowData>[];
      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider(
                  create: (_) => AuthProvider()
                    ..saveCheckResponce({
                      'user': {'id': 17},
                    }),
                ),
                ChangeNotifierProvider(create: (_) => HomeProvider()),
                ChangeNotifierProvider(create: (_) => MarketplaceProvider()),
              ],
              child: const MaterialApp(home: JoinTeamListScreen()),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.getTopLeft(find.text('Cricket')).dy,
            lessThan(tester.getTopLeft(find.text("I'm Ready To Play")).dy),
          );
          expect(
            tester.getTopLeft(find.text("I'm Ready To Play")).dy,
            lessThan(tester.getTopLeft(find.text("I'm a Player")).dy),
          );
          expect(find.text('Unavailable for teams'), findsOneWidget);
          final arrow = find.descendant(
            of: find.byType(PopupMenuButton<int>),
            matching: find.byIcon(Icons.expand_more),
          );
          expect(
            tester.getTopRight(arrow).dx,
            tester.getTopRight(find.byType(Scaffold)).dx - 20,
          );
          await tester.tap(find.text('No position'));
          await tester.pumpAndSettle();
          for (final item in tester.widgetList<Text>(
            find.text('No position'),
          )) {
            expect(item.style?.color, Colors.white);
          }
          expect(
            tester.widget<Text>(find.text('Bowler')).style?.color,
            Colors.white,
          );
          await tester.tapAt(const Offset(5, 5));
          await tester.pumpAndSettle();
          await tester.tap(find.byType(Switch));
          await tester.pumpAndSettle();
          expect(find.text('Available for teams'), findsOneWidget);
          await tester.tap(find.text('Football'));
          await tester.pumpAndSettle();
          expect(find.text('Unavailable for teams'), findsOneWidget);
          await tester.tap(find.text('Cricket'));
          await tester.pumpAndSettle();
          await tester.tap(find.byType(Switch));
          await tester.pumpAndSettle();
          expect(puts, [
            {'sport_id': 8, 'is_available': true},
            {'sport_id': 8, 'is_available': false},
          ]);
          await tester.tap(find.text("I'm a Captain"));
          await tester.pumpAndSettle();
          expect(find.text('No available players found.'), findsOneWidget);
          expect(find.text('Invite'), findsNothing);
        },
        () => MockClient((req) async {
          if (req.url.path.endsWith('/sports')) {
            return ok([
              {
                'name': 'Cricket',
                'id': 8,
                'player_roles': [
                  {'id': 7, 'name': 'Bowler'},
                ],
              },
              {'name': 'Football', 'id': 2},
            ]);
          }
          if (req.method == 'PUT') {
            puts.add(jsonDecode(req.body));
            return ok(puts.last);
          }
          if (req.url.path.endsWith('/players/search')) {
            return ok({'players': []});
          }
          return ok([]);
        }),
      );
    },
  );
}
