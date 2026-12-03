import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import 'app_state.dart';
import 'common.dart';
import 'live_gps_map.dart';
import 'map_widget.dart';
import 'route_screens.dart';
import 'shell.dart';

class _EditableRide {
  final TextEditingController startCtrl;
  final TextEditingController dropOffCtrl;
  final TextEditingController signboardCtrl;
  final TextEditingController trainLineCtrl;
  final TextEditingController stationFromCtrl;
  final TextEditingController stationToCtrl;
  final TextEditingController fareCtrl;
  final TextEditingController timeCtrl;
  int modeIndex;
  List<Uint8List> images;

  _EditableRide({
    String startPoint = '',
    String dropOffPoint = '',
    String signboard = '',
    String trainLine = 'MRT-3',
    String stationFrom = '',
    String stationTo = '',
    double fare = 15.0,
    String travelTime = '00:20',
    this.modeIndex = 1,
    List<Uint8List>? images,
  }) : startCtrl = TextEditingController(text: startPoint),
       dropOffCtrl = TextEditingController(text: dropOffPoint),
       signboardCtrl = TextEditingController(text: signboard),
       trainLineCtrl = TextEditingController(text: trainLine),
       stationFromCtrl = TextEditingController(text: stationFrom),
       stationToCtrl = TextEditingController(text: stationTo),
       fareCtrl = TextEditingController(text: fare.toStringAsFixed(0)),
       timeCtrl = TextEditingController(text: travelTime),
       images = List<Uint8List>.from(images ?? []);

  void dispose() {
    startCtrl.dispose();
    dropOffCtrl.dispose();
    signboardCtrl.dispose();
    trainLineCtrl.dispose();
    stationFromCtrl.dispose();
    stationToCtrl.dispose();
    fareCtrl.dispose();
    timeCtrl.dispose();
  }
}

class ShareRouteScreen extends StatefulWidget {
  final CommuteRoute? existingRoute;
  const ShareRouteScreen({super.key, this.existingRoute});

  @override
  State<ShareRouteScreen> createState() => _ShareRouteScreenState();
}

class _ShareRouteScreenState extends State<ShareRouteScreen> {
  late final TextEditingController _fromCtrl;
  late final TextEditingController _toCtrl;
  final List<_EditableRide> _rides = [];
  LatLng _pinCenter = kFeuManila;
  int _pinTarget = 0;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRoute;
    _fromCtrl = TextEditingController(text: existing?.from ?? '');
    _toCtrl = TextEditingController(text: existing?.to ?? '');

    if (existing != null && existing.rides.isNotEmpty) {
      for (final r in existing.rides) {
        _rides.add(
          _EditableRide(
            startPoint: r.startPoint,
            dropOffPoint: r.dropOffPoint,
            signboard: r.signboard ?? '',
            trainLine: r.trainLine ?? 'MRT-3',
            stationFrom: r.stationFrom ?? '',
            stationTo: r.stationTo ?? '',
            fare: r.fare,
            travelTime: r.travelTime,
            modeIndex: r.modeIndex,
            images: r.images,
          ),
        );
      }
    } else {
      _rides.add(_EditableRide());
    }
  }

  @override
  void dispose() {
    _fromCtrl.dispose();
    _toCtrl.dispose();
    for (final r in _rides) {
      r.dispose();
    }
    super.dispose();
  }

  Future<void> _detectGps() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
        ),
      );
      final latLng = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _pinCenter = latLng;
        _fromCtrl.text = reverseGeocodeLabel(latLng);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pinCenter = kFeuManila;
        _fromCtrl.text = reverseGeocodeLabel(kFeuManila);
      });
    }
  }

  void _onMapTap(LatLng latLng) {
    setState(() {
      _pinCenter = latLng;
      final label = reverseGeocodeLabel(latLng);
      if (_pinTarget == 0) {
        _fromCtrl.text = label;
      } else {
        _toCtrl.text = label;
      }
    });
  }

  Future<void> _pickImagesForRide(_EditableRide ride) async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage();
    if (files.isEmpty) return;
    for (final f in files) {
      final bytes = await f.readAsBytes();
      ride.images.add(bytes);
    }
    if (mounted) setState(() {});
  }

  void _submitRoute() {
    final fromText = _fromCtrl.text.trim();
    final toText = _toCtrl.text.trim();

    if (fromText.isEmpty || toText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both Coming From and Destination.'),
        ),
      );
      return;
    }

    final builtRides = _rides.map((r) {
      return RideStep(
        startPoint: r.startCtrl.text.trim().isEmpty
            ? fromText
            : r.startCtrl.text.trim(),
        dropOffPoint: r.dropOffCtrl.text.trim().isEmpty
            ? toText
            : r.dropOffCtrl.text.trim(),
        modeIndex: r.modeIndex,
        trainLine: r.modeIndex == 0 ? r.trainLineCtrl.text.trim() : null,
        stationFrom: r.modeIndex == 0 ? r.stationFromCtrl.text.trim() : null,
        stationTo: r.modeIndex == 0 ? r.stationToCtrl.text.trim() : null,
        signboard: r.modeIndex != 0 ? r.signboardCtrl.text.trim() : null,
        fare: double.tryParse(r.fareCtrl.text.trim()) ?? 0.0,
        travelTime: r.timeCtrl.text.trim().isEmpty
            ? '00:20'
            : r.timeCtrl.text.trim(),
        images: List<Uint8List>.from(r.images),
      );
    }).toList();

    final route = CommuteRoute(
      id:
          widget.existingRoute?.id ??
          'route_${DateTime.now().millisecondsSinceEpoch}',
      ownerUsername: AppState.instance.currentUsername,
      from: fromText,
      to: toText,
      rides: builtRides,
      routePoints: buildRoutePoints(fromText, toText),
      likes: widget.existingRoute?.likes ?? 1,
      liked: widget.existingRoute?.liked ?? false,
      sharedCount: widget.existingRoute?.sharedCount ?? 1,
    );

    AppState.instance.saveOrUpdateSharedRoute(route);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existingRoute != null
              ? 'Route updated!'
              : 'New route published to your Shared Routes & Search!',
        ),
      ),
    );

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (r) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingRoute != null;
    return MapSheetPage(
      sheetFraction: 0.76,
      showPin: true,
      pinCenter: _pinCenter,
      onMapTap: _onMapTap,
      sheet: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
        children: [
          Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(Icons.arrow_back, color: ThemeColors.text(context)),
                onPressed: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const MainShell()),
                      (r) => false,
                    );
                  }
                },
              ),
              const SizedBox(width: 8),
              Text(
                isEdit ? 'Edit Shared Route' : 'Share a Route',
                style: GoogleFonts.poppins(
                  color: C.lime,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          RouteBox(
            from: _fromCtrl,
            to: _toCtrl,
            activePinTarget: _pinTarget,
            onUseLiveGpsFrom: _detectGps,
            onPinFromMap: () => setState(() => _pinTarget = 0),
            onPinToMap: () => setState(() => _pinTarget = 1),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _rides.length; i++) _rideEditorCard(i, _rides[i]),
          const SizedBox(height: 8),
          PillButton(
            label: '+ Add Another Ride / Transfer',
            color: C.cyan,
            height: 40,
            onTap: () => setState(() => _rides.add(_EditableRide())),
          ),
          const SizedBox(height: 12),
          PillButton(
            label: isEdit ? 'Save Changes' : 'Publish Route',
            color: C.lime,
            height: 46,
            onTap: _submitRoute,
          ),
        ],
      ),
    );
  }

  Widget _rideEditorCard(int index, _EditableRide ride) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DarkCard(
        radius: 20,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ride ${index + 1}',
                  style: GoogleFonts.poppins(
                    color: C.lime,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                if (_rides.length > 1)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: C.pink,
                      size: 20,
                    ),
                    onPressed: () => setState(() {
                      _rides[index].dispose();
                      _rides.removeAt(index);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var m = 0; m < kModes.length; m++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ModeTile(
                        mode: kModes[m],
                        size: 54,
                        selected: ride.modeIndex == m,
                        onTap: () => setState(() => ride.modeIndex = m),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            PillField(
              controller: ride.startCtrl,
              hint: 'Boarding / Start Point',
              fill: C.card2,
              textColor: Colors.white,
              hintColor: Colors.white54,
            ),
            const SizedBox(height: 8),
            PillField(
              controller: ride.dropOffCtrl,
              hint: 'Drop-off Point',
              fill: C.card2,
              textColor: Colors.white,
              hintColor: Colors.white54,
            ),
            const SizedBox(height: 8),
            if (ride.modeIndex == 0) ...[
              PillField(
                controller: ride.trainLineCtrl,
                hint: 'Train Line (e.g. LRT-1, LRT-2, MRT-3)',
                fill: C.card2,
                textColor: Colors.white,
                hintColor: Colors.white54,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: PillField(
                      controller: ride.stationFromCtrl,
                      hint: 'Station From',
                      fill: C.card2,
                      textColor: Colors.white,
                      hintColor: Colors.white54,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PillField(
                      controller: ride.stationToCtrl,
                      hint: 'Station To',
                      fill: C.card2,
                      textColor: Colors.white,
                      hintColor: Colors.white54,
                    ),
                  ),
                ],
              ),
            ] else
              PillField(
                controller: ride.signboardCtrl,
                hint: 'Signboard / Route Name (e.g. SM Fairview)',
                fill: C.card2,
                textColor: Colors.white,
                hintColor: Colors.white54,
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: PillField(
                    controller: ride.fareCtrl,
                    hint: 'Fare (₱)',
                    keyboardType: TextInputType.number,
                    fill: C.card2,
                    textColor: Colors.white,
                    hintColor: Colors.white54,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PillField(
                    controller: ride.timeCtrl,
                    hint: 'Duration (HH:MM)',
                    fill: C.card2,
                    textColor: Colors.white,
                    hintColor: Colors.white54,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                PillButton(
                  label: 'Upload Photos (${ride.images.length})',
                  icon: Icons.add_a_photo,
                  color: C.pink,
                  textColor: Colors.white,
                  height: 34,
                  fontSize: 11,
                  onTap: () => _pickImagesForRide(ride),
                ),
              ],
            ),
            if (ride.images.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ride.images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, imgIdx) => Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          ride.images[imgIdx],
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => ride.images.removeAt(imgIdx)),
                          child: const CircleAvatar(
                            radius: 10,
                            backgroundColor: Colors.black87,
                            child: Icon(
                              Icons.close,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
