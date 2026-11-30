import 'package:flutter_test/flutter_test.dart';
import 'package:sporto/models/match_data_parser.dart';
import 'package:sporto/models/match_info.dart';

void main() {
  test('match list summary is the card score source', () {
    final match = <String, dynamic>{
      'id': 4100,
      'status': 2,
      'status_label': 'Live',
      'tournament': {'name': 'Premier League'},
      'team_a': {'id': 11, 'name': 'Highlanders'},
      'team_b': {'id': 22, 'name': 'Warriors'},
      'score_summary': {
        'current_period': 2,
        'team_a': {'score': 14, 'wickets': 1, 'overs': '1.0'},
        'team_b': null,
      },
    };

    expect(MatchDataParser.score(match, '11').score, '14/1');
    expect(MatchDataParser.score(match, '22').hasData, isFalse);
    expect(MatchDataParser.score(match, '22').score, '—');
    expect(MatchDataParser.liveStatus(match), 'Innings 2');
    expect(MatchInfo.fromJson(match).id, 4100);
  });
}
