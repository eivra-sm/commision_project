import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import 'app_state.dart';
import 'common.dart';
import 'live_gps_map.dart';
import 'map_widget.dart';
import 'shell.dart';

class PickedRouteImage {
  final String name;
  final Uint8List bytes;

  const PickedRouteImage({required this.name, required this.bytes});
}

/// Holds all the state for a single ride card.
class _RideData {
  int mode = 0;
  int line = -1;
  Duration? duration;
  bool isPickingImage = false;

  final TextEditingController start = TextEditingController();
  final TextEditingController dropOff = TextEditingController();
  final TextEditingController stationFrom = TextEditingController();
  final TextEditingController stationTo = TextEditingController();
  final TextEditingController signboard = TextEditingController();
  final TextEditingController fare = TextEditingController();
  final TextEditingController travelTime = TextEditingController();
  final List<PickedRouteImage> files = [];

  bool get isTrain => mode == 0;
  bool get isWalk => mode == 5;

  void dispose() {
    start.dispose();
    dropOff.dispose();
    stationFrom.dispose();
    stationTo.dispose();
    signboard.dispose();
    fare.dispose();
    travelTime.dispose();
  }
}

/// Slide 2 - Share a Route (multiple rides)
/// Slide 2 - Share a Route (multiple rides)
class ShareRouteScreen extends StatefulWidget {
  final CommuteRoute? existingRoute;
  const ShareRouteScreen({super.key, this.existingRoute});

  @override
  State<ShareRouteScreen> createState() => _ShareRouteScreenState();
}

class _ShareRouteScreenState extends State<ShareRouteScreen> {
  static const double _minFraction = 0.22;
  static const double _initialFraction = 0.78;
  static const double _maxFraction = 0.96;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  ScrollController? _listScroll;

  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  final List<_RideData> _rides = [_RideData()];
  String? _errorText;

  @override
  void dispose() {
    _sheetController.dispose();
    _fromController.dispose();
    _toController.dispose();
    for (final r in _rides) {
      r.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------- sheet drag

  void _onHandleDrag(DragUpdateDetails details, double availableHeight) {
    if (availableHeight <= 0 || !_sheetController.isAttached) return;
    final deltaFraction = details.primaryDelta! / availableHeight;
    final nextSize = (_sheetController.size - deltaFraction).clamp(
      _minFraction,
      _maxFraction,
    );
    _sheetController.jumpTo(nextSize);
  }

  void _onHandleDragEnd(DragEndDetails details) {
    if (!_sheetController.isAttached) return;
    final current = _sheetController.size;
    final midLow = (_minFraction + _initialFraction) / 2;
    final midHigh = (_initialFraction + _maxFraction) / 2;

    final target = current < midLow
        ? _minFraction
        : (current < midHigh ? _initialFraction : _maxFraction);

    _sheetController.animateTo(
      target,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  // ------------------------------------------------------------------- actions

  void _addRide() {
    setState(() => _rides.add(_RideData()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _listScroll;
      if (c != null && c.hasClients) {
        c.animateTo(
          c.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _removeRide(int index) {
    // Ride 1 is always kept.
    if (index <= 0 || index >= _rides.length) return;
    final removed = _rides.removeAt(index);
    setState(() => _errorText = null);
    // Dispose after the frame so the removed card's TextFields
    // are out of the tree before their controllers are disposed.
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _pickTravelTime(_RideData ride) async {
    final initial = ride.duration != null
        ? TimeOfDay(
            hour: ride.duration!.inHours.clamp(0, 23),
            minute: ride.duration!.inMinutes.remainder(60),
          )
        : const TimeOfDay(hour: 0, minute: 30);

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: 'Select Travel Time (Hours : Minutes)',
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: C.lime,
                onPrimary: Colors.black,
                surface: C.card,
                onSurface: Colors.white,
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked == null || !mounted) return;

    final duration = Duration(hours: picked.hour, minutes: picked.minute);
    setState(() {
      ride.duration = duration;
      ride.travelTime.text = _formatDuration(duration);
      _errorText = null;
    });
  }

  Future<void> _pickImagesFromDevice(_RideData ride) async {
    if (ride.isPickingImage) return;
    setState(() => ride.isPickingImage = true);

    try {
      final pickedList = await _imagePicker.pickMultiImage();
      if (!mounted) return;
      if (pickedList.isNotEmpty) {
        final loaded = <PickedRouteImage>[];
        for (final xFile in pickedList) {
          final data = await xFile.readAsBytes();
          loaded.add(PickedRouteImage(name: xFile.name, bytes: data));
        }
        if (!mounted) return;
        setState(() {
          ride.files.addAll(loaded);
          _errorText = null;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorText = 'Unable to open gallery/file manager on this device.';
      });
    } finally {
      if (mounted) {
        setState(() => ride.isPickingImage = false);
      }
    }
  }

  void _fail(String msg) => setState(() => _errorText = msg);

  void _validateAndSubmit() {
    final from = _fromController.text.trim();
    final to = _toController.text.trim();

    if (from.isEmpty || to.isEmpty) {
      _fail('Please enter both "Coming from?" and "Going to?".');
      return;
    }

    for (var i = 0; i < _rides.length; i++) {
      final r = _rides[i];
      final p = 'Ride ${i + 1}: ';

      if (r.start.text.trim().isEmpty || r.dropOff.text.trim().isEmpty) {
        _fail('${p}Please enter both starting point and drop-off point.');
        return;
      }

      if (r.isTrain) {
        if (r.line < 0) {
          _fail('${p}Please select a train line (LRT-1, LRT-2, or MRT-3).');
          return;
        }
        if (r.stationFrom.text.trim().isEmpty ||
            r.stationTo.text.trim().isEmpty) {
          _fail('${p}Please enter both origin and destination stations.');
          return;
        }
      }

      if (!r.isWalk) {
        final rawFare = r.fare.text.trim();
        final parsedFare = double.tryParse(rawFare);
        if (rawFare.isEmpty || parsedFare == null || parsedFare <= 0) {
          _fail('${p}Enter a valid fare in Philippine Peso (₱), e.g. 15.00.');
          return;
        }
        if (parsedFare > 5000) {
          _fail('${p}Fare amount looks unusually high. Please double-check ₱.');
          return;
        }
      }

      if (r.duration == null || r.duration!.inMinutes <= 0) {
        _fail('${p}Please select a valid travel time using the clock picker.');
        return;
      }
    }

    setState(() => _errorText = null);

    final steps = _rides.map((r) {
      return RideStep(
        startPoint: r.start.text.trim(),
        dropOffPoint: r.dropOff.text.trim(),
        modeIndex: r.mode,
        trainLine: r.isTrain && r.line >= 0
            ? const ['LRT-1', 'LRT-2', 'MRT-3'][r.line]
            : null,
        stationFrom: r.stationFrom.text.trim(),
        stationTo: r.stationTo.text.trim(),
        signboard: r.signboard.text.trim(),
        fare: r.isWalk ? 0.0 : (double.tryParse(r.fare.text.trim()) ?? 0.0),
        travelTime: r.travelTime.text.trim(),
        images: r.files.map((f) => f.bytes).toList(),
      );
    }).toList();

    final newRoute = CommuteRoute(
      id:
          widget.existingRoute?.id ??
          'route_${DateTime.now().millisecondsSinceEpoch}',
      ownerUsername: AppState.instance.currentUsername,
      from: from,
      to: to,
      rides: steps,
      routePoints: buildRoutePoints(from, to),
      likes: widget.existingRoute?.likes ?? 0,
      sharedCount: widget.existingRoute?.sharedCount ?? 1,
    );

    AppState.instance.saveOrUpdateSharedRoute(newRoute);

    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ShareSuccessScreen()));
  }

  // ------------------------------------------------------------------- widgets

  Widget _label(String t) => SectionLabel(t);

  Widget _fareAndTime(_RideData ride) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (!ride.isWalk) ...[
        _label('Fare (PHP / ₱)'),
        TextField(
          controller: ride.fare,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: '0.00',
            hintStyle: GoogleFonts.poppins(
              color: const Color(0xFF8A8A8A),
              fontSize: 13,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 18, right: 6),
              child: Text(
                '₱',
                style: GoogleFonts.poppins(
                  color: Colors.black87,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            filled: true,
            fillColor: C.field,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
      _label('Travel Time'),
      GestureDetector(
        onTap: () => _pickTravelTime(ride),
        child: AbsorbPointer(
          child: PillField(
            controller: ride.travelTime,
            hint: 'Tap clock to select time (e.g. 00:30)',
            prefix: const Icon(
              Icons.access_time_filled,
              color: Colors.black54,
              size: 20,
            ),
            suffix: const Icon(Icons.schedule, color: Colors.black54, size: 18),
          ),
        ),
      ),
    ],
  );

  Widget _attach(_RideData ride) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label('Attach Images'),
      Text(
        'Share photos from your file manager or gallery to make the route clearer.',
        style: GoogleFonts.poppins(color: C.lime, fontSize: 10),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (var i = 0; i < ride.files.length; i++) _pickedImageTile(ride, i),
          _addImageBox(ride),
        ],
      ),
    ],
  );

  Widget _pickedImageTile(_RideData ride, int index) {
    final file = ride.files[index];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: C.card2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: C.cyan.withValues(alpha: 0.6)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Image.memory(
              file.bytes,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image, color: Colors.white70),
            ),
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: () => setState(() => ride.files.removeAt(index)),
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: C.pink,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 13, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _addImageBox(_RideData ride) => GestureDetector(
    onTap: () => _pickImagesFromDevice(ride),
    child: Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: C.grey,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ride.isPickingImage
          ? const Padding(
              padding: EdgeInsets.all(18),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.black87,
              ),
            )
          : const Icon(
              Icons.add_photo_alternate_outlined,
              color: Colors.black87,
              size: 26,
            ),
    ),
  );

  Widget _trainSection(_RideData ride) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 14),
      Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => ride.line = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ride.line == i ? C.lime : C.card2,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: ride.line == i ? C.lime : Colors.white30,
                    ),
                  ),
                  child: Text(
                    const ['LRT-1', 'LRT-2', 'MRT-3'][i],
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: ride.line == i ? Colors.black : Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 12),
      PillField(
        controller: ride.stationFrom,
        hint: 'Station from',
        fill: C.card2,
        textColor: Colors.white,
        hintColor: Colors.white54,
        prefix: const Icon(
          Icons.location_on_outlined,
          color: Colors.white54,
          size: 18,
        ),
      ),
      const SizedBox(height: 10),
      PillField(
        controller: ride.stationTo,
        hint: 'Station to',
        fill: C.card2,
        textColor: Colors.white,
        hintColor: Colors.white54,
        prefix: const Icon(
          Icons.location_on_outlined,
          color: Colors.white54,
          size: 18,
        ),
      ),
    ],
  );

  /// One "Ride N" card.
  Widget _rideCard(int index) {
    final ride = _rides[index];

    return DarkCard(
      radius: 28,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ride ${index + 1}',
                  style: GoogleFonts.poppins(
                    color: C.cyan,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              if (index > 0)
                GestureDetector(
                  onTap: () => _removeRide(index),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: C.pink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          PillField(
            controller: ride.start,
            hint: 'Starting Point',
            prefix: const Icon(
              Icons.radio_button_unchecked,
              color: Colors.grey,
              size: 18,
            ),
          ),
          const SizedBox(height: 10),
          PillField(
            controller: ride.dropOff,
            hint: 'Drop-off point',
            prefix: const Icon(
              Icons.location_on_outlined,
              color: Colors.grey,
              size: 18,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Transportation Mode',
            style: GoogleFonts.poppins(
              color: C.lime,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 108,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: kModes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => ModeTile(
                mode: kModes[i],
                selected: i == ride.mode,
                onTap: () {
                  setState(() {
                    ride.mode = i;
                    _errorText = null;
                  });
                },
              ),
            ),
          ),
          if (ride.isTrain) _trainSection(ride),
          if (!ride.isTrain && !ride.isWalk) ...[
            _label('Vehicle Signboards'),
            PillField(controller: ride.signboard, hint: 'Type Here'),
          ],
          _fareAndTime(ride),
          _attach(ride),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: C.grey,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight;
          return Stack(
            children: [
              const Positioned.fill(
                child: AppMapView(showPin: true, center: kFeuManila),
              ),
              Positioned(
                top: top + 8,
                left: 12,
                child: CircleAvatar(
                  backgroundColor: C.bg,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              DraggableScrollableSheet(
                controller: _sheetController,
                initialChildSize: _initialFraction,
                minChildSize: _minFraction,
                maxChildSize: _maxFraction,
                snap: false,
                builder: (context, scrollController) {
                  _listScroll = scrollController;
                  return Container(
                    decoration: const BoxDecoration(
                      color: C.bg,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black45,
                          blurRadius: 16,
                          offset: Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onVerticalDragUpdate: (d) =>
                              _onHandleDrag(d, availableHeight),
                          onVerticalDragEnd: _onHandleDragEnd,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: Container(
                                width: 42,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: Colors.grey,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView(
                            controller: scrollController,
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                            children: [
                              _label('Route'),
                              PillField(
                                controller: _fromController,
                                hint: 'Coming from?',
                                prefix: const Icon(
                                  Icons.radio_button_unchecked,
                                  color: Colors.grey,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(height: 10),
                              PillField(
                                controller: _toController,
                                hint: 'Going to?',
                                prefix: const Icon(
                                  Icons.location_on_outlined,
                                  color: Colors.grey,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(height: 16),
                              for (var i = 0; i < _rides.length; i++) ...[
                                if (i > 0) const SizedBox(height: 16),
                                KeyedSubtree(
                                  key: ObjectKey(_rides[i]),
                                  child: _rideCard(i),
                                ),
                              ],
                              if (_errorText != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  _errorText!,
                                  style: GoogleFonts.poppins(
                                    color: C.pink,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),

                              SizedBox(
                                height:
                                    MediaQuery.of(context).padding.bottom + 16,
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            12,
                            20,
                            MediaQuery.of(context).padding.bottom + 16,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: PillButton(
                                  label: '+ Add another ride',
                                  color: C.pink,
                                  textColor: Colors.white,
                                  fontSize: 12,
                                  onTap: _addRide,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: PillButton(
                                  label: 'Share Route!',
                                  color: C.cyan,
                                  fontSize: 12,
                                  onTap: _validateAndSubmit,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Slide 3 - You successfully shared a route!
class ShareSuccessScreen extends StatelessWidget {
  const ShareSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 40, 30, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Thank you for\nsharing a route!',
                style: GoogleFonts.poppins(
                  color: C.lime,
                  fontSize: 28,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your contribution makes every kapwa commuters travel possible!',
                style: GoogleFonts.poppins(color: C.lime, fontSize: 10),
              ),
              const SizedBox(height: 20),
              const Expanded(
                child: Center(
                  child: CircleMapCard(imgPath: 'assets/route_shared.png'),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: PillButton(
                  label: 'Go to Home',
                  color: C.pink,
                  textColor: Colors.white,
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const MainShell()),
                      (r) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
