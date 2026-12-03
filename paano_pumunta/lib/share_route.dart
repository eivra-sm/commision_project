// import 'dart:typed_data';

// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:flutter/services.dart';

// import 'app_state.dart';
// import 'common.dart';
// import 'live_gps_map.dart';
// import 'map_widget.dart';
// import 'route_screens.dart';
// import 'shell.dart';

// class _EditableRide {
//   final TextEditingController startCtrl;
//   final TextEditingController dropOffCtrl;
//   final TextEditingController signboardCtrl;
//   final TextEditingController trainLineCtrl;
//   final TextEditingController stationFromCtrl;
//   final TextEditingController stationToCtrl;
//   final TextEditingController fareCtrl;
//   final TextEditingController timeCtrl;
//   int modeIndex;
//   List<Uint8List> images;
//   Duration? duration;

//   _EditableRide({
//     String startPoint = '',
//     String dropOffPoint = '',
//     String signboard = '',
//     String trainLine = 'MRT-3',
//     String stationFrom = '',
//     String stationTo = '',
//     double? fare, // null = empty field showing the "0.00" hint (per mockup)
//     String travelTime = '', // empty = shows hint, falls back to 00:20 on submit
//     this.modeIndex = 1,
//     List<Uint8List>? images,
//   }) : startCtrl = TextEditingController(text: startPoint),
//        dropOffCtrl = TextEditingController(text: dropOffPoint),
//        signboardCtrl = TextEditingController(text: signboard),
//        trainLineCtrl = TextEditingController(text: trainLine),
//        stationFromCtrl = TextEditingController(text: stationFrom),
//        stationToCtrl = TextEditingController(text: stationTo),
//        fareCtrl = TextEditingController(
//          text: fare == null ? '' : fare.toStringAsFixed(fare % 1 == 0 ? 0 : 2),
//        ),
//        timeCtrl = TextEditingController(text: travelTime),
//        images = List<Uint8List>.from(images ?? []);

//   void dispose() {
//     startCtrl.dispose();
//     dropOffCtrl.dispose();
//     signboardCtrl.dispose();
//     trainLineCtrl.dispose();
//     stationFromCtrl.dispose();
//     stationToCtrl.dispose();
//     fareCtrl.dispose();
//     timeCtrl.dispose();
//   }
// }

// class ShareRouteScreen extends StatefulWidget {
//   final CommuteRoute? existingRoute;
//   const ShareRouteScreen({super.key, this.existingRoute});

//   @override
//   State<ShareRouteScreen> createState() => _ShareRouteScreenState();
// }

// class _ShareRouteScreenState extends State<ShareRouteScreen> {
//   static const _pillFill = Color(0xFFF7F7F7);

//   late final TextEditingController _fromCtrl;
//   late final TextEditingController _toCtrl;
//   final List<_EditableRide> _rides = [];
//   final _scroll = ScrollController();
//   LatLng _pinCenter = kFeuManila;
//   int _pinTarget = 0;

//   @override
//   void initState() {
//     super.initState();
//     final existing = widget.existingRoute;
//     _fromCtrl = TextEditingController(text: existing?.from ?? '');
//     _toCtrl = TextEditingController(text: existing?.to ?? '');

//     if (existing != null && existing.rides.isNotEmpty) {
//       for (final r in existing.rides) {
//         _rides.add(
//           _EditableRide(
//             startPoint: r.startPoint,
//             dropOffPoint: r.dropOffPoint,
//             signboard: r.signboard ?? '',
//             trainLine: r.trainLine ?? 'MRT-3',
//             stationFrom: r.stationFrom ?? '',
//             stationTo: r.stationTo ?? '',
//             fare: r.fare,
//             travelTime: r.travelTime,
//             modeIndex: r.modeIndex,
//             images: r.images,
//           )..duration = _parseDuration(r.travelTime),
//         );
//       }
//     } else {
//       _rides.add(_EditableRide());
//     }
//   }

//   @override
//   void dispose() {
//     _fromCtrl.dispose();
//     _toCtrl.dispose();
//     _scroll.dispose();
//     for (final r in _rides) {
//       r.dispose();
//     }
//     super.dispose();
//   }

//   String _formatDuration(Duration d) {
//     final hours = d.inHours;
//     final minutes = d.inMinutes.remainder(60);
//     final seconds = d.inSeconds.remainder(60);
//     if (hours > 0) {
//       return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
//     }
//     return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
//   }

//   /// Reads a saved travel time back into a Duration (for Edit mode).
//   Duration? _parseDuration(String s) {
//     final p = s.split(':').map(int.tryParse).toList();
//     if (p.any((e) => e == null)) return null;
//     if (p.length == 3) {
//       return Duration(hours: p[0]!, minutes: p[1]!, seconds: p[2]!);
//     }
//     if (p.length == 2) return Duration(minutes: p[0]!, seconds: p[1]!);
//     return null;
//   }

//   Future<void> _pickTravelTime(_EditableRide ride) async {
//     final initial = ride.duration != null
//         ? TimeOfDay(
//             hour: ride.duration!.inHours.clamp(0, 23),
//             minute: ride.duration!.inMinutes.remainder(60),
//           )
//         : const TimeOfDay(hour: 0, minute: 30);

//     final picked = await showTimePicker(
//       context: context,
//       initialTime: initial,
//       helpText: 'Select Travel Time (Hours : Minutes)',
//       builder: (context, child) {
//         return MediaQuery(
//           data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
//           child: Theme(
//             data: Theme.of(context).copyWith(
//               colorScheme: const ColorScheme.dark(
//                 primary: C.lime,
//                 onPrimary: Colors.black,
//                 surface: C.card,
//                 onSurface: Colors.white,
//               ),
//             ),
//             child: child!,
//           ),
//         );
//       },
//     );

//     if (picked == null || !mounted) return;

//     final duration = Duration(hours: picked.hour, minutes: picked.minute);
//     setState(() {
//       ride.duration = duration;
//       ride.timeCtrl.text = _formatDuration(duration);
//     });
//   }

//   void _snack(String msg) =>
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

//   Future<void> _detectGps() async {
//     try {
//       var perm = await Geolocator.checkPermission();
//       if (perm == LocationPermission.denied) {
//         perm = await Geolocator.requestPermission();
//       }
//       final pos = await Geolocator.getCurrentPosition(
//         locationSettings: const LocationSettings(
//           accuracy: LocationAccuracy.medium,
//           timeLimit: Duration(seconds: 5),
//         ),
//       );
//       final latLng = LatLng(pos.latitude, pos.longitude);
//       if (!mounted) return;
//       setState(() {
//         _pinCenter = latLng;
//         _fromCtrl.text = reverseGeocodeLabel(latLng);
//       });
//     } catch (_) {
//       if (!mounted) return;
//       setState(() {
//         _pinCenter = kFeuManila;
//         _fromCtrl.text = reverseGeocodeLabel(kFeuManila);
//       });
//     }
//   }

//   void _onMapTap(LatLng latLng) {
//     setState(() {
//       _pinCenter = latLng;
//       final label = reverseGeocodeLabel(latLng);
//       if (_pinTarget == 0) {
//         _fromCtrl.text = label;
//       } else {
//         _toCtrl.text = label;
//       }
//     });
//   }

//   Future<void> _pickImagesForRide(_EditableRide ride) async {
//     final picker = ImagePicker();
//     final files = await picker.pickMultiImage();
//     if (files.isEmpty) return;
//     for (final f in files) {
//       final bytes = await f.readAsBytes();
//       ride.images.add(bytes);
//     }
//     if (mounted) setState(() {});
//   }

//   /// "+ Add another ride": appends a whole new ride box below and scrolls to it.
//   void _addRide() {
//     setState(() => _rides.add(_EditableRide()));
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!_scroll.hasClients) return;
//       _scroll.animateTo(
//         _scroll.position.maxScrollExtent,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//       );
//     });
//   }

//   void _submitRoute() {
//     final fromText = _fromCtrl.text.trim();
//     final toText = _toCtrl.text.trim();

//     if (fromText.isEmpty || toText.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Please enter both Coming From and Destination.'),
//         ),
//       );
//       return;
//     }

//     for (var i = 0; i < _rides.length; i++) {
//       final r = _rides[i];
//       final p = 'Ride ${i + 1}: ';

//       if (r.modeIndex != 5) {
//         final fare = double.tryParse(r.fareCtrl.text.trim());
//         if (fare == null || fare <= 0) {
//           _snack('${p}Enter a valid fare in Philippine Peso (₱), e.g. 15.00.');
//           return;
//         }
//         if (fare > 5000) {
//           _snack(
//             '${p}Fare amount looks unusually high. Please double-check ₱.',
//           );
//           return;
//         }
//       }

//       if (r.duration == null || r.duration!.inSeconds <= 0) {
//         _snack('${p}Please select a valid travel time using the clock picker.');
//         return;
//       }
//     }

//     final builtRides = _rides.map((r) {
//       final isTrain = r.modeIndex == 0;
//       final isWalk = r.modeIndex == 5;
//       return RideStep(
//         startPoint: r.startCtrl.text.trim().isEmpty
//             ? fromText
//             : r.startCtrl.text.trim(),
//         dropOffPoint: r.dropOffCtrl.text.trim().isEmpty
//             ? toText
//             : r.dropOffCtrl.text.trim(),
//         modeIndex: r.modeIndex,
//         trainLine: isTrain ? r.trainLineCtrl.text.trim() : null,
//         stationFrom: isTrain ? r.stationFromCtrl.text.trim() : null,
//         stationTo: isTrain ? r.stationToCtrl.text.trim() : null,
//         signboard: (!isTrain && !isWalk) ? r.signboardCtrl.text.trim() : null,
//         fare: isWalk ? 0.0 : (double.tryParse(r.fareCtrl.text.trim()) ?? 0.0),
//         travelTime: r.timeCtrl.text.trim().isEmpty
//             ? '00:20'
//             : r.timeCtrl.text.trim(),
//         images: List<Uint8List>.from(r.images),
//       );
//     }).toList();

//     final route = CommuteRoute(
//       id:
//           widget.existingRoute?.id ??
//           'route_${DateTime.now().millisecondsSinceEpoch}',
//       ownerUsername: AppState.instance.currentUsername,
//       from: fromText,
//       to: toText,
//       rides: builtRides,
//       routePoints: buildRoutePoints(fromText, toText),
//       likes: widget.existingRoute?.likes ?? 1,
//       liked: widget.existingRoute?.liked ?? false,
//       sharedCount: widget.existingRoute?.sharedCount ?? 1,
//     );

//     AppState.instance.saveOrUpdateSharedRoute(route);

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           widget.existingRoute != null
//               ? 'Route updated!'
//               : 'New route published to your Shared Routes & Search!',
//         ),
//       ),
//     );

//     _leave();
//   }

//   void _leave() {
//     if (Navigator.of(context).canPop()) {
//       Navigator.of(context).pop();
//     } else {
//       Navigator.of(context).pushAndRemoveUntil(
//         MaterialPageRoute(builder: (_) => const MainShell()),
//         (r) => false,
//       );
//     }
//   }

//   // ---------------------------------------------------------------- UI ----

//   Widget _sectionLabel(String text, Color color, {double size = 12}) => Padding(
//     padding: const EdgeInsets.only(top: 12, bottom: 6, left: 2),
//     child: Text(
//       text,
//       style: GoogleFonts.poppins(
//         color: color,
//         fontSize: size,
//         fontWeight: FontWeight.w700,
//       ),
//     ),
//   );

//   Widget _fareField(_EditableRide ride) => TextField(
//     controller: ride.fareCtrl,
//     keyboardType: const TextInputType.numberWithOptions(decimal: true),
//     inputFormatters: [
//       FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
//     ],
//     style: GoogleFonts.poppins(
//       color: Colors.black87,
//       fontSize: 13,
//       fontWeight: FontWeight.w600,
//     ),
//     decoration: InputDecoration(
//       hintText: '0.00',
//       hintStyle: GoogleFonts.poppins(
//         color: const Color(0xFF8A8A8A),
//         fontSize: 13,
//       ),
//       prefixIcon: Padding(
//         padding: const EdgeInsets.only(left: 18, right: 6),
//         child: Text(
//           '₱',
//           style: GoogleFonts.poppins(
//             color: Colors.black87,
//             fontSize: 15,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ),
//       prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
//       filled: true,
//       fillColor: C.field,
//       isDense: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(30),
//         borderSide: BorderSide.none,
//       ),
//     ),
//   );

//   Widget _timeField(_EditableRide ride) => GestureDetector(
//     onTap: () => _pickTravelTime(ride),
//     child: AbsorbPointer(
//       child: PillField(
//         controller: ride.timeCtrl,
//         hint: 'Tap clock to select time (e.g. 00:30)',
//         prefix: const Icon(
//           Icons.access_time_filled,
//           color: Colors.black54,
//           size: 20,
//         ),
//         suffix: const Icon(Icons.schedule, color: Colors.black54, size: 18),
//       ),
//     ),
//   );

//   /// White pill field from the mockup, with optional leading icon / trailing widget.
//   Widget _pill(
//     TextEditingController c,
//     String hint, {
//     IconData? icon,
//     Widget? trailing,
//     TextInputType? keyboard,
//     bool dark = false,
//   }) => Container(
//     height: 38,
//     padding: const EdgeInsets.symmetric(horizontal: 14),
//     decoration: BoxDecoration(
//       color: dark ? C.card2 : _pillFill,
//       borderRadius: BorderRadius.circular(20),
//     ),
//     child: Row(
//       children: [
//         if (icon != null) ...[
//           Icon(icon, size: 18, color: Colors.grey),
//           const SizedBox(width: 8),
//         ],
//         Expanded(
//           child: TextField(
//             controller: c,
//             keyboardType: keyboard,
//             style: GoogleFonts.poppins(
//               color: dark ? Colors.white : Colors.black87,
//               fontSize: 12,
//             ),
//             decoration: InputDecoration(
//               hintText: hint,
//               hintStyle: GoogleFonts.poppins(
//                 color: dark ? Colors.white54 : Colors.black45,
//                 fontSize: 12,
//               ),
//               isDense: true,
//               border: InputBorder.none,
//               contentPadding: EdgeInsets.zero,
//             ),
//           ),
//         ),
//         if (trailing != null) trailing,
//       ],
//     ),
//   );

//   Widget _pinButton(int target, VoidCallback onTap, String tooltip) =>
//       IconButton(
//         tooltip: tooltip,
//         padding: EdgeInsets.zero,
//         constraints: const BoxConstraints(),
//         icon: Icon(
//           Icons.push_pin,
//           size: 18,
//           color: _pinTarget == target ? const Color(0xFF6FA800) : Colors.grey,
//         ),
//         onPressed: onTap,
//       );

//   Widget _routeSection() => Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Row(
//         children: [
//           IconButton(
//             padding: EdgeInsets.zero,
//             constraints: const BoxConstraints(),
//             icon: Icon(
//               Icons.arrow_back,
//               size: 20,
//               color: ThemeColors.text(context),
//             ),
//             onPressed: _leave,
//           ),
//           const SizedBox(width: 8),
//           Text(
//             widget.existingRoute != null ? 'Edit Route' : 'Route',
//             style: GoogleFonts.poppins(
//               color: C.lime,
//               fontSize: 15,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         ],
//       ),
//       const SizedBox(height: 8),
//       _pill(
//         _fromCtrl,
//         'Coming from?',
//         icon: Icons.radio_button_unchecked,
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             IconButton(
//               tooltip: 'Use Current Live GPS',
//               padding: EdgeInsets.zero,
//               constraints: const BoxConstraints(),
//               icon: const Icon(Icons.my_location, size: 18, color: Colors.teal),
//               onPressed: _detectGps,
//             ),
//             const SizedBox(width: 8),
//             _pinButton(
//               0,
//               () => setState(() => _pinTarget = 0),
//               'Pin Origin on Map',
//             ),
//           ],
//         ),
//       ),
//       const SizedBox(height: 8),
//       _pill(
//         _toCtrl,
//         'Going to?',
//         icon: Icons.location_on_outlined,
//         trailing: _pinButton(
//           1,
//           () => setState(() => _pinTarget = 1),
//           'Pin Destination on Map',
//         ),
//       ),
//     ],
//   );

//   Widget _modeSelector(_EditableRide ride) => SingleChildScrollView(
//     scrollDirection: Axis.horizontal, // "Scroll to right"
//     child: Row(
//       children: [
//         for (var m = 0; m < kModes.length; m++)
//           Padding(
//             padding: const EdgeInsets.only(right: 10),
//             child: ModeTile(
//               mode: kModes[m],
//               size: 80,
//               selected: ride.modeIndex == m,
//               onTap: () => setState(() => ride.modeIndex = m),
//             ),
//           ),
//       ],
//     ),
//   );

//   static const _trainLines = ['LRT-1', 'LRT-2', 'MRT-3'];

//   Widget _trainLineButtons(_EditableRide ride) => Row(
//     children: [
//       for (final line in _trainLines)
//         Expanded(
//           child: Padding(
//             padding: EdgeInsets.only(right: line == _trainLines.last ? 0 : 10),
//             child: GestureDetector(
//               onTap: () => setState(() => ride.trainLineCtrl.text = line),
//               child: Container(
//                 height: 34,
//                 alignment: Alignment.center,
//                 decoration: BoxDecoration(
//                   color: C.card2,
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(
//                     color: ride.trainLineCtrl.text == line
//                         ? Colors.white
//                         : Colors.transparent,
//                     width: 1.5,
//                   ),
//                 ),
//                 child: Text(
//                   line,
//                   style: GoogleFonts.poppins(
//                     color: Colors.white,
//                     fontSize: 11,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//     ],
//   );

//   Widget _photoStrip(_EditableRide ride) => SizedBox(
//     height: 56,
//     child: ListView(
//       scrollDirection: Axis.horizontal,
//       children: [
//         for (var i = 0; i < ride.images.length; i++)
//           Padding(
//             padding: const EdgeInsets.only(right: 8),
//             child: Stack(
//               children: [
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.memory(
//                     ride.images[i],
//                     width: 56,
//                     height: 56,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//                 Positioned(
//                   top: 2,
//                   right: 2,
//                   child: GestureDetector(
//                     onTap: () => setState(() => ride.images.removeAt(i)),
//                     child: const CircleAvatar(
//                       radius: 9,
//                       backgroundColor: Colors.black87,
//                       child: Icon(Icons.close, size: 11, color: Colors.white),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         GestureDetector(
//           onTap: () => _pickImagesForRide(ride),
//           child: Container(
//             width: 56,
//             height: 56,
//             decoration: BoxDecoration(
//               color: const Color(0xFFBFC4C2),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: const Icon(Icons.add, color: Colors.white70, size: 26),
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _rideBox(int index, _EditableRide ride) {
//     final isTrain = ride.modeIndex == 0;
//     final isWalk = ride.modeIndex == 5;

//     return Padding(
//       padding: const EdgeInsets.only(bottom: 14),
//       child: DarkCard(
//         radius: 26,
//         padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: Padding(
//                     padding: const EdgeInsets.only(top: 6),
//                     child: Text(
//                       'Ride ${index + 1}',
//                       style: GoogleFonts.poppins(
//                         color: C.cyan,
//                         fontWeight: FontWeight.w800,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ),
//                 ),
//                 if (_rides.length > 1)
//                   IconButton(
//                     padding: EdgeInsets.zero,
//                     constraints: const BoxConstraints(),
//                     icon: const Icon(
//                       Icons.delete_outline,
//                       color: C.pink,
//                       size: 20,
//                     ),
//                     onPressed: () => setState(() {
//                       _rides[index].dispose();
//                       _rides.removeAt(index);
//                     }),
//                   ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             _pill(
//               ride.startCtrl,
//               'Starting Point',
//               icon: Icons.radio_button_unchecked,
//             ),
//             const SizedBox(height: 8),
//             _pill(
//               ride.dropOffCtrl,
//               'Drop-off point',
//               icon: Icons.location_on_outlined,
//             ),
//             _sectionLabel('Transportation Mode', C.lime, size: 13),
//             _modeSelector(ride),
//             if (isTrain) ...[
//               const SizedBox(height: 14),
//               _trainLineButtons(ride),
//               const SizedBox(height: 10),
//               _pill(
//                 ride.stationFromCtrl,
//                 'Station from',
//                 icon: Icons.location_on_outlined,
//                 dark: true,
//               ),
//               const SizedBox(height: 8),
//               _pill(
//                 ride.stationToCtrl,
//                 'Station to',
//                 icon: Icons.location_on_outlined,
//                 dark: true,
//               ),
//             ] else if (!isWalk) ...[
//               _sectionLabel('Vehicle Signboards', C.lime),
//               _pill(ride.signboardCtrl, 'Type Here'),
//             ],
//             if (!isWalk) ...[
//               _sectionLabel('Fare (PHP / ₱)', C.lime),
//               _fareField(ride),
//             ],
//             _sectionLabel('Travel Time', C.lime),
//             _timeField(ride),
//             _sectionLabel('Attach Images', C.lime),
//             Padding(
//               padding: const EdgeInsets.only(left: 2, bottom: 8),
//               child: Text(
//                 'Share images that make your route easier to follow.',
//                 style: GoogleFonts.poppins(color: C.lime, fontSize: 8),
//               ),
//             ),
//             _photoStrip(ride),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isEdit = widget.existingRoute != null;
//     return MapSheetPage(
//       sheetFraction: 0.76,
//       showPin: true,
//       pinCenter: _pinCenter,
//       onMapTap: _onMapTap,
//       sheet: ListView(
//         controller: _scroll,
//         padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
//         children: [
//           _routeSection(),
//           const SizedBox(height: 14),
//           for (var i = 0; i < _rides.length; i++) _rideBox(i, _rides[i]),
//           Row(
//             children: [
//               Expanded(
//                 child: PillButton(
//                   label: '+ Add another ride',
//                   color: C.pink,
//                   textColor: Colors.white,
//                   height: 40,
//                   fontSize: 11,
//                   onTap: _addRide,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: PillButton(
//                   label: isEdit ? 'Save Changes' : 'Share Route!',
//                   color: C.cyan,
//                   height: 40,
//                   fontSize: 11,
//                   onTap: _submitRoute,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:typed_data';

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
  Duration? duration;

  _EditableRide({
    String startPoint = '',
    String dropOffPoint = '',
    String signboard = '',
    String trainLine = 'MRT-3',
    String stationFrom = '',
    String stationTo = '',
    double? fare,
    String travelTime = '',
    this.modeIndex = 1,
    List<Uint8List>? images,
  }) : startCtrl = TextEditingController(text: startPoint),
       dropOffCtrl = TextEditingController(text: dropOffPoint),
       signboardCtrl = TextEditingController(text: signboard),
       trainLineCtrl = TextEditingController(text: trainLine),
       stationFromCtrl = TextEditingController(text: stationFrom),
       stationToCtrl = TextEditingController(text: stationTo),
       fareCtrl = TextEditingController(
         text: fare == null ? '' : fare.toStringAsFixed(fare % 1 == 0 ? 0 : 2),
       ),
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
  static const _pillFill = Color(0xFFF7F7F7);

  late final TextEditingController _fromCtrl;
  late final TextEditingController _toCtrl;
  final List<_EditableRide> _rides = [];
  final _scroll = ScrollController();
  LatLng _pinCenter = kFeuManila;
  LatLng? _pinnedFrom;
  LatLng? _pinnedTo;
  int _pinTarget = 0;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRoute;
    _fromCtrl = TextEditingController(text: existing?.from ?? '');
    _toCtrl = TextEditingController(text: existing?.to ?? '');
    if (existing != null && existing.routePoints.length >= 2) {
      _pinnedFrom = existing.routePoints.first;
      _pinnedTo = existing.routePoints.last;
      _pinCenter = existing.routePoints.first;
    }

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
          )..duration = _parseDuration(r.travelTime),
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
    _scroll.dispose();
    for (final r in _rides) {
      r.dispose();
    }
    super.dispose();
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

  Duration? _parseDuration(String s) {
    final p = s.split(':').map(int.tryParse).toList();
    if (p.any((e) => e == null)) return null;
    if (p.length == 3) {
      return Duration(hours: p[0]!, minutes: p[1]!, seconds: p[2]!);
    }
    if (p.length == 2) return Duration(minutes: p[0]!, seconds: p[1]!);
    return null;
  }

  List<LatLng> _buildPointToPointRoute(
    String fromText,
    String toText,
    List<RideStep> builtRides,
  ) {
    final rawLabels = <String>[fromText];
    for (final ride in builtRides) {
      if (ride.isTrain) {
        if (ride.stationFrom != null && ride.stationFrom!.trim().isNotEmpty) {
          rawLabels.add(ride.stationFrom!.trim());
        }
        if (ride.stationTo != null && ride.stationTo!.trim().isNotEmpty) {
          rawLabels.add(ride.stationTo!.trim());
        }
      } else {
        if (ride.startPoint.trim().isNotEmpty) {
          rawLabels.add(ride.startPoint.trim());
        }
        if (ride.dropOffPoint.trim().isNotEmpty) {
          rawLabels.add(ride.dropOffPoint.trim());
        }
      }
    }
    rawLabels.add(toText);

    final basePoints = buildRoutePoints(fromText, toText);
    final startFallback =
        _pinnedFrom ?? (basePoints.isNotEmpty ? basePoints.first : kFeuManila);
    final endFallback =
        _pinnedTo ?? (basePoints.length > 1 ? basePoints.last : kMarketMarket);

    final resolved = <LatLng>[];
    for (var i = 0; i < rawLabels.length; i++) {
      final label = rawLabels[i];
      LatLng point;
      if (i == 0 && _pinnedFrom != null) {
        point = _pinnedFrom!;
      } else if (i == rawLabels.length - 1 && _pinnedTo != null) {
        point = _pinnedTo!;
      } else {
        final matched = buildRoutePoints(label, label);
        if (matched.isNotEmpty &&
            (matched.first.latitude != startFallback.latitude ||
                matched.first.longitude != startFallback.longitude)) {
          point = matched.first;
        } else if (i == 0) {
          point = startFallback;
        } else if (i == rawLabels.length - 1) {
          point = endFallback;
        } else {
          final t = i / (rawLabels.length - 1);
          point = LatLng(
            startFallback.latitude +
                (endFallback.latitude - startFallback.latitude) * t,
            startFallback.longitude +
                (endFallback.longitude - startFallback.longitude) * t,
          );
        }
      }

      if (resolved.isEmpty ||
          resolved.last.latitude != point.latitude ||
          resolved.last.longitude != point.longitude) {
        resolved.add(point);
      }
    }

    if (resolved.length < 2) {
      return [startFallback, endFallback];
    }
    return resolved;
  }

  Future<void> _pickTravelTime(_EditableRide ride) async {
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
      ride.timeCtrl.text = _formatDuration(duration);
    });
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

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
        _pinnedFrom = latLng;
        _fromCtrl.text = reverseGeocodeLabel(latLng);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pinCenter = kFeuManila;
        _pinnedFrom = kFeuManila;
        _fromCtrl.text = reverseGeocodeLabel(kFeuManila);
      });
    }
  }

  void _onMapTap(LatLng latLng) {
    setState(() {
      _pinCenter = latLng;
      final label = reverseGeocodeLabel(latLng);
      if (_pinTarget == 0) {
        _pinnedFrom = latLng;
        _fromCtrl.text = label;
      } else {
        _pinnedTo = latLng;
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

  void _addRide() {
    setState(() => _rides.add(_EditableRide()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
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

    for (var i = 0; i < _rides.length; i++) {
      final r = _rides[i];
      final p = 'Ride ${i + 1}: ';

      if (r.modeIndex != 5) {
        final fare = double.tryParse(r.fareCtrl.text.trim());
        if (fare == null || fare <= 0) {
          _snack('${p}Enter a valid fare in Philippine Peso (₱), e.g. 15.00.');
          return;
        }
        if (fare > 5000) {
          _snack(
            '${p}Fare amount looks unusually high. Please double-check ₱.',
          );
          return;
        }
      }

      if (r.duration == null || r.duration!.inSeconds <= 0) {
        _snack('${p}Please select a valid travel time using the clock picker.');
        return;
      }
    }

    final builtRides = _rides.map((r) {
      final isTrain = r.modeIndex == 0;
      final isWalk = r.modeIndex == 5;
      return RideStep(
        startPoint: r.startCtrl.text.trim().isEmpty
            ? fromText
            : r.startCtrl.text.trim(),
        dropOffPoint: r.dropOffCtrl.text.trim().isEmpty
            ? toText
            : r.dropOffCtrl.text.trim(),
        modeIndex: r.modeIndex,
        trainLine: isTrain ? r.trainLineCtrl.text.trim() : null,
        stationFrom: isTrain ? r.stationFromCtrl.text.trim() : null,
        stationTo: isTrain ? r.stationToCtrl.text.trim() : null,
        signboard: (!isTrain && !isWalk) ? r.signboardCtrl.text.trim() : null,
        fare: isWalk ? 0.0 : (double.tryParse(r.fareCtrl.text.trim()) ?? 0.0),
        travelTime: r.timeCtrl.text.trim().isEmpty
            ? '00:20'
            : r.timeCtrl.text.trim(),
        images: List<Uint8List>.from(r.images),
      );
    }).toList();

    final routePoints = _buildPointToPointRoute(fromText, toText, builtRides);

    final route = CommuteRoute(
      id:
          widget.existingRoute?.id ??
          'route_${DateTime.now().millisecondsSinceEpoch}',
      ownerUsername: AppState.instance.currentUsername,
      from: fromText,
      to: toText,
      rides: builtRides,
      routePoints: routePoints,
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

    _leave();
  }

  void _leave() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (r) => false,
      );
    }
  }

  Widget _sectionLabel(String text, Color color, {double size = 12}) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6, left: 2),
    child: Text(
      text,
      style: GoogleFonts.poppins(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _fareField(_EditableRide ride) => TextField(
    controller: ride.fareCtrl,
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
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      filled: true,
      fillColor: C.field,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
    ),
  );

  Widget _timeField(_EditableRide ride) => GestureDetector(
    onTap: () => _pickTravelTime(ride),
    child: AbsorbPointer(
      child: PillField(
        controller: ride.timeCtrl,
        hint: 'Tap clock to select time (e.g. 00:30)',
        prefix: const Icon(
          Icons.access_time_filled,
          color: Colors.black54,
          size: 20,
        ),
        suffix: const Icon(Icons.schedule, color: Colors.black54, size: 18),
      ),
    ),
  );

  Widget _pill(
    TextEditingController c,
    String hint, {
    IconData? icon,
    Widget? trailing,
    TextInputType? keyboard,
    bool dark = false,
  }) => Container(
    height: 38,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: dark ? C.card2 : _pillFill,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: TextField(
            controller: c,
            keyboardType: keyboard,
            style: GoogleFonts.poppins(
              color: dark ? Colors.white : Colors.black87,
              fontSize: 12,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.poppins(
                color: dark ? Colors.white54 : Colors.black45,
                fontSize: 12,
              ),
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        if (trailing != null) trailing,
      ],
    ),
  );

  Widget _pinButton(int target, VoidCallback onTap, String tooltip) =>
      IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        icon: Icon(
          Icons.push_pin,
          size: 18,
          color: _pinTarget == target ? const Color(0xFF6FA800) : Colors.grey,
        ),
        onPressed: onTap,
      );

  Widget _routeSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Icon(
              Icons.arrow_back,
              size: 20,
              color: ThemeColors.text(context),
            ),
            onPressed: _leave,
          ),
          const SizedBox(width: 8),
          Text(
            widget.existingRoute != null ? 'Edit Route' : 'Route',
            style: GoogleFonts.poppins(
              color: C.lime,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      _pill(
        _fromCtrl,
        'Coming from?',
        icon: Icons.radio_button_unchecked,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Use Current Live GPS',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.my_location, size: 18, color: Colors.teal),
              onPressed: _detectGps,
            ),
            const SizedBox(width: 8),
            _pinButton(
              0,
              () => setState(() => _pinTarget = 0),
              'Pin Origin on Map',
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      _pill(
        _toCtrl,
        'Going to?',
        icon: Icons.location_on_outlined,
        trailing: _pinButton(
          1,
          () => setState(() => _pinTarget = 1),
          'Pin Destination on Map',
        ),
      ),
    ],
  );

  Widget _modeSelector(_EditableRide ride) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (var m = 0; m < kModes.length; m++)
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ModeTile(
              mode: kModes[m],
              size: 80,
              selected: ride.modeIndex == m,
              onTap: () => setState(() => ride.modeIndex = m),
            ),
          ),
      ],
    ),
  );

  static const _trainLines = ['LRT-1', 'LRT-2', 'MRT-3'];

  Widget _trainLineButtons(_EditableRide ride) => Row(
    children: [
      for (final line in _trainLines)
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: line == _trainLines.last ? 0 : 10),
            child: GestureDetector(
              onTap: () => setState(() => ride.trainLineCtrl.text = line),
              child: Container(
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: C.card2,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: ride.trainLineCtrl.text == line
                        ? Colors.white
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  line,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _photoStrip(_EditableRide ride) => SizedBox(
    height: 56,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (var i = 0; i < ride.images.length; i++)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    ride.images[i],
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: GestureDetector(
                    onTap: () => setState(() => ride.images.removeAt(i)),
                    child: const CircleAvatar(
                      radius: 9,
                      backgroundColor: Colors.black87,
                      child: Icon(Icons.close, size: 11, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        GestureDetector(
          onTap: () => _pickImagesForRide(ride),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFBFC4C2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.add, color: Colors.white70, size: 26),
          ),
        ),
      ],
    ),
  );

  Widget _rideBox(int index, _EditableRide ride) {
    final isTrain = ride.modeIndex == 0;
    final isWalk = ride.modeIndex == 5;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DarkCard(
        radius: 26,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Ride ${index + 1}',
                      style: GoogleFonts.poppins(
                        color: C.cyan,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                if (_rides.length > 1)
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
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
            _pill(
              ride.startCtrl,
              'Starting Point',
              icon: Icons.radio_button_unchecked,
            ),
            const SizedBox(height: 8),
            _pill(
              ride.dropOffCtrl,
              'Drop-off point',
              icon: Icons.location_on_outlined,
            ),
            _sectionLabel('Transportation Mode', C.lime, size: 13),
            _modeSelector(ride),
            if (isTrain) ...[
              const SizedBox(height: 14),
              _trainLineButtons(ride),
              const SizedBox(height: 10),
              _pill(
                ride.stationFromCtrl,
                'Station from',
                icon: Icons.location_on_outlined,
                dark: true,
              ),
              const SizedBox(height: 8),
              _pill(
                ride.stationToCtrl,
                'Station to',
                icon: Icons.location_on_outlined,
                dark: true,
              ),
            ] else if (!isWalk) ...[
              _sectionLabel('Vehicle Signboards', C.lime),
              _pill(ride.signboardCtrl, 'Type Here'),
            ],
            if (!isWalk) ...[
              _sectionLabel('Fare (PHP / ₱)', C.lime),
              _fareField(ride),
            ],
            _sectionLabel('Travel Time', C.lime),
            _timeField(ride),
            _sectionLabel('Attach Images', C.lime),
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 8),
              child: Text(
                'Share images that make your route easier to follow.',
                style: GoogleFonts.poppins(color: C.lime, fontSize: 8),
              ),
            ),
            _photoStrip(ride),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingRoute != null;
    final previewPoints = <LatLng>[
      if (_pinnedFrom != null) _pinnedFrom!,
      if (_pinnedTo != null) _pinnedTo!,
    ];

    return MapSheetPage(
      sheetFraction: 0.76,
      showPin: previewPoints.length < 2,
      showRoute: previewPoints.length >= 2,
      pinCenter: _pinCenter,
      routePoints: previewPoints.length >= 2 ? previewPoints : null,
      onMapTap: _onMapTap,
      sheet: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _routeSection(),
          const SizedBox(height: 14),
          for (var i = 0; i < _rides.length; i++) _rideBox(i, _rides[i]),
          Row(
            children: [
              Expanded(
                child: PillButton(
                  label: '+ Add another ride',
                  color: C.pink,
                  textColor: Colors.white,
                  height: 40,
                  fontSize: 11,
                  onTap: _addRide,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PillButton(
                  label: isEdit ? 'Save Changes' : 'Share Route!',
                  color: C.cyan,
                  height: 40,
                  fontSize: 11,
                  onTap: _submitRoute,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
