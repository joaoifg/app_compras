import 'package:geolocator/geolocator.dart';

/// Serviço de localização para supermercados próximos.
class LocationService {
  /// Verifica se o serviço de localização está habilitado.
  Future<bool> isLocationServiceEnabled() async {
    return Geolocator.isLocationServiceEnabled();
  }

  /// Status da permissão de localização.
  Future<LocationPermission> checkPermission() async {
    return Geolocator.checkPermission();
  }

  /// Solicita permissão de localização (quando em uso).
  Future<LocationPermission> requestPermission() async {
    return Geolocator.requestPermission();
  }

  /// Obtém a posição atual. Retorna null se sem permissão ou erro.
  Future<Position?> getCurrentPosition() async {
    // No Web, o "serviço" pode não estar "habilitado" mas o navegador pode pedir permissão
    final enabled = await isLocationServiceEnabled();
    if (!enabled) {
      // Mesmo assim tenta pedir permissão (útil no Web)
      var p = await checkPermission();
      if (p == LocationPermission.denied) p = await requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return null;
      try {
        return Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
        );
      } catch (_) {
        return null;
      }
    }

    var permission = await checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    try {
      return Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
    } catch (_) {
      return null;
    }
  }
}
