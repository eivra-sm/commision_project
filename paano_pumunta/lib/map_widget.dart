import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

const LatLng _feuManilaLatLng = LatLng(14.6038, 120.9896);
const LatLng _smFairviewLatLng = LatLng(14.7344, 121.0586);
const LatLng _marketMarketLatLng = LatLng(14.5490, 121.0567);

const Map<String, LatLng> kKnownLandmarks = {
  'feu manila': _feuManilaLatLng,
  'feu': _feuManilaLatLng,
  'sm fairview': _smFairviewLatLng,
  'fairview': _smFairviewLatLng,
  'market! market!': _marketMarketLatLng,
  'market market': _marketMarketLatLng,
  'bgc': _marketMarketLatLng,
  'quezon city': LatLng(14.6760, 121.0437),
  'cubao': LatLng(14.6178, 121.0512),
  'edsa': LatLng(14.6100, 121.0365),
};

LatLng resolveLocationLatLng(
  String? place, {
  LatLng fallback = _feuManilaLatLng,
}) {
  if (place == null || place.trim().isEmpty) return fallback;
  final key = place.trim().toLowerCase();
  if (kKnownLandmarks.containsKey(key)) return kKnownLandmarks[key]!;
  for (final entry in kKnownLandmarks.entries) {
    if (key.contains(entry.key) || entry.key.contains(key)) {
      return entry.value;
    }
  }
  return fallback;
}

List<LatLng> buildRoutePoints(String from, String to) {
  final start = resolveLocationLatLng(from, fallback: _feuManilaLatLng);
  final end = resolveLocationLatLng(to, fallback: _smFairviewLatLng);
  if (start == end) {
    return [start, LatLng(start.latitude + 0.02, start.longitude + 0.015)];
  }
  final mid = LatLng(
    (start.latitude + end.latitude) / 2,
    (start.longitude + end.longitude) / 2,
  );
  return [start, mid, end];
}

class AppMapView extends StatelessWidget {
  final bool showRoute;
  final bool showPin;
  final Color bg;
  final Color line;
  final Color? water;
  final LatLng center;
  final List<LatLng>? routePoints;

  const AppMapView({
    super.key,
    this.showRoute = false,
    this.showPin = false,
    this.bg = const Color(0xFFE9EEF1),
    this.line = Colors.white,
    this.water = const Color(0xFFA6D8EE),
    this.center = _feuManilaLatLng,
    this.routePoints,
  });

  List<Marker> _buildMarkers(List<LatLng> points) {
    if (showRoute && points.length >= 2) {
      final start = points.first;
      final end = points.last;
      return [
        Marker(
          point: start,
          width: 30,
          height: 30,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF1E88E5),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black38, blurRadius: 4),
              ],
            ),
            child: const Text(
              'A',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Marker(
          point: end,
          width: 38,
          height: 38,
          child: const Icon(
            Icons.location_on,
            color: Color(0xFF1E88E5),
            size: 38,
          ),
        ),
      ];
    }

    if (showPin) {
      return [
        Marker(
          point: center,
          width: 38,
          height: 38,
          child: const Icon(
            Icons.location_on,
            color: Color(0xFF1E88E5),
            size: 38,
          ),
        ),
      ];
    }

    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final points =
        routePoints ??
        const [_feuManilaLatLng, LatLng(14.6349, 121.0298), _smFairviewLatLng];
    final hasRoute = showRoute && points.length >= 2;
    final markers = _buildMarkers(points);

    final initialCameraFit = hasRoute
        ? CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(points),
            padding: const EdgeInsets.fromLTRB(48, 40, 48, 260),
          )
        : null;

    return Container(
      color: bg,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: hasRoute ? points.first : center,
          initialZoom: 12.5,
          initialCameraFit: initialCameraFit,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.paano_pumunta',
          ),
          if (hasRoute)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: points,
                  strokeWidth: 5,
                  color: const Color(0xFF1E88E5),
                ),
              ],
            ),
          if (markers.isNotEmpty) MarkerLayer(markers: markers),
        ],
      ),
    );
  }
}
