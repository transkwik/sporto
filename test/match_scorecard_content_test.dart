import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sporto/screens/Matches/match_scorecard_content.dart';

void main() {
  testWidgets('scorecard fits a mobile width and renders response values', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final innings = <String, dynamic>{
      'innings_type': 'REGULATION',
      'innings_number': 2,
      'batting_team_id': 11,
      'batting_team_name': 'Hyd Highlanders',
      'bowling_team_id': 22,
      'bowling_team_name': 'Delhi Warriors',
      'totals': {
        'runs': 80,
        'wickets': 2,
        'overs': '4.0',
        'extras': {'total': 2, 'wide': 1, 'bye': 1},
      },
      'batting': [
        {
          'name': 'Amit Kumar',
          'runs': 12,
          'balls_faced': 6,
          'fours': 1,
          'sixes': 1,
          'strike_rate': 200.0,
          'status': 'not_out',
          'sponsors': [
            {'name': 'ZotoGames'},
          ],
        },
        {
          'name': 'Naveen B.',
          'runs': 8,
          'balls_faced': 3,
          'fours': 0,
          'sixes': 1,
          'strike_rate': 266.7,
          'status': 'out',
          'dismissal': {'wicket_type': 'BOWLED', 'bowler_name': 'Ravi T.'},
          'sponsors': [],
        },
      ],
      'bowling': [
        {
          'name': 'Priya M.',
          'overs': '2.0',
          'maidens': 0,
          'runs_conceded': 26,
          'wickets': 3,
          'economy_rate': 13.0,
          'sponsors': [
            {'name': 'Favifix Pvt Ltd'},
          ],
        },
      ],
      'fall_of_wickets': [
        {
          'player_name': 'Naveen B.',
          'score': 47,
          'wicket_number': 2,
          'over_number': 4,
          'ball_number': 0,
        },
      ],
      'yet_to_bat': [
        {'name': 'Asif M.'},
      ],
      'yet_to_bat_availability': {'status': 'COMPLETE'},
    };
    final other = <String, dynamic>{
      'innings_type': 'REGULATION',
      'innings_number': 1,
      'batting_team_id': 22,
      'batting_team_name': 'Delhi Warriors',
      'totals': {'runs': 102, 'wickets': 5, 'overs': '6.0'},
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF0C0F14),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: MatchScorecardContent(
              data: {
                'team_totals': {
                  '11': {'score': 80, 'wickets': 2, 'overs': '4.0'},
                  '22': {'score': 102, 'wickets': 5, 'overs': '6.0'},
                },
                'data_availability': {'status': 'COMPLETE'},
              },
              scoreData: {
                'scoring': {
                  'score': {
                    'teams': {
                      '11': {'score': 80, 'wickets': 2, 'overs': '4.0'},
                      '22': {'score': 102, 'wickets': 5, 'overs': '6.0'},
                    },
                  },
                  'current_innings': {
                    'batting_team_id': 11,
                    'bowling_team_id': 22,
                    'rates': {
                      'current_run_rate': 20.0,
                      'required_run_rate': 11.5,
                      'runs_required': 23,
                      'balls_remaining': 12,
                    },
                  },
                },
              },
              innings: [innings, other],
              selectedKey: scorecardInningsKey(innings),
              onSelect: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Hyd Highlanders need 23 runs in 12 balls'),
      findsOneWidget,
    );
    expect(find.text('Yet to bat: Asif M.'), findsOneWidget);
    expect(find.text('Batting'), findsOneWidget);
    expect(find.text('Fall of wickets'), findsOneWidget);
    expect(find.text('Bowling'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
