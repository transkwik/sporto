import '../../../core/providers/api_state.dart';
import '../../../core/apiServices/api_constants.dart';
import '../../../core/apiServices/user_api.dart';

import 'package:geolocator/geolocator.dart';

class LocationProvider extends ApiState {
  Future<Envelope?> _lookup(
    MapLookup lookup,
    Map<String, String> params,
  ) async {
    if (params.values.any((v) => v.trim().isEmpty)) return null;
    try {
      return await request(
        () => UserApis().lookupLocation(lookup, params),
        (r) => r['data'] as Envelope,
        sensitive: true,
      );
    } on FormatException {
      return null;
    }
  }

  Future<Envelope?> coordinates(double lat, double lng) =>
      _lookup(MapLookup.geocode, {'latlng': '$lat,$lng'});
  Future<Envelope?> addressLookup(String address) =>
      _lookup(MapLookup.geocode, {'address': address});
  Future<Envelope?> predictions(String query) =>
      _lookup(MapLookup.autocomplete, {'input': query});
  Future<Envelope?> placeGeometry(String id) =>
      _lookup(MapLookup.details, {'place_id': id, 'fields': 'geometry'});

  double _latitude = 0.0;
  double _longitude = 0.0;
  String _address = "Unknown location";

  double get latitude => _latitude;
  double get longitude => _longitude;
  String get address => _address;

  Future<Position> searchPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const FormatException(
        'Enable location services or turn off nearby search.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      throw const FormatException(
        'Location permission unavailable. Turn off nearby search to continue.',
      );
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  Future<void> saveMarketplaceLocation(Position position) async {
    final address = await request(
      () => UserApis().updateLatLong({
        'latitude': position.latitude,
        'longitude': position.longitude,
      }),
      (r) {
        final data = r['data'];
        return data is Envelope ? cleanText(data['address']) : null;
      },
      fallback: 'Could not save location.',
    );
    setLocation(position, address ?? _address);
  }

  void setLocation(Position position, String address) {
    _latitude = position.latitude;
    _longitude = position.longitude;
    _address = address;
    notifyListeners();
  }
}
