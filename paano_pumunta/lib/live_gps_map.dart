import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'common.dart';

const kFeuManila = LatLng(14.6038, 120.9896);
const kMarketMarket = LatLng(14.5496, 121.0563);

class LiveMapController {
  void Function()? _onRecenter;
  void attach(void Function() onRecenter) => _onRecenter = onRecenter;
  void detach() => _onRecenter = null;
  void recenter() => _onRecenter?.call();
}

class LiveGpsMap extends StatefulWidget {
  final List<LatLng> routePoints;
  final LatLng? destinationPin;
  final LiveMapController? controller;
  final bool autoFollow;

  const LiveGpsMap({
    super.key,
    required this.routePoints,
    this.destinationPin,
    this.controller,
    this.autoFollow = true,
  });

  @override
  State<LiveGpsMap> createState() => _LiveGpsMapState();
}

class _LiveGpsMapState extends State<LiveGpsMap> {
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionSub;

  LatLng _currentLatLng = kFeuManila;
  bool _hasFix = false;
  bool _isMapReady = false;
  String? _statusNote;

  @override
  void initState() {
    super.initState();
    if (widget.routePoints.isNotEmpty) {
      _currentLatLng = widget.routePoints.first;
    }
    widget.controller?.attach(_recenterToUser);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startLiveTracking();
    });
  }

  @override
  void didUpdateWidget(covariant LiveGpsMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach();
      widget.controller?.attach(_recenterToUser);
    }
  }

  void _safeMove(LatLng target, double zoom) {
    if (!mounted || !_isMapReady) return;
    try {
      _mapController.move(target, zoom);
    } catch (_) {}
  }

  void _recenterToUser() {
    _safeMove(_currentLatLng, 16);
  }

  Future<void> _startLiveTracking() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() {
            _hasFix = true;
            _statusNote = 'GPS off — showing simulated route';
          });
        }
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _hasFix = true;
            _statusNote = 'Location permission denied';
          });
        }
        return;
      }

      final initial = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
        ),
      );
      _applyPosition(initial, moveCamera: true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasFix = true;
          _statusNote = 'Using route start point (GPS signal weak)';
        });
      }
    }

    if (!mounted) return;

    try {
      _positionSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 10,
            ),
          ).listen(
            (pos) => _applyPosition(pos, moveCamera: widget.autoFollow),
            onError: (_) {
              if (mounted) setState(() => _statusNote = 'GPS stream paused');
            },
          );
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasFix = true;
          _statusNote = 'Live GPS stream unavailable on this device';
        });
      }
    }
  }

  void _applyPosition(Position pos, {required bool moveCamera}) {
    final next = LatLng(pos.latitude, pos.longitude);
    if (!mounted) return;
    setState(() {
      _currentLatLng = next;
      _hasFix = true;
      _statusNote = null;
    });
    if (moveCamera) {
      _safeMove(next, 15.5);
    }
  }

  @override
  void dispose() {
    widget.controller?.detach();
    _positionSub?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _currentLatLng,
            initialZoom: 14,
            onMapReady: () {
              _isMapReady = true;
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.paanopumunta.app',
              tileProvider: kIsWeb
                  ? NetworkTileProvider()
                  : CancellableNetworkTileProvider(),
            ),
            if (widget.routePoints.length >= 2)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: widget.routePoints,
                    strokeWidth: 6,
                    color: const Color(0xFF5B3DF5),
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                if (_hasFix)
                  Marker(
                    point: _currentLatLng,
                    width: 32,
                    height: 32,
                    child: Container(
                      decoration: BoxDecoration(
                        color: C.cyan,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(blurRadius: 8, color: Colors.black38),
                        ],
                      ),
                    ),
                  ),
                if (widget.destinationPin != null)
                  Marker(
                    point: widget.destinationPin!,
                    width: 36,
                    height: 36,
                    child: const Icon(
                      Icons.location_on,
                      color: C.pink,
                      size: 36,
                    ),
                  ),
              ],
            ),
          ],
        ),
        if (_statusNote != null)
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: C.bg.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _statusNote!,
                style: const TextStyle(color: C.lime, fontSize: 11),
              ),
            ),
          ),
      ],
    );
  }
}
