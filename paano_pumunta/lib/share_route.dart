import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
// import 'package:latlong2/latlong.dart';

import 'common.dart';
import 'live_gps_map.dart';
import 'map_widget.dart';
import 'shell.dart';

class PickedRouteImage {
  final String name;
  final Uint8List bytes;

  const PickedRouteImage({required this.name, required this.bytes});
}

/// Slide 2 - Share a Route (3 variants: normal, train, walk)
class ShareRouteScreen extends StatefulWidget {
  const ShareRouteScreen({super.key});

  @override
  State<ShareRouteScreen> createState() => _ShareRouteScreenState();
}

class _ShareRouteScreenState extends State<ShareRouteScreen> {
  static const double _minFraction = 0.22;
  static const double _initialFraction = 0.78;
  static const double _maxFraction = 0.96;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _stationFromController = TextEditingController();
  final TextEditingController _stationToController = TextEditingController();
  final TextEditingController _signboardController = TextEditingController();
  final TextEditingController _fareController = TextEditingController();
  final TextEditingController _travelTimeController = TextEditingController();

  int _mode = 0;
  int _line = -1;
  final List<TextEditingController> _mid = [];
  final List<PickedRouteImage> _pickedFiles = [];
  Duration? _selectedDuration;
  String? _errorText;
  bool _isPickingImage = false;

  bool get _isTrain => _mode == 0;
  bool get _isWalk => _mode == 5;

  @override
  void dispose() {
    _sheetController.dispose();
    _fromController.dispose();
    _toController.dispose();
    _stationFromController.dispose();
    _stationToController.dispose();
    _signboardController.dispose();
    _fareController.dispose();
    _travelTimeController.dispose();
    for (final c in _mid) {
      c.dispose();
    }
    super.dispose();
  }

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

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _pickTravelTime() async {
    final initial = _selectedDuration != null
        ? TimeOfDay(
            hour: _selectedDuration!.inHours.clamp(0, 23),
            minute: _selectedDuration!.inMinutes.remainder(60),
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
      _selectedDuration = duration;
      _travelTimeController.text = _formatDuration(duration);
      _errorText = null;
    });
  }

  Future<void> _pickImagesFromDevice() async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);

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
          _pickedFiles.addAll(loaded);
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
        setState(() => _isPickingImage = false);
      }
    }
  }

  void _validateAndSubmit() {
    final from = _fromController.text.trim();
    final to = _toController.text.trim();

    if (from.isEmpty || to.isEmpty) {
      setState(() {
        _errorText = 'Please enter both "Coming from?" and "Going to?".';
      });
      return;
    }

    if (_isTrain) {
      if (_line < 0) {
        setState(() {
          _errorText = 'Please select a train line (LRT-1, LRT-2, or MRT-3).';
        });
        return;
      }
      if (_stationFromController.text.trim().isEmpty ||
          _stationToController.text.trim().isEmpty) {
        setState(() {
          _errorText = 'Please enter both origin and destination stations.';
        });
        return;
      }
    }

    if (!_isWalk) {
      final rawFare = _fareController.text.trim();
      final parsedFare = double.tryParse(rawFare);
      if (rawFare.isEmpty || parsedFare == null || parsedFare <= 0) {
        setState(() {
          _errorText = 'Enter a valid fare in Philippine Peso (₱), e.g. 15.00.';
        });
        return;
      }
      if (parsedFare > 5000) {
        setState(() {
          _errorText =
              'Fare amount looks unusually high. Please double-check ₱.';
        });
        return;
      }
    }

    if (_selectedDuration == null || _selectedDuration!.inMinutes <= 0) {
      setState(() {
        _errorText =
            'Please select a valid travel time using the clock picker.';
      });
      return;
    }

    setState(() => _errorText = null);

    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ShareSuccessScreen()));
  }

  Widget _label(String t) => SectionLabel(t);

  Widget _fareAndTime() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (!_isWalk) ...[
        _label('Fare (PHP / ₱)'),
        TextField(
          controller: _fareController,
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
        onTap: _pickTravelTime,
        child: AbsorbPointer(
          child: PillField(
            controller: _travelTimeController,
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

  Widget _attach() => Column(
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
          for (var i = 0; i < _pickedFiles.length; i++)
            _pickedImageTile(_pickedFiles[i], i),
          _addImageBox(),
        ],
      ),
    ],
  );

  Widget _pickedImageTile(PickedRouteImage file, int index) {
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
            onTap: () => setState(() => _pickedFiles.removeAt(index)),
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

  Widget _addImageBox() => GestureDetector(
    onTap: _pickImagesFromDevice,
    child: Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: C.grey,
        borderRadius: BorderRadius.circular(14),
      ),
      child: _isPickingImage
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

  Widget _trainSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 14),
      Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _line = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _line == i ? C.lime : C.card2,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _line == i ? C.lime : Colors.white30,
                    ),
                  ),
                  child: Text(
                    const ['LRT-1', 'LRT-2', 'MRT-3'][i],
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: _line == i ? Colors.black : Colors.white70,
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
        controller: _stationFromController,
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
        controller: _stationToController,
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
                              for (var i = 0; i < _mid.length; i++) ...[
                                const SizedBox(height: 10),
                                PillField(
                                  controller: _mid[i],
                                  hint: 'Mid location ${i + 1}',
                                  prefix: const Icon(
                                    Icons.adjust,
                                    color: Colors.grey,
                                    size: 18,
                                  ),
                                  suffix: IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      size: 18,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () => setState(() {
                                      _mid.removeAt(i).dispose();
                                    }),
                                  ),
                                ),
                              ],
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
                              DarkCard(
                                radius: 28,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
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
                                        separatorBuilder: (_, __) =>
                                            const SizedBox(width: 12),
                                        itemBuilder: (_, i) => ModeTile(
                                          mode: kModes[i],
                                          selected: i == _mode,
                                          onTap: () {
                                            setState(() {
                                              _mode = i;
                                              _errorText = null;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                    if (_isTrain) _trainSection(),
                                    if (!_isTrain && !_isWalk) ...[
                                      _label('Vehicle Signboards'),
                                      PillField(
                                        controller: _signboardController,
                                        hint: 'Type Here',
                                      ),
                                    ],
                                    _fareAndTime(),
                                    _attach(),
                                  ],
                                ),
                              ),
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
                              Row(
                                children: [
                                  Expanded(
                                    child: PillButton(
                                      label: '+ Add mid location',
                                      color: C.pink,
                                      textColor: Colors.white,
                                      fontSize: 12,
                                      onTap: () {
                                        setState(() {
                                          _mid.add(TextEditingController());
                                        });
                                      },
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
                              SizedBox(
                                height:
                                    MediaQuery.of(context).padding.bottom + 16,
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
