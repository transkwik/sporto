import 'join_team_list_screen.dart';

class FindPlayerScreen extends JoinTeamListScreen {
  const FindPlayerScreen({super.key, super.initialSport, super.initialTeam})
    : super(findPlayers: true);
}
