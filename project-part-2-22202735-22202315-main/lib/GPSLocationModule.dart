import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:prjectcm/location_module.dart';

class LocationService implements LocationModule {
  final Location _location = Location();

  @override
  Stream<LocationData> onLocationChanged() {
    return _location.onLocationChanged;
  }



  Future<LatLng> obterLocalizacaoInicial() async {
    try {
      final locationData = await onLocationChanged().first.timeout(
        const Duration(seconds: 2),
      );

      return LatLng(locationData.latitude!, locationData.longitude!);
    } catch (_) {

      return const LatLng(38.7636, -9.0931);
    }
  }


}
