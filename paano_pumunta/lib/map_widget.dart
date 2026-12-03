import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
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
  'españa': LatLng(14.6085, 120.9922),
  'pureza': LatLng(14.6016, 121.0051),
};

String reverseGeocodeLabel(LatLng point) {
  const distance = Distance();
  String? nearestName;
  double nearestMeters = 1500; // within 1.5 km snaps to landmark name

  kKnownLandmarks.forEach((name, coords) {
    final d = distance.as(LengthUnit.Meter, point, coords);
    if (d < nearestMeters) {
      nearestMeters = d;
      nearestName = name
          .split(' ')
          .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
    }
  });

  if (nearestName != null) {
    return '$nearestName (${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)})';
  }
  return 'Pinned (${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)})';
}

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

class AppMapView extends StatefulWidget {
  final bool showRoute;
  final bool showPin;
  final Color bg;
  final LatLng center;
  final List<LatLng>? routePoints;
  final ValueChanged<LatLng>? onMapTap;

  const AppMapView({
    super.key,
    this.showRoute = false,
    this.showPin = false,
    this.bg = const Color(0xFFE9EEF1),
    this.center = _feuManilaLatLng,
    this.routePoints,
    this.onMapTap,
  });

  @override
  State<AppMapView> createState() => _AppMapViewState();
}

class _AppMapViewState extends State<AppMapView> {
  final MapController _mapController = MapController();
  bool _mapReady = false;

  void _fitRouteBounds(List<LatLng> points) {
    if (!_mapReady || points.length < 2) return;
    try {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: const EdgeInsets.fromLTRB(48, 40, 48, 260),
        ),
      );
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant AppMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_mapReady) return;
    if (widget.showRoute && widget.routePoints != oldWidget.routePoints) {
      _fitRouteBounds(widget.routePoints ?? const []);
    } else if (!widget.showRoute && oldWidget.center != widget.center) {
      try {
        _mapController.move(widget.center, _mapController.camera.zoom);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  List<Marker> _buildMarkers(List<LatLng> points) {
    if (widget.showRoute && points.length >= 2) {
      return [
        Marker(
          point: points.first,
          width: 30,
          height: 30,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF1E88E5),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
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
          point: points.last,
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

    if (widget.showPin) {
      return [
        Marker(
          point: widget.center,
          width: 42,
          height: 42,
          child: const Icon(
            Icons.location_on,
            color: Color(0xFFFF2A68),
            size: 42,
          ),
        ),
      ];
    }

    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final points =
        widget.routePoints ??
        const [_feuManilaLatLng, LatLng(14.6349, 121.0298), _smFairviewLatLng];
    final hasRoute = widget.showRoute && points.length >= 2;
    final markers = _buildMarkers(points);

    return Container(
      color: widget.bg,
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: hasRoute ? points.first : widget.center,
          initialZoom: 13.5,
          onMapReady: () {
            _mapReady = true;
            if (hasRoute) _fitRouteBounds(points);
          },
          onTap: (_, latLng) => widget.onMapTap?.call(latLng),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
            userAgentPackageName: kIsWeb
                ? 'unknown'
                : 'com.example.paano_pumunta',
            tileProvider: CancellableNetworkTileProvider(),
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
