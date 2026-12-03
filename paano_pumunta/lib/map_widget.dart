// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'package:flutter/material.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
// import 'package:latlong2/latlong.dart';

// const LatLng _feuManilaLatLng = LatLng(14.6038, 120.9896);
// const LatLng _smFairviewLatLng = LatLng(14.7344, 121.0586);
// const LatLng _marketMarketLatLng = LatLng(14.5490, 121.0567);

// const Map<String, LatLng> kKnownLandmarks = {
//   'feu manila': _feuManilaLatLng,
//   'feu': _feuManilaLatLng,
//   'sm fairview': _smFairviewLatLng,
//   'fairview': _smFairviewLatLng,
//   'market! market!': _marketMarketLatLng,
//   'market market': _marketMarketLatLng,
//   'bgc': _marketMarketLatLng,
//   'quezon city': LatLng(14.6760, 121.0437),
//   'cubao': LatLng(14.6178, 121.0512),
//   'edsa': LatLng(14.6100, 121.0365),
//   'españa': LatLng(14.6085, 120.9922),
//   'pureza': LatLng(14.6016, 121.0051),
// };

// String reverseGeocodeLabel(LatLng point) {
//   const distance = Distance();
//   String? nearestName;
//   double nearestMeters = 1500;

//   kKnownLandmarks.forEach((name, coords) {
//     final d = distance.as(LengthUnit.Meter, point, coords);
//     if (d < nearestMeters) {
//       nearestMeters = d;
//       nearestName = name
//           .split(' ')
//           .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
//           .join(' ');
//     }
//   });

//   if (nearestName != null) {
//     return '$nearestName (${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)})';
//   }
//   return 'Pinned (${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)})';
// }

// LatLng resolveLocationLatLng(
//   String? place, {
//   LatLng fallback = _feuManilaLatLng,
// }) {
//   if (place == null || place.trim().isEmpty) return fallback;
//   final key = place.trim().toLowerCase();
//   if (kKnownLandmarks.containsKey(key)) return kKnownLandmarks[key]!;
//   for (final entry in kKnownLandmarks.entries) {
//     if (key.contains(entry.key) || entry.key.contains(key)) {
//       return entry.value;
//     }
//   }
//   return fallback;
// }

// List<LatLng> buildRoutePoints(String from, String to) {
//   final start = resolveLocationLatLng(from, fallback: _feuManilaLatLng);
//   final end = resolveLocationLatLng(to, fallback: _smFairviewLatLng);
//   if (start == end) {
//     return [start, LatLng(start.latitude + 0.02, start.longitude + 0.015)];
//   }
//   final mid = LatLng(
//     (start.latitude + end.latitude) / 2,
//     (start.longitude + end.longitude) / 2,
//   );
//   return [start, mid, end];
// }

// class AppMapView extends StatefulWidget {
//   final bool showRoute;
//   final bool showPin;
//   final Color bg;
//   final LatLng center;
//   final List<LatLng>? routePoints;
//   final ValueChanged<LatLng>? onMapTap;

//   const AppMapView({
//     super.key,
//     this.showRoute = false,
//     this.showPin = false,
//     this.bg = const Color(0xFFE9EEF1),
//     this.center = _feuManilaLatLng,
//     this.routePoints,
//     this.onMapTap,
//   });

//   @override
//   State<AppMapView> createState() => _AppMapViewState();
// }

// class _AppMapViewState extends State<AppMapView> {
//   final MapController _mapController = MapController();
//   bool _mapReady = false;

//   void _fitRouteBounds(List<LatLng> points) {
//     if (!_mapReady || points.length < 2) return;
//     try {
//       _mapController.fitCamera(
//         CameraFit.bounds(
//           bounds: LatLngBounds.fromPoints(points),
//           padding: const EdgeInsets.fromLTRB(48, 40, 48, 260),
//         ),
//       );
//     } catch (_) {}
//   }

//   @override
//   void didUpdateWidget(covariant AppMapView oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (!_mapReady) return;
//     if (widget.showRoute && widget.routePoints != oldWidget.routePoints) {
//       _fitRouteBounds(widget.routePoints ?? const []);
//     } else if (!widget.showRoute && oldWidget.center != widget.center) {
//       try {
//         _mapController.move(widget.center, _mapController.camera.zoom);
//       } catch (_) {}
//     }
//   }

//   @override
//   void dispose() {
//     _mapController.dispose();
//     super.dispose();
//   }

//   List<Marker> _buildMarkers(List<LatLng> points) {
//     if (widget.showRoute && points.length >= 2) {
//       return [
//         Marker(
//           point: points.first,
//           width: 30,
//           height: 30,
//           child: Container(
//             alignment: Alignment.center,
//             decoration: BoxDecoration(
//               color: const Color(0xFF1E88E5),
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white, width: 2),
//             ),
//             child: const Text(
//               'A',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w800,
//               ),
//             ),
//           ),
//         ),
//         Marker(
//           point: points.last,
//           width: 38,
//           height: 38,
//           child: const Icon(
//             Icons.location_on,
//             color: Color(0xFF1E88E5),
//             size: 38,
//           ),
//         ),
//       ];
//     }

//     if (widget.showPin) {
//       return [
//         Marker(
//           point: widget.center,
//           width: 42,
//           height: 42,
//           child: const Icon(
//             Icons.location_on,
//             color: Color(0xFFFF2A68),
//             size: 42,
//           ),
//         ),
//       ];
//     }

//     return const [];
//   }

//   @override
//   Widget build(BuildContext context) {
//     final points =
//         widget.routePoints ??
//         const [_feuManilaLatLng, LatLng(14.6349, 121.0298), _smFairviewLatLng];
//     final hasRoute = widget.showRoute && points.length >= 2;
//     final markers = _buildMarkers(points);

//     return Container(
//       color: widget.bg,
//       child: FlutterMap(
//         mapController: _mapController,
//         options: MapOptions(
//           initialCenter: hasRoute ? points.first : widget.center,
//           initialZoom: 13.5,
//           onMapReady: () {
//             _mapReady = true;
//             if (hasRoute) _fitRouteBounds(points);
//           },
//           onTap: (_, latLng) => widget.onMapTap?.call(latLng),
//         ),
//         children: [
//           TileLayer(
//             urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
//             userAgentPackageName: 'com.paanopumunta.app',
//             tileProvider: kIsWeb
//                 ? NetworkTileProvider()
//                 : CancellableNetworkTileProvider(),
//           ),
//           if (hasRoute)
//             PolylineLayer(
//               polylines: [
//                 Polyline(
//                   points: points,
//                   strokeWidth: 5,
//                   color: const Color(0xFF1E88E5),
//                 ),
//               ],
//             ),
//           if (markers.isNotEmpty) MarkerLayer(markers: markers),
//         ],
//       ),
//     );
//   }
// }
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
  'nicanor reyes': _feuManilaLatLng,
  'lerma': LatLng(14.6033, 120.9882),
  'sm fairview': _smFairviewLatLng,
  'fairview': _smFairviewLatLng,
  'market! market!': _marketMarketLatLng,
  'market market': _marketMarketLatLng,
  'uptown mall': LatLng(14.5565, 121.0544),
  'bgc': _marketMarketLatLng,
  'quezon city': LatLng(14.6760, 121.0437),
  'quezon ave': LatLng(14.6427, 121.0384),
  'quezon avenue': LatLng(14.6427, 121.0384),
  'sm north': LatLng(14.6565, 121.0305),
  'trinoma': LatLng(14.6531, 121.0334),
  'cubao': LatLng(14.6178, 121.0512),
  'edsa': LatLng(14.6100, 121.0365),
  'guadalupe': LatLng(14.5673, 121.0456),
  'ayala': LatLng(14.5492, 121.0281),
  'taft': LatLng(14.5378, 121.0014),
  'españa': LatLng(14.6085, 120.9922),
  'espana': LatLng(14.6085, 120.9922),
  'pureza': LatLng(14.6016, 121.0051),
  'recto': LatLng(14.6035, 120.9830),
  'quiapo': LatLng(14.5988, 120.9836),
  'sm manila': LatLng(14.5906, 120.9830),
  'monumento': LatLng(14.6543, 120.9839),
  'katipunan': LatLng(14.6312, 121.0725),
  'marikina': LatLng(14.6331, 121.0970),
  'ortigas': LatLng(14.5873, 121.0567),
  'shaw': LatLng(14.5813, 121.0536),
  'buendia': LatLng(14.5545, 121.0342),
  'pasay': LatLng(14.5378, 121.0014),
  'moa': LatLng(14.5351, 120.9822),
  'mall of asia': LatLng(14.5351, 120.9822),
};

LatLng? tryParseLatLngFromLabel(String? text) {
  if (text == null) return null;
  final match = RegExp(r'\((-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\)')
      .firstMatch(text);
  if (match == null) return null;
  final lat = double.tryParse(match.group(1)!);
  final lng = double.tryParse(match.group(2)!);
  if (lat == null || lng == null) return null;
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
  return LatLng(lat, lng);
}

String reverseGeocodeLabel(LatLng point) {
  const distance = Distance();
  String? nearestName;
  double nearestMeters = 1500;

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

  final embeddedCoords = tryParseLatLngFromLabel(place);
  if (embeddedCoords != null) return embeddedCoords;

  final key = place.trim().toLowerCase();
  if (kKnownLandmarks.containsKey(key)) return kKnownLandmarks[key]!;
  for (final entry in kKnownLandmarks.entries) {
    if (key.contains(entry.key) || entry.key.contains(key)) {
      return entry.value;
    }
  }
  return fallback;
}

LatLng? tryResolveLocationLatLng(String? place) {
  if (place == null || place.trim().isEmpty) return null;
  final embeddedCoords = tryParseLatLngFromLabel(place);
  if (embeddedCoords != null) return embeddedCoords;

  final key = place.trim().toLowerCase();
  if (kKnownLandmarks.containsKey(key)) return kKnownLandmarks[key]!;
  for (final entry in kKnownLandmarks.entries) {
    if (key.contains(entry.key) || entry.key.contains(key)) {
      return entry.value;
    }
  }
  return null;
}

List<LatLng> buildRoutePoints(
  String from,
  String to, [
  List<String> stops = const [],
]) {
  final start = resolveLocationLatLng(from, fallback: _feuManilaLatLng);
  final end = resolveLocationLatLng(to, fallback: _smFairviewLatLng);

  final points = <LatLng>[start];
  for (final stop in stops) {
    final resolvedStop = tryResolveLocationLatLng(stop);
    if (resolvedStop != null &&
        (resolvedStop.latitude != points.last.latitude ||
            resolvedStop.longitude != points.last.longitude)) {
      points.add(resolvedStop);
    }
  }

  if (points.last.latitude != end.latitude ||
      points.last.longitude != end.longitude) {
    points.add(end);
  }

  if (points.length == 2) {
    final mid = LatLng(
      (start.latitude + end.latitude) / 2,
      (start.longitude + end.longitude) / 2,
    );
    if (start.latitude == end.latitude && start.longitude == end.longitude) {
      return [start, LatLng(start.latitude + 0.015, start.longitude + 0.015)];
    }
    return [start, mid, end];
  }

  return points;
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

  bool _samePointList(List<LatLng>? a, List<LatLng>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].latitude != b[i].latitude || a[i].longitude != b[i].longitude) {
        return false;
      }
    }
    return true;
  }

  @override
  void didUpdateWidget(covariant AppMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_mapReady) return;
    if (widget.showRoute &&
        (!oldWidget.showRoute ||
            !_samePointList(widget.routePoints, oldWidget.routePoints))) {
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
      final markers = <Marker>[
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
      ];

      for (var i = 1; i < points.length - 1; i++) {
        markers.add(
          Marker(
            point: points[i],
            width: 14,
            height: 14,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF1E88E5), width: 3),
              ),
            ),
          ),
        );
      }

      markers.add(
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
      );
      return markers;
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
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.paanopumunta.app',
            tileProvider: kIsWeb
                ? NetworkTileProvider()
                : CancellableNetworkTileProvider(),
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
