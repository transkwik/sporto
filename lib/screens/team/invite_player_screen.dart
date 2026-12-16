import 'package:flutter/material.dart';
import '../playground/find_player_screen.dart';
import '../playground/marketplace.dart';

class InvitePlayerScreen extends StatelessWidget {
  const InvitePlayerScreen({super.key, required this.team});
  final RowData team;

  @override
  Widget build(BuildContext context) => FindPlayerScreen(
    initialSport: positiveId(team['sport_id'] ?? fields(team['sport'])['id']),
    initialTeam: positiveId(team['id']),
  );
}
