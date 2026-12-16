// const String apiBaseUrl = 'https://bladecloudify.com/api/user/';
const String apiBaseUrl = 'https://app.spotoapp.in/api/v1/user/';

// Onboarding Apis
const SEND_OTP = 'send-otp';
const VERIFY_OTP = 'verify-otp';
const CHECK = 'profile';

// Marketplace
const GET_SPORTS = 'sports';
const PLAYER_AVAILABILITY = 'player-availability';
const SEARCH_PLAYERS = 'players/search';
const UPDATE_LOCATION = 'location';
const MY_TEAMS = 'my-teams';
const AVAILABLE_TEAMS = 'teams/available';
const INVITATIONS = 'invitations';
const TEAM_JOIN_REQUESTS = 'team-join-requests';
String teamInvitationsPath(int id) => 'teams/$id/invitations';
String joinTeamPath(int id) => 'teams/$id/join-request';
String invitationResponsePath(int id, bool accept) =>
    '$INVITATIONS/$id/${accept ? "accept" : "reject"}';
String joinResponsePath(int id, bool accept) =>
    '$TEAM_JOIN_REQUESTS/$id/${accept ? "accept" : "reject"}';

// User referee service and captain verification
abstract final class RefereePaths {
  static const root = 'referee-booking';
  static const quote = '$root/quote';
  static const create = '$root/create';
  static const list = '$root/list';
  static const lastAssigned = '$root/last-assigned';
  static const catalog = '$root/referees';
  static String referee(int id) => '$catalog/$id';
  static String booking(int id) => '$root/$id';
  static String extend(int id) => '${booking(id)}/extend';
  static String wallet(int id) => '${booking(id)}/pay-wallet';
  static String initiate(int id) => '${booking(id)}/payment/initiate';
  static String verify(int id) => '${booking(id)}/payment/verify';
  static String payments(int id) => '${booking(id)}/payments';
  static String session(int id) => '${booking(id)}/session';
  static String startOtp(int id) => '${session(id)}/otp';
  static String end(int id) => '${session(id)}/end';
  static String cancel(int id) => '${booking(id)}/cancel';
  static String match(int id) => 'matches/$id';
  static String captainOtp(int id) => '${match(id)}/captain-otp';
}

String teamPlayersPath(int id) => 'teams/$id/players';

// Feature Flags
const bool ENABLE_LOCATION_API_PARAMS = false;

/// When true, logged-out launches always open onboarding (even after refresh).
/// Set this back to `false` to restore: show onboarding once, then login.
const bool FORCE_SHOW_ONBOARDING = false;

const String _kGoogleMapsApiKey = 'AIzaSyBl0Pm1-cZM3-IdYhEkmEQ2A4XxSJpIRdQ';

enum MapLookup {
  geocode('geocode'),
  autocomplete('place/autocomplete'),
  details('place/details');

  const MapLookup(this.path);
  final String path;
  Uri uri(Map<String, String> query) => Uri.https(
    'maps.googleapis.com',
    '/maps/api/$path/json',
    {...query, 'key': _kGoogleMapsApiKey},
  );
}
