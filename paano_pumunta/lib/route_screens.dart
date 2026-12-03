// // // import 'package:flutter/material.dart';
// // // import 'package:geolocator/geolocator.dart';
// // // import 'package:google_fonts/google_fonts.dart';
// // // import 'package:latlong2/latlong.dart';

// // // import 'app_state.dart';
// // // import 'common.dart';
// // // import 'live_gps_map.dart';
// // // import 'map_widget.dart';
// // // import 'share_route.dart';

// // // class RouteBox extends StatelessWidget {
// // //   final TextEditingController from;
// // //   final TextEditingController to;
// // //   final VoidCallback? onUseLiveGpsFrom;
// // //   final VoidCallback? onPinFromMap;
// // //   final VoidCallback? onPinToMap;
// // //   final int activePinTarget;

// // //   const RouteBox({
// // //     super.key,
// // //     required this.from,
// // //     required this.to,
// // //     this.onUseLiveGpsFrom,
// // //     this.onPinFromMap,
// // //     this.onPinToMap,
// // //     this.activePinTarget = 0,
// // //   });

// // //   Widget _field(
// // //     TextEditingController c,
// // //     String hint,
// // //     bool bold, {
// // //     Widget? trailing,
// // //   }) => Row(
// // //     children: [
// // //       Expanded(
// // //         child: TextField(
// // //           controller: c,
// // //           style: GoogleFonts.poppins(
// // //             color: Colors.white,
// // //             fontSize: bold ? 14 : 13,
// // //             fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
// // //           ),
// // //           decoration: InputDecoration(
// // //             hintText: hint,
// // //             hintStyle: GoogleFonts.poppins(
// // //               color: bold ? Colors.white : Colors.white54,
// // //               fontSize: bold ? 14 : 13,
// // //               fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
// // //             ),
// // //             isDense: true,
// // //             border: InputBorder.none,
// // //             contentPadding: EdgeInsets.zero,
// // //           ),
// // //         ),
// // //       ),
// // //       if (trailing != null) trailing,
// // //     ],
// // //   );

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return DarkCard(
// // //       padding: const EdgeInsets.all(16),
// // //       child: Row(
// // //         children: [
// // //           const Column(
// // //             children: [
// // //               Icon(Icons.radio_button_unchecked, color: C.cyan, size: 18),
// // //               SizedBox(height: 8),
// // //               Icon(Icons.more_vert, size: 14, color: Colors.white70),
// // //               SizedBox(height: 8),
// // //               Icon(Icons.location_on, color: C.pink, size: 22),
// // //             ],
// // //           ),
// // //           const SizedBox(width: 10),
// // //           Expanded(
// // //             child: Column(
// // //               children: [
// // //                 _field(
// // //                   from,
// // //                   'Coming from?',
// // //                   false,
// // //                   trailing: Row(
// // //                     mainAxisSize: MainAxisSize.min,
// // //                     children: [
// // //                       if (onUseLiveGpsFrom != null)
// // //                         IconButton(
// // //                           tooltip: 'Use Current Live GPS',
// // //                           padding: EdgeInsets.zero,
// // //                           constraints: const BoxConstraints(),
// // //                           icon: const Icon(
// // //                             Icons.my_location,
// // //                             color: C.cyan,
// // //                             size: 18,
// // //                           ),
// // //                           onPressed: onUseLiveGpsFrom,
// // //                         ),
// // //                       if (onPinFromMap != null) ...[
// // //                         const SizedBox(width: 8),
// // //                         IconButton(
// // //                           tooltip: 'Pin Origin on Map',
// // //                           padding: EdgeInsets.zero,
// // //                           constraints: const BoxConstraints(),
// // //                           icon: Icon(
// // //                             Icons.push_pin,
// // //                             color: activePinTarget == 0
// // //                                 ? C.lime
// // //                                 : Colors.white54,
// // //                             size: 18,
// // //                           ),
// // //                           onPressed: onPinFromMap,
// // //                         ),
// // //                       ],
// // //                     ],
// // //                   ),
// // //                 ),
// // //                 const Divider(color: Colors.white12, height: 16),
// // //                 _field(
// // //                   to,
// // //                   'Saan ka pupunta? (Going to?)',
// // //                   true,
// // //                   trailing: onPinToMap != null
// // //                       ? IconButton(
// // //                           tooltip: 'Pin Destination on Map',
// // //                           padding: EdgeInsets.zero,
// // //                           constraints: const BoxConstraints(),
// // //                           icon: Icon(
// // //                             Icons.push_pin,
// // //                             color: activePinTarget == 1
// // //                                 ? C.lime
// // //                                 : Colors.white54,
// // //                             size: 18,
// // //                           ),
// // //                           onPressed: onPinToMap,
// // //                         )
// // //                       : null,
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }

// // // class HomeScreen extends StatefulWidget {
// // //   const HomeScreen({super.key});

// // //   @override
// // //   State<HomeScreen> createState() => _HomeScreenState();
// // // }

// // // class _HomeScreenState extends State<HomeScreen> {
// // //   final _from = TextEditingController();
// // //   final _to = TextEditingController();
// // //   LatLng _pinnedLocation = kFeuManila;
// // //   int _pinTarget = 0;
// // //   bool _locating = false;

// // //   @override
// // //   void dispose() {
// // //     _from.dispose();
// // //     _to.dispose();
// // //     super.dispose();
// // //   }

// // //   Future<void> _detectCurrentGps() async {
// // //     if (_locating) return;
// // //     setState(() => _locating = true);

// // //     try {
// // //       var perm = await Geolocator.checkPermission();
// // //       if (perm == LocationPermission.denied) {
// // //         perm = await Geolocator.requestPermission();
// // //       }
// // //       final pos = await Geolocator.getCurrentPosition(
// // //         locationSettings: const LocationSettings(
// // //           accuracy: LocationAccuracy.medium,
// // //           timeLimit: Duration(seconds: 6),
// // //         ),
// // //       );
// // //       final latLng = LatLng(pos.latitude, pos.longitude);
// // //       if (!mounted) return;
// // //       setState(() {
// // //         _pinnedLocation = latLng;
// // //         _from.text = reverseGeocodeLabel(latLng);
// // //       });
// // //     } catch (_) {
// // //       if (!mounted) return;
// // //       setState(() {
// // //         _pinnedLocation = kFeuManila;
// // //         _from.text = reverseGeocodeLabel(kFeuManila);
// // //       });
// // //     } finally {
// // //       if (mounted) setState(() => _locating = false);
// // //     }
// // //   }

// // //   void _handleMapTap(LatLng latLng) {
// // //     setState(() {
// // //       _pinnedLocation = latLng;
// // //       final address = reverseGeocodeLabel(latLng);
// // //       if (_pinTarget == 0) {
// // //         _from.text = address;
// // //       } else {
// // //         _to.text = address;
// // //       }
// // //     });
// // //     ScaffoldMessenger.of(context).showSnackBar(
// // //       SnackBar(
// // //         content: Text(
// // //           _pinTarget == 0
// // //               ? 'Origin pinned! Tap push-pin on "Saan ka pupunta?" to pin destination.'
// // //               : 'Destination pinned!',
// // //         ),
// // //         duration: const Duration(seconds: 2),
// // //       ),
// // //     );
// // //   }

// // //   void _search() {
// // //     final f = _from.text.trim().isEmpty ? 'FEU Manila' : _from.text.trim();
// // //     final t = _to.text.trim().isEmpty ? 'SM Fairview' : _to.text.trim();
// // //     Navigator.of(context).push(
// // //       MaterialPageRoute(
// // //         builder: (_) => SearchResultsScreen(from: f, to: t),
// // //       ),
// // //     );
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return ListenableBuilder(
// // //       listenable: AppState.instance,
// // //       builder: (context, _) {
// // //         final history = AppState.instance.commuteHistory;
// // //         return MapSheetPage(
// // //           sheetFraction: 0.66,
// // //           showPin: true,
// // //           pinCenter: _pinnedLocation,
// // //           onMapTap: _handleMapTap,
// // //           sheet: ListView(
// // //             padding: const EdgeInsets.all(16),
// // //             children: [
// // //               Text(
// // //                 _pinTarget == 0
// // //                     ? 'Tip: Tap the map above to pin "Coming from" or tap GPS icon'
// // //                     : 'Tip: Tap the map above to pin "Saan ka pupunta?"',
// // //                 style: GoogleFonts.poppins(
// // //                   color: ThemeColors.isDark(context)
// // //                       ? C.cyan
// // //                       : const Color(0xFF007A82),
// // //                   fontSize: 10,
// // //                 ),
// // //               ),
// // //               const SizedBox(height: 8),
// // //               RouteBox(
// // //                 from: _from,
// // //                 to: _to,
// // //                 activePinTarget: _pinTarget,
// // //                 onUseLiveGpsFrom: _detectCurrentGps,
// // //                 onPinFromMap: () => setState(() => _pinTarget = 0),
// // //                 onPinToMap: () => setState(() => _pinTarget = 1),
// // //               ),
// // //               const SizedBox(height: 12),
// // //               PillButton(
// // //                 label: _locating ? 'Detecting GPS...' : 'Search Routes',
// // //                 icon: Icons.search,
// // //                 color: C.lime,
// // //                 height: 46,
// // //                 onTap: _search,
// // //               ),
// // //               const SizedBox(height: 12),
// // //               if (history.isEmpty)
// // //                 DarkCard(
// // //                   radius: 24,
// // //                   padding: const EdgeInsets.symmetric(vertical: 28),
// // //                   child: Column(
// // //                     children: [
// // //                       const Icon(Icons.history, color: Colors.grey, size: 38),
// // //                       const SizedBox(height: 6),
// // //                       Text(
// // //                         'Recent Trips',
// // //                         style: GoogleFonts.poppins(color: Colors.grey),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                 )
// // //               else ...[
// // //                 Padding(
// // //                   padding: const EdgeInsets.only(bottom: 8, left: 4),
// // //                   child: Text(
// // //                     'Recent Trips & Saved Activity',
// // //                     style: GoogleFonts.poppins(
// // //                       color: ThemeColors.isDark(context)
// // //                           ? C.lime
// // //                           : const Color(0xFF2E5C00),
// // //                       fontWeight: FontWeight.w700,
// // //                       fontSize: 12,
// // //                     ),
// // //                   ),
// // //                 ),
// // //                 for (final route in history.take(3))
// // //                   Padding(
// // //                     padding: const EdgeInsets.only(bottom: 8),
// // //                     child: InkWell(
// // //                       borderRadius: BorderRadius.circular(18),
// // //                       onTap: () => Navigator.of(context).push(
// // //                         MaterialPageRoute(
// // //                           builder: (_) => RouteDetailsScreen(route: route),
// // //                         ),
// // //                       ),
// // //                       child: DarkCard(
// // //                         radius: 18,
// // //                         padding: const EdgeInsets.all(12),
// // //                         child: Row(
// // //                           children: [
// // //                             const Icon(Icons.history, color: C.cyan, size: 22),
// // //                             const SizedBox(width: 10),
// // //                             Expanded(
// // //                               child: RouteHeading(
// // //                                 from: route.from,
// // //                                 to: route.to,
// // //                                 color: Colors.white,
// // //                                 size: 13,
// // //                               ),
// // //                             ),
// // //                             const Icon(Icons.chevron_right, color: C.lime),
// // //                           ],
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ),
// // //               ],
// // //             ],
// // //           ),
// // //         );
// // //       },
// // //     );
// // //   }
// // // }

// // // class SearchResultsScreen extends StatefulWidget {
// // //   final String from;
// // //   final String to;
// // //   const SearchResultsScreen({super.key, required this.from, required this.to});

// // //   @override
// // //   State<SearchResultsScreen> createState() => _SearchResultsScreenState();
// // // }

// // // class _SearchResultsScreenState extends State<SearchResultsScreen> {
// // //   late final _from = TextEditingController(text: widget.from);
// // //   late final _to = TextEditingController(text: widget.to);

// // //   @override
// // //   void dispose() {
// // //     _from.dispose();
// // //     _to.dispose();
// // //     super.dispose();
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return ListenableBuilder(
// // //       listenable: AppState.instance,
// // //       builder: (context, _) {
// // //         final results = AppState.instance.searchRoutes(_from.text, _to.text);
// // //         return MapSheetPage(
// // //           sheetFraction: 0.72,
// // //           showPin: true,
// // //           sheet: ListView(
// // //             padding: const EdgeInsets.all(16),
// // //             children: [
// // //               RouteBox(from: _from, to: _to),
// // //               const SizedBox(height: 12),
// // //               PillButton(
// // //                 label: 'Search Routes',
// // //                 icon: Icons.search,
// // //                 color: C.lime,
// // //                 height: 46,
// // //                 onTap: () => setState(() {}),
// // //               ),
// // //               Padding(
// // //                 padding: const EdgeInsets.only(top: 14, bottom: 6, left: 4),
// // //                 child: Text(
// // //                   'Route Results (${results.length})',
// // //                   style: GoogleFonts.poppins(
// // //                     color: ThemeColors.subtext(context),
// // //                     fontSize: 12,
// // //                   ),
// // //                 ),
// // //               ),
// // //               for (final route in results)
// // //                 Padding(
// // //                   padding: const EdgeInsets.only(bottom: 12),
// // //                   child: DarkCard(
// // //                     radius: 22,
// // //                     padding: const EdgeInsets.all(16),
// // //                     child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         RouteHeading(from: route.from, to: route.to),
// // //                         const SizedBox(height: 4),
// // //                         Text(
// // //                           'By ${route.ownerUsername} • ₱${route.totalFare.toStringAsFixed(2)} • ${route.summaryModes}',
// // //                           style: GoogleFonts.poppins(
// // //                             color: Colors.white70,
// // //                             fontSize: 11,
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 10),
// // //                         Container(
// // //                           padding: const EdgeInsets.symmetric(
// // //                             horizontal: 14,
// // //                             vertical: 8,
// // //                           ),
// // //                           decoration: BoxDecoration(
// // //                             color: C.card2,
// // //                             borderRadius: BorderRadius.circular(22),
// // //                           ),
// // //                           child: CommuterStats(
// // //                             sharedCount: route.sharedCount,
// // //                             approvedCount: route.likes,
// // //                           ),
// // //                         ),
// // //                         const SizedBox(height: 10),
// // //                         Align(
// // //                           alignment: Alignment.centerRight,
// // //                           child: PillButton(
// // //                             label: 'Full Route Details ➜',
// // //                             color: C.cyan,
// // //                             height: 30,
// // //                             fontSize: 10,
// // //                             onTap: () {
// // //                               AppState.instance.recordHistory(route);
// // //                               Navigator.of(context).push(
// // //                                 MaterialPageRoute(
// // //                                   builder: (_) =>
// // //                                       RouteDetailsScreen(route: route),
// // //                                 ),
// // //                               );
// // //                             },
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ),
// // //             ],
// // //           ),
// // //         );
// // //       },
// // //     );
// // //   }
// // // }

// // // class RouteDetailsScreen extends StatelessWidget {
// // //   final CommuteRoute? route;
// // //   final String from;
// // //   final String to;

// // //   const RouteDetailsScreen({
// // //     super.key,
// // //     this.route,
// // //     this.from = 'FEU Manila',
// // //     this.to = 'SM Fairview',
// // //   });

// // //   Widget _numbered(String n, Mode m) => Padding(
// // //     padding: const EdgeInsets.only(right: 10),
// // //     child: Column(
// // //       children: [
// // //         Text(
// // //           n,
// // //           style: GoogleFonts.poppins(
// // //             color: Colors.white,
// // //             fontSize: 10,
// // //             fontWeight: FontWeight.w600,
// // //           ),
// // //         ),
// // //         const SizedBox(height: 2),
// // //         ModeTile(mode: m, size: 46, bg: C.lime, showLabel: false),
// // //       ],
// // //     ),
// // //   );

// // //   Widget _infoCard(IconData icon, String label, String value) => DarkCard(
// // //     radius: 22,
// // //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
// // //     child: Row(
// // //       children: [
// // //         Icon(icon, color: Colors.white, size: 28),
// // //         const SizedBox(width: 14),
// // //         Column(
// // //           crossAxisAlignment: CrossAxisAlignment.start,
// // //           children: [
// // //             Text(
// // //               label,
// // //               style: GoogleFonts.poppins(color: Colors.white70, fontSize: 10),
// // //             ),
// // //             Text(
// // //               value,
// // //               style: GoogleFonts.poppins(
// // //                 color: C.lime,
// // //                 fontWeight: FontWeight.w800,
// // //                 fontSize: 15,
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ],
// // //     ),
// // //   );

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final matching = AppState.instance.searchRoutes(from, to);
// // //     final activeRoute =
// // //         route ??
// // //         (matching.isNotEmpty
// // //             ? matching.first
// // //             : AppState.instance.allRoutes.first);
// // //     final points = activeRoute.routePoints.isNotEmpty
// // //         ? activeRoute.routePoints
// // //         : buildRoutePoints(activeRoute.from, activeRoute.to);

// // //     return MapSheetPage(
// // //       sheetFraction: 0.64,
// // //       showRoute: true,
// // //       routePoints: points,
// // //       sheet: ListenableBuilder(
// // //         listenable: AppState.instance,
// // //         builder: (context, _) {
// // //           final isSaved = AppState.instance.isRouteSaved(activeRoute.id);
// // //           return ListView(
// // //             padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
// // //             children: [
// // //               Row(
// // //                 children: [
// // //                   const Icon(Icons.location_on, color: C.pink, size: 22),
// // //                   const SizedBox(width: 6),
// // //                   Expanded(
// // //                     child: RouteHeading(
// // //                       from: activeRoute.from,
// // //                       to: activeRoute.to,
// // //                       color: ThemeColors.text(context),
// // //                       size: 16,
// // //                     ),
// // //                   ),
// // //                   IconButton(
// // //                     padding: EdgeInsets.zero,
// // //                     constraints: const BoxConstraints(),
// // //                     tooltip: isSaved ? 'Saved' : 'Save Route',
// // //                     onPressed: () {
// // //                       AppState.instance.toggleSaveRoute(activeRoute);
// // //                       ScaffoldMessenger.of(context).showSnackBar(
// // //                         SnackBar(
// // //                           content: Text(
// // //                             AppState.instance.isRouteSaved(activeRoute.id)
// // //                                 ? 'Route saved to Saved Routes!'
// // //                                 : 'Removed from Saved Routes.',
// // //                           ),
// // //                           duration: const Duration(seconds: 2),
// // //                         ),
// // //                       );
// // //                     },
// // //                     icon: Icon(
// // //                       isSaved ? Icons.bookmark : Icons.bookmark_border,
// // //                       color: isSaved ? Colors.white : ThemeColors.text(context),
// // //                       size: 24,
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               const SizedBox(height: 10),
// // //               DarkCard(
// // //                 radius: 22,
// // //                 padding: const EdgeInsets.fromLTRB(16, 10, 12, 12),
// // //                 child: Row(
// // //                   children: [
// // //                     const Icon(
// // //                       Icons.directions_bus,
// // //                       color: Colors.white,
// // //                       size: 30,
// // //                     ),
// // //                     const SizedBox(width: 14),
// // //                     Expanded(
// // //                       child: Column(
// // //                         crossAxisAlignment: CrossAxisAlignment.start,
// // //                         children: [
// // //                           Text(
// // //                             'Transportation Modes',
// // //                             style: GoogleFonts.poppins(
// // //                               color: Colors.white70,
// // //                               fontSize: 10,
// // //                             ),
// // //                           ),
// // //                           const SizedBox(height: 4),
// // //                           SingleChildScrollView(
// // //                             scrollDirection: Axis.horizontal,
// // //                             child: Row(
// // //                               children: [
// // //                                 for (
// // //                                   var i = 0;
// // //                                   i < activeRoute.rides.length;
// // //                                   i++
// // //                                 )
// // //                                   _numbered(
// // //                                     '${i + 1}',
// // //                                     kModes[activeRoute.rides[i].modeIndex],
// // //                                   ),
// // //                               ],
// // //                             ),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               const SizedBox(height: 8),
// // //               _infoCard(
// // //                 Icons.payments_outlined,
// // //                 'Fare',
// // //                 activeRoute.totalFare.toStringAsFixed(2),
// // //               ),
// // //               const SizedBox(height: 8),
// // //               _infoCard(
// // //                 Icons.schedule,
// // //                 'Travel Time',
// // //                 activeRoute.totalDurationLabel,
// // //               ),
// // //               const SizedBox(height: 8),
// // //               DarkCard(
// // //                 radius: 22,
// // //                 padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
// // //                 child: Row(
// // //                   children: [
// // //                     Expanded(
// // //                       child: CommuterStats(
// // //                         sharedCount: activeRoute.sharedCount,
// // //                         approvedCount: activeRoute.likes,
// // //                       ),
// // //                     ),
// // //                     GestureDetector(
// // //                       onTap: () =>
// // //                           AppState.instance.toggleLikeRoute(activeRoute),
// // //                       child: CircleAvatar(
// // //                         radius: 15,
// // //                         backgroundColor: C.lime,
// // //                         child: Icon(
// // //                           activeRoute.liked
// // //                               // ? Icons.thumb_up_alt
// // //                               : Icons.arrow_forward,
// // //                           size: 16,
// // //                           color: Colors.black,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               const SizedBox(height: 12),
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: PillButton(
// // //                       label: 'Step-by-step guide',
// // //                       color: C.cyan,
// // //                       height: 36,
// // //                       fontSize: 10.5,
// // //                       onTap: () => Navigator.of(context).push(
// // //                         MaterialPageRoute(
// // //                           builder: (_) => StepGuideScreen(route: activeRoute),
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 8),
// // //                   Expanded(
// // //                     child: PillButton(
// // //                       label: 'Start Travel',
// // //                       color: C.pink,
// // //                       textColor: Colors.white,
// // //                       height: 36,
// // //                       fontSize: 11,
// // //                       onTap: () {
// // //                         AppState.instance.recordHistory(activeRoute);
// // //                         Navigator.of(context).push(
// // //                           MaterialPageRoute(
// // //                             builder: (_) => LiveMapScreen(
// // //                               routePoints: points,
// // //                               destination: points.last,
// // //                               durationLabel: activeRoute.totalDurationLabel,
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 8),
// // //                   Expanded(
// // //                     child: PillButton(
// // //                       label: 'Share',
// // //                       color: C.lime,
// // //                       height: 36,
// // //                       fontSize: 11,
// // //                       onTap: () {
// // //                         activeRoute.sharedCount++;
// // //                         AppState.instance.notifyListeners();
// // //                         ScaffoldMessenger.of(context).showSnackBar(
// // //                           const SnackBar(
// // //                             content: Text(
// // //                               'Route shared! You can also attach it in Community comments.',
// // //                             ),
// // //                           ),
// // //                         );
// // //                       },
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             ],
// // //           );
// // //         },
// // //       ),
// // //     );
// // //   }
// // // }

// // // class StepGuideScreen extends StatelessWidget {
// // //   final CommuteRoute? route;
// // //   const StepGuideScreen({super.key, this.route});

// // //   Widget _step(int n, String text, [String? highlight]) => Padding(
// // //     padding: const EdgeInsets.only(bottom: 10),
// // //     child: DarkCard(
// // //       radius: 32,
// // //       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
// // //       color: const Color(0xFF353733),
// // //       child: Row(
// // //         children: [
// // //           CircleAvatar(
// // //             radius: 22,
// // //             backgroundColor: C.lime,
// // //             child: Text(
// // //               '$n',
// // //               style: GoogleFonts.poppins(
// // //                 color: Colors.black,
// // //                 fontWeight: FontWeight.w800,
// // //                 fontSize: 18,
// // //               ),
// // //             ),
// // //           ),
// // //           const SizedBox(width: 14),
// // //           Expanded(
// // //             child: Column(
// // //               crossAxisAlignment: CrossAxisAlignment.start,
// // //               children: [
// // //                 Text(
// // //                   text,
// // //                   style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
// // //                 ),
// // //                 if (highlight != null && highlight.isNotEmpty)
// // //                   Text(
// // //                     highlight,
// // //                     style: GoogleFonts.poppins(
// // //                       color: C.lime,
// // //                       fontSize: 11.5,
// // //                       fontWeight: FontWeight.w700,
// // //                     ),
// // //                   ),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     ),
// // //   );

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final activeRoute = route ?? AppState.instance.allRoutes.first;
// // //     final uploadedPhotos = activeRoute.allPhotos;

// // //     return MapSheetPage(
// // //       sheetFraction: 0.88,
// // //       showRoute: true,
// // //       routePoints: activeRoute.routePoints,
// // //       sheet: ListView(
// // //         padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
// // //         children: [
// // //           Align(
// // //             alignment: Alignment.centerLeft,
// // //             child: IconButton(
// // //               padding: EdgeInsets.zero,
// // //               constraints: const BoxConstraints(),
// // //               alignment: Alignment.centerLeft,
// // //               icon: Icon(
// // //                 Icons.arrow_back,
// // //                 color: ThemeColors.text(context),
// // //                 size: 24,
// // //               ),
// // //               onPressed: () => Navigator.of(context).pop(),
// // //             ),
// // //           ),
// // //           const SizedBox(height: 6),
// // //           RouteHeading(
// // //             from: activeRoute.from,
// // //             to: activeRoute.to,
// // //             color: ThemeColors.text(context),
// // //             size: 18,
// // //           ),
// // //           const SizedBox(height: 14),
// // //           for (var i = 0; i < activeRoute.rides.length; i++) ...[
// // //             _step(
// // //               i + 1,
// // //               activeRoute.rides[i].modeIndex == 5
// // //                   ? 'From ${activeRoute.rides[i].startPoint}, walk going to ${activeRoute.rides[i].dropOffPoint}.'
// // //                   : 'Ride a ${kModes[activeRoute.rides[i].modeIndex].label.toLowerCase()} with signboards:',
// // //               activeRoute.rides[i].modeIndex == 5
// // //                   ? null
// // //                   : (activeRoute.rides[i].isTrain
// // //                         ? '${activeRoute.rides[i].trainLine}: ${activeRoute.rides[i].stationFrom} ➜ ${activeRoute.rides[i].stationTo}'
// // //                         : (activeRoute.rides[i].signboard != null &&
// // //                                   activeRoute.rides[i].signboard!.isNotEmpty
// // //                               ? activeRoute.rides[i].signboard
// // //                               : 'To ${activeRoute.rides[i].dropOffPoint}')),
// // //             ),
// // //           ],
// // //           _step(activeRoute.rides.length + 1, 'Drop off at ${activeRoute.to}.'),
// // //           Padding(
// // //             padding: const EdgeInsets.only(top: 6, bottom: 8, left: 4),
// // //             child: Text(
// // //               'Photos',
// // //               style: GoogleFonts.poppins(
// // //                 color: ThemeColors.text(context),
// // //                 fontSize: 13,
// // //                 fontWeight: FontWeight.w700,
// // //               ),
// // //             ),
// // //           ),
// // //           if (uploadedPhotos.isEmpty)
// // //             DarkCard(
// // //               radius: 16,
// // //               padding: const EdgeInsets.all(14),
// // //               child: Text(
// // //                 'No commuter photos uploaded for this route yet.',
// // //                 style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
// // //               ),
// // //             )
// // //           else
// // //             SizedBox(
// // //               height: 92,
// // //               child: ListView.separated(
// // //                 scrollDirection: Axis.horizontal,
// // //                 itemCount: uploadedPhotos.length,
// // //                 separatorBuilder: (_, __) => const SizedBox(width: 8),
// // //                 itemBuilder: (_, idx) => GestureDetector(
// // //                   onTap: () => showDialog(
// // //                     context: context,
// // //                     builder: (_) => Dialog(
// // //                       backgroundColor: C.bg,
// // //                       child: ClipRRect(
// // //                         borderRadius: BorderRadius.circular(16),
// // //                         child: Image.memory(
// // //                           uploadedPhotos[idx],
// // //                           fit: BoxFit.contain,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                   child: ClipRRect(
// // //                     borderRadius: BorderRadius.circular(14),
// // //                     child: Image.memory(
// // //                       uploadedPhotos[idx],
// // //                       width: 92,
// // //                       height: 92,
// // //                       fit: BoxFit.cover,
// // //                     ),
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }

// // // class LiveMapScreen extends StatefulWidget {
// // //   final List<LatLng> routePoints;
// // //   final LatLng destination;
// // //   final String durationLabel;
// // //   final String distanceLabel;
// // //   final String etaLabel;

// // //   const LiveMapScreen({
// // //     super.key,
// // //     this.routePoints = const [
// // //       kFeuManila,
// // //       LatLng(14.5794, 121.0359),
// // //       kMarketMarket,
// // //     ],
// // //     this.destination = kMarketMarket,
// // //     this.durationLabel = '1h 30m',
// // //     this.distanceLabel = '22 km',
// // //     this.etaLabel = '10:00 am',
// // //   });

// // //   @override
// // //   State<LiveMapScreen> createState() => _LiveMapScreenState();
// // // }

// // // class _LiveMapScreenState extends State<LiveMapScreen> {
// // //   final _liveMapController = LiveMapController();

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       body: Column(
// // //         children: [
// // //           const TopBar(),
// // //           Expanded(
// // //             child: LiveGpsMap(
// // //               controller: _liveMapController,
// // //               routePoints: widget.routePoints,
// // //               destinationPin: widget.destination,
// // //               autoFollow: true,
// // //             ),
// // //           ),
// // //           Container(
// // //             color: C.bg,
// // //             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
// // //             child: Row(
// // //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //               children: [
// // //                 GestureDetector(
// // //                   onTap: () => Navigator.of(context).pop(),
// // //                   child: const CircleAvatar(
// // //                     radius: 21,
// // //                     backgroundColor: C.lime,
// // //                     child: Icon(
// // //                       Icons.arrow_back,
// // //                       color: Colors.black,
// // //                       size: 22,
// // //                     ),
// // //                   ),
// // //                 ),
// // //                 Column(
// // //                   mainAxisSize: MainAxisSize.min,
// // //                   children: [
// // //                     Text(
// // //                       widget.durationLabel,
// // //                       style: GoogleFonts.poppins(
// // //                         color: C.lime,
// // //                         fontWeight: FontWeight.w800,
// // //                         fontSize: 20,
// // //                         height: 1.1,
// // //                       ),
// // //                     ),
// // //                     const SizedBox(height: 2),
// // //                     Text(
// // //                       '${widget.distanceLabel}  •  ${widget.etaLabel}',
// // //                       style: GoogleFonts.poppins(
// // //                         color: Colors.white70,
// // //                         fontSize: 11,
// // //                         fontWeight: FontWeight.w500,
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //                 GestureDetector(
// // //                   onTap: _liveMapController.recenter,
// // //                   child: const CircleAvatar(
// // //                     radius: 21,
// // //                     backgroundColor: C.cyan,
// // //                     child: Icon(Icons.explore, color: Colors.black, size: 22),
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }

// // import 'package:flutter/material.dart';
// // import 'package:geolocator/geolocator.dart';
// // import 'package:google_fonts/google_fonts.dart';
// // import 'package:latlong2/latlong.dart';

// // import 'app_state.dart';
// // import 'common.dart';
// // import 'live_gps_map.dart';
// // import 'map_widget.dart';
// // import 'share_route.dart';

// // class RouteBox extends StatelessWidget {
// //   final TextEditingController from;
// //   final TextEditingController to;
// //   final VoidCallback? onUseLiveGpsFrom;
// //   final VoidCallback? onPinFromMap;
// //   final VoidCallback? onPinToMap;
// //   final int activePinTarget;

// //   const RouteBox({
// //     super.key,
// //     required this.from,
// //     required this.to,
// //     this.onUseLiveGpsFrom,
// //     this.onPinFromMap,
// //     this.onPinToMap,
// //     this.activePinTarget = 0,
// //   });

// //   Widget _field(
// //     TextEditingController c,
// //     String hint,
// //     bool bold, {
// //     Widget? trailing,
// //   }) => Row(
// //     children: [
// //       Expanded(
// //         child: TextField(
// //           controller: c,
// //           style: GoogleFonts.poppins(
// //             color: Colors.white,
// //             fontSize: bold ? 14 : 13,
// //             fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
// //           ),
// //           decoration: InputDecoration(
// //             hintText: hint,
// //             hintStyle: GoogleFonts.poppins(
// //               color: bold ? Colors.white : Colors.white54,
// //               fontSize: bold ? 14 : 13,
// //               fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
// //             ),
// //             isDense: true,
// //             border: InputBorder.none,
// //             contentPadding: EdgeInsets.zero,
// //           ),
// //         ),
// //       ),
// //       if (trailing != null) trailing,
// //     ],
// //   );

// //   @override
// //   Widget build(BuildContext context) {
// //     return DarkCard(
// //       padding: const EdgeInsets.all(16),
// //       child: Row(
// //         children: [
// //           const Column(
// //             children: [
// //               Icon(Icons.radio_button_unchecked, color: C.cyan, size: 18),
// //               SizedBox(height: 8),
// //               Icon(Icons.more_vert, size: 14, color: Colors.white70),
// //               SizedBox(height: 8),
// //               Icon(Icons.location_on, color: C.pink, size: 22),
// //             ],
// //           ),
// //           const SizedBox(width: 10),
// //           Expanded(
// //             child: Column(
// //               children: [
// //                 _field(
// //                   from,
// //                   'Coming from?',
// //                   false,
// //                   trailing: Row(
// //                     mainAxisSize: MainAxisSize.min,
// //                     children: [
// //                       if (onUseLiveGpsFrom != null)
// //                         IconButton(
// //                           tooltip: 'Use Current Live GPS',
// //                           padding: EdgeInsets.zero,
// //                           constraints: const BoxConstraints(),
// //                           icon: const Icon(
// //                             Icons.my_location,
// //                             color: C.cyan,
// //                             size: 18,
// //                           ),
// //                           onPressed: onUseLiveGpsFrom,
// //                         ),
// //                       if (onPinFromMap != null) ...[
// //                         const SizedBox(width: 8),
// //                         IconButton(
// //                           tooltip: 'Pin Origin on Map',
// //                           padding: EdgeInsets.zero,
// //                           constraints: const BoxConstraints(),
// //                           icon: Icon(
// //                             Icons.push_pin,
// //                             color: activePinTarget == 0
// //                                 ? C.lime
// //                                 : Colors.white54,
// //                             size: 18,
// //                           ),
// //                           onPressed: onPinFromMap,
// //                         ),
// //                       ],
// //                     ],
// //                   ),
// //                 ),
// //                 const Divider(color: Colors.white12, height: 16),
// //                 _field(
// //                   to,
// //                   'Saan ka pupunta? (Going to?)',
// //                   true,
// //                   trailing: onPinToMap != null
// //                       ? IconButton(
// //                           tooltip: 'Pin Destination on Map',
// //                           padding: EdgeInsets.zero,
// //                           constraints: const BoxConstraints(),
// //                           icon: Icon(
// //                             Icons.push_pin,
// //                             color: activePinTarget == 1
// //                                 ? C.lime
// //                                 : Colors.white54,
// //                             size: 18,
// //                           ),
// //                           onPressed: onPinToMap,
// //                         )
// //                       : null,
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class HomeScreen extends StatefulWidget {
// //   const HomeScreen({super.key});

// //   @override
// //   State<HomeScreen> createState() => _HomeScreenState();
// // }

// // class _HomeScreenState extends State<HomeScreen> {
// //   final _from = TextEditingController();
// //   final _to = TextEditingController();
// //   LatLng _pinnedLocation = kFeuManila;
// //   int _pinTarget = 0;
// //   bool _locating = false;

// //   @override
// //   void dispose() {
// //     _from.dispose();
// //     _to.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _detectCurrentGps() async {
// //     if (_locating) return;
// //     setState(() => _locating = true);

// //     try {
// //       var perm = await Geolocator.checkPermission();
// //       if (perm == LocationPermission.denied) {
// //         perm = await Geolocator.requestPermission();
// //       }
// //       final pos = await Geolocator.getCurrentPosition(
// //         locationSettings: const LocationSettings(
// //           accuracy: LocationAccuracy.medium,
// //           timeLimit: Duration(seconds: 6),
// //         ),
// //       );
// //       final latLng = LatLng(pos.latitude, pos.longitude);
// //       if (!mounted) return;
// //       setState(() {
// //         _pinnedLocation = latLng;
// //         _from.text = reverseGeocodeLabel(latLng);
// //       });
// //     } catch (_) {
// //       if (!mounted) return;
// //       setState(() {
// //         _pinnedLocation = kFeuManila;
// //         _from.text = reverseGeocodeLabel(kFeuManila);
// //       });
// //     } finally {
// //       if (mounted) setState(() => _locating = false);
// //     }
// //   }

// //   void _handleMapTap(LatLng latLng) {
// //     setState(() {
// //       _pinnedLocation = latLng;
// //       final address = reverseGeocodeLabel(latLng);
// //       if (_pinTarget == 0) {
// //         _from.text = address;
// //       } else {
// //         _to.text = address;
// //       }
// //     });
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(
// //         content: Text(
// //           _pinTarget == 0
// //               ? 'Origin pinned! Tap push-pin on "Saan ka pupunta?" to pin destination.'
// //               : 'Destination pinned!',
// //         ),
// //         duration: const Duration(seconds: 2),
// //       ),
// //     );
// //   }

// //   void _search() {
// //     final f = _from.text.trim().isEmpty ? 'FEU Manila' : _from.text.trim();
// //     final t = _to.text.trim().isEmpty ? 'SM Fairview' : _to.text.trim();
// //     Navigator.of(context).push(
// //       MaterialPageRoute(
// //         builder: (_) => SearchResultsScreen(from: f, to: t),
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return ListenableBuilder(
// //       listenable: AppState.instance,
// //       builder: (context, _) {
// //         final history = AppState.instance.commuteHistory;
// //         return MapSheetPage(
// //           sheetFraction: 0.66,
// //           showPin: true,
// //           pinCenter: _pinnedLocation,
// //           onMapTap: _handleMapTap,
// //           sheet: ListView(
// //             padding: const EdgeInsets.all(16),
// //             children: [
// //               Text(
// //                 _pinTarget == 0
// //                     ? 'Tip: Tap the map above to pin "Coming from" or tap GPS icon'
// //                     : 'Tip: Tap the map above to pin "Saan ka pupunta?"',
// //                 style: GoogleFonts.poppins(
// //                   color: ThemeColors.isDark(context)
// //                       ? C.cyan
// //                       : const Color(0xFF007A82),
// //                   fontSize: 10,
// //                 ),
// //               ),
// //               const SizedBox(height: 8),
// //               RouteBox(
// //                 from: _from,
// //                 to: _to,
// //                 activePinTarget: _pinTarget,
// //                 onUseLiveGpsFrom: _detectCurrentGps,
// //                 onPinFromMap: () => setState(() => _pinTarget = 0),
// //                 onPinToMap: () => setState(() => _pinTarget = 1),
// //               ),
// //               const SizedBox(height: 12),
// //               PillButton(
// //                 label: _locating ? 'Detecting GPS...' : 'Search Routes',
// //                 icon: Icons.search,
// //                 color: C.lime,
// //                 height: 46,
// //                 onTap: _search,
// //               ),
// //               const SizedBox(height: 12),
// //               if (history.isEmpty)
// //                 DarkCard(
// //                   radius: 24,
// //                   padding: const EdgeInsets.symmetric(vertical: 28),
// //                   child: Column(
// //                     children: [
// //                       const Icon(Icons.history, color: Colors.grey, size: 38),
// //                       const SizedBox(height: 6),
// //                       Text(
// //                         'Recent Trips',
// //                         style: GoogleFonts.poppins(color: Colors.grey),
// //                       ),
// //                     ],
// //                   ),
// //                 )
// //               else ...[
// //                 Padding(
// //                   padding: const EdgeInsets.only(bottom: 8, left: 4),
// //                   child: Text(
// //                     'Recent Trips & Saved Activity',
// //                     style: GoogleFonts.poppins(
// //                       color: ThemeColors.isDark(context)
// //                           ? C.lime
// //                           : const Color(0xFF2E5C00),
// //                       fontWeight: FontWeight.w700,
// //                       fontSize: 12,
// //                     ),
// //                   ),
// //                 ),
// //                 for (final route in history.take(3))
// //                   Padding(
// //                     padding: const EdgeInsets.only(bottom: 8),
// //                     child: InkWell(
// //                       borderRadius: BorderRadius.circular(18),
// //                       onTap: () => Navigator.of(context).push(
// //                         MaterialPageRoute(
// //                           builder: (_) => RouteDetailsScreen(route: route),
// //                         ),
// //                       ),
// //                       child: DarkCard(
// //                         radius: 18,
// //                         padding: const EdgeInsets.all(12),
// //                         child: Row(
// //                           children: [
// //                             const Icon(Icons.history, color: C.cyan, size: 22),
// //                             const SizedBox(width: 10),
// //                             Expanded(
// //                               child: RouteHeading(
// //                                 from: route.from,
// //                                 to: route.to,
// //                                 color: Colors.white,
// //                                 size: 13,
// //                               ),
// //                             ),
// //                             const Icon(Icons.chevron_right, color: C.lime),
// //                           ],
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //               ],
// //             ],
// //           ),
// //         );
// //       },
// //     );
// //   }
// // }

// // class SearchResultsScreen extends StatefulWidget {
// //   final String from;
// //   final String to;
// //   const SearchResultsScreen({super.key, required this.from, required this.to});

// //   @override
// //   State<SearchResultsScreen> createState() => _SearchResultsScreenState();
// // }

// // class _SearchResultsScreenState extends State<SearchResultsScreen> {
// //   late final _from = TextEditingController(text: widget.from);
// //   late final _to = TextEditingController(text: widget.to);

// //   @override
// //   void dispose() {
// //     _from.dispose();
// //     _to.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return ListenableBuilder(
// //       listenable: AppState.instance,
// //       builder: (context, _) {
// //         final results = AppState.instance.searchRoutes(_from.text, _to.text);
// //         return MapSheetPage(
// //           sheetFraction: 0.72,
// //           showPin: true,
// //           sheet: ListView(
// //             padding: const EdgeInsets.all(16),
// //             children: [
// //               RouteBox(from: _from, to: _to),
// //               const SizedBox(height: 12),
// //               PillButton(
// //                 label: 'Search Routes',
// //                 icon: Icons.search,
// //                 color: C.lime,
// //                 height: 46,
// //                 onTap: () => setState(() {}),
// //               ),
// //               Padding(
// //                 padding: const EdgeInsets.only(top: 14, bottom: 6, left: 4),
// //                 child: Text(
// //                   'Route Results (${results.length})',
// //                   style: GoogleFonts.poppins(
// //                     color: ThemeColors.subtext(context),
// //                     fontSize: 12,
// //                   ),
// //                 ),
// //               ),
// //               for (final route in results)
// //                 Padding(
// //                   padding: const EdgeInsets.only(bottom: 12),
// //                   child: DarkCard(
// //                     radius: 22,
// //                     padding: const EdgeInsets.all(16),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         RouteHeading(from: route.from, to: route.to),
// //                         const SizedBox(height: 4),
// //                         Text(
// //                           'By ${route.ownerUsername} • ₱${route.totalFare.toStringAsFixed(2)} • ${route.summaryModes}',
// //                           style: GoogleFonts.poppins(
// //                             color: Colors.white70,
// //                             fontSize: 11,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 10),
// //                         Container(
// //                           padding: const EdgeInsets.symmetric(
// //                             horizontal: 14,
// //                             vertical: 8,
// //                           ),
// //                           decoration: BoxDecoration(
// //                             color: C.card2,
// //                             borderRadius: BorderRadius.circular(22),
// //                           ),
// //                           child: CommuterStats(
// //                             sharedCount: route.sharedCount,
// //                             approvedCount: route.likes,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 10),
// //                         Align(
// //                           alignment: Alignment.centerRight,
// //                           child: PillButton(
// //                             label: 'Full Route Details ➜',
// //                             color: C.cyan,
// //                             height: 30,
// //                             fontSize: 10,
// //                             onTap: () {
// //                               AppState.instance.recordHistory(route);
// //                               Navigator.of(context).push(
// //                                 MaterialPageRoute(
// //                                   builder: (_) =>
// //                                       RouteDetailsScreen(route: route),
// //                                 ),
// //                               );
// //                             },
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //             ],
// //           ),
// //         );
// //       },
// //     );
// //   }
// // }

// // class RouteDetailsScreen extends StatelessWidget {
// //   final CommuteRoute? route;
// //   final String from;
// //   final String to;

// //   const RouteDetailsScreen({
// //     super.key,
// //     this.route,
// //     this.from = 'FEU Manila',
// //     this.to = 'SM Fairview',
// //   });

// //   Widget _numbered(String n, Mode m) => Padding(
// //     padding: const EdgeInsets.only(right: 10),
// //     child: Column(
// //       children: [
// //         Text(
// //           n,
// //           style: GoogleFonts.poppins(
// //             color: Colors.white,
// //             fontSize: 10,
// //             fontWeight: FontWeight.w600,
// //           ),
// //         ),
// //         const SizedBox(height: 2),
// //         ModeTile(mode: m, size: 46, bg: C.lime, showLabel: false),
// //       ],
// //     ),
// //   );

// //   Widget _infoCard(IconData icon, String label, String value) => DarkCard(
// //     radius: 22,
// //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
// //     child: Row(
// //       children: [
// //         Icon(icon, color: Colors.white, size: 28),
// //         const SizedBox(width: 14),
// //         Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Text(
// //               label,
// //               style: GoogleFonts.poppins(color: Colors.white70, fontSize: 10),
// //             ),
// //             Text(
// //               value,
// //               style: GoogleFonts.poppins(
// //                 color: C.lime,
// //                 fontWeight: FontWeight.w800,
// //                 fontSize: 15,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ],
// //     ),
// //   );

// //   @override
// //   Widget build(BuildContext context) {
// //     final matching = AppState.instance.searchRoutes(from, to);
// //     final activeRoute =
// //         route ??
// //         (matching.isNotEmpty
// //             ? matching.first
// //             : AppState.instance.allRoutes.first);
// //     final points = activeRoute.routePoints.isNotEmpty
// //         ? activeRoute.routePoints
// //         : buildRoutePoints(activeRoute.from, activeRoute.to);

// //     return ListenableBuilder(
// //       listenable: AppState.instance,
// //       builder: (context, _) {
// //         final isSaved = AppState.instance.isRouteSaved(activeRoute.id);
// //         return MapSheetPage(
// //           sheetFraction: 0.64,
// //           showRoute: true,
// //           routePoints: points,
// //           sheet: ListView(
// //             padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
// //             children: [
// //               Row(
// //                 children: [
// //                   const Icon(Icons.location_on, color: C.pink, size: 22),
// //                   const SizedBox(width: 6),
// //                   Expanded(
// //                     child: RouteHeading(
// //                       from: activeRoute.from,
// //                       to: activeRoute.to,
// //                       color: ThemeColors.text(context),
// //                       size: 16,
// //                     ),
// //                   ),
// //                   IconButton(
// //                     padding: EdgeInsets.zero,
// //                     constraints: const BoxConstraints(),
// //                     tooltip: isSaved ? 'Saved' : 'Save Route',
// //                     onPressed: () {
// //                       AppState.instance.toggleSaveRoute(activeRoute);
// //                       ScaffoldMessenger.of(context).showSnackBar(
// //                         SnackBar(
// //                           content: Text(
// //                             AppState.instance.isRouteSaved(activeRoute.id)
// //                                 ? 'Route saved to Saved Routes!'
// //                                 : 'Removed from Saved Routes.',
// //                           ),
// //                           duration: const Duration(seconds: 2),
// //                         ),
// //                       );
// //                     },
// //                     icon: Icon(
// //                       isSaved ? Icons.bookmark : Icons.bookmark_border,
// //                       color: isSaved ? Colors.white : ThemeColors.text(context),
// //                       size: 24,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 10),
// //               DarkCard(
// //                 radius: 22,
// //                 padding: const EdgeInsets.fromLTRB(16, 10, 12, 12),
// //                 child: Row(
// //                   children: [
// //                     const Icon(
// //                       Icons.directions_bus,
// //                       color: Colors.white,
// //                       size: 30,
// //                     ),
// //                     const SizedBox(width: 14),
// //                     Expanded(
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Text(
// //                             'Transportation Modes',
// //                             style: GoogleFonts.poppins(
// //                               color: Colors.white70,
// //                               fontSize: 10,
// //                             ),
// //                           ),
// //                           const SizedBox(height: 4),
// //                           SingleChildScrollView(
// //                             scrollDirection: Axis.horizontal,
// //                             child: Row(
// //                               children: [
// //                                 for (
// //                                   var i = 0;
// //                                   i < activeRoute.rides.length;
// //                                   i++
// //                                 )
// //                                   _numbered(
// //                                     '${i + 1}',
// //                                     kModes[activeRoute.rides[i].modeIndex],
// //                                   ),
// //                               ],
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               const SizedBox(height: 8),
// //               _infoCard(
// //                 Icons.payments_outlined,
// //                 'Fare',
// //                 activeRoute.totalFare.toStringAsFixed(2),
// //               ),
// //               const SizedBox(height: 8),
// //               _infoCard(
// //                 Icons.schedule,
// //                 'Travel Time',
// //                 activeRoute.totalDurationLabel,
// //               ),
// //               const SizedBox(height: 8),
// //               DarkCard(
// //                 radius: 22,
// //                 padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
// //                 child: Row(
// //                   children: [
// //                     Expanded(
// //                       child: CommuterStats(
// //                         sharedCount: activeRoute.sharedCount,
// //                         approvedCount: activeRoute.likes,
// //                       ),
// //                     ),
// //                     GestureDetector(
// //                       onTap: () =>
// //                           AppState.instance.toggleLikeRoute(activeRoute),
// //                       child: CircleAvatar(
// //                         radius: 15,
// //                         backgroundColor: C.lime,
// //                         child: Icon(
// //                           activeRoute.liked
// //                               ? Icons.thumb_up_alt
// //                               : Icons.arrow_forward,
// //                           size: 16,
// //                           color: Colors.black,
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               const SizedBox(height: 12),
// //               Row(
// //                 children: [
// //                   Expanded(
// //                     child: PillButton(
// //                       label: 'Step-by-step guide',
// //                       color: C.cyan,
// //                       height: 36,
// //                       fontSize: 10.5,
// //                       onTap: () => Navigator.of(context).push(
// //                         MaterialPageRoute(
// //                           builder: (_) => StepGuideScreen(route: activeRoute),
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 8),
// //                   Expanded(
// //                     child: PillButton(
// //                       label: 'Start Travel',
// //                       color: C.pink,
// //                       textColor: Colors.white,
// //                       height: 36,
// //                       fontSize: 11,
// //                       onTap: () {
// //                         AppState.instance.recordHistory(activeRoute);
// //                         Navigator.of(context).push(
// //                           MaterialPageRoute(
// //                             builder: (_) => LiveMapScreen(
// //                               routePoints: points,
// //                               destination: points.last,
// //                               durationLabel: activeRoute.totalDurationLabel,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                   ),
// //                   const SizedBox(width: 8),
// //                   Expanded(
// //                     child: PillButton(
// //                       label: 'Share',
// //                       color: C.lime,
// //                       height: 36,
// //                       fontSize: 11,
// //                       onTap: () {
// //                         activeRoute.sharedCount++;
// //                         AppState.instance.notifyListeners();
// //                         ScaffoldMessenger.of(context).showSnackBar(
// //                           const SnackBar(
// //                             content: Text(
// //                               'Route shared! You can also attach it in Community comments.',
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ],
// //           ),
// //         );
// //       },
// //     );
// //   }
// // }

// // class StepGuideScreen extends StatelessWidget {
// //   final CommuteRoute? route;
// //   const StepGuideScreen({super.key, this.route});

// //   Widget _step(int n, String text, [String? highlight]) => Padding(
// //     padding: const EdgeInsets.only(bottom: 10),
// //     child: DarkCard(
// //       radius: 32,
// //       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
// //       color: const Color(0xFF353733),
// //       child: Row(
// //         children: [
// //           CircleAvatar(
// //             radius: 22,
// //             backgroundColor: C.lime,
// //             child: Text(
// //               '$n',
// //               style: GoogleFonts.poppins(
// //                 color: Colors.black,
// //                 fontWeight: FontWeight.w800,
// //                 fontSize: 18,
// //               ),
// //             ),
// //           ),
// //           const SizedBox(width: 14),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   text,
// //                   style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
// //                 ),
// //                 if (highlight != null && highlight.isNotEmpty)
// //                   Text(
// //                     highlight,
// //                     style: GoogleFonts.poppins(
// //                       color: C.lime,
// //                       fontSize: 11.5,
// //                       fontWeight: FontWeight.w700,
// //                     ),
// //                   ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     ),
// //   );

// //   @override
// //   Widget build(BuildContext context) {
// //     final activeRoute = route ?? AppState.instance.allRoutes.first;
// //     final uploadedPhotos = activeRoute.allPhotos;

// //     return MapSheetPage(
// //       sheetFraction: 0.88,
// //       showRoute: true,
// //       routePoints: activeRoute.routePoints,
// //       sheet: ListView(
// //         padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
// //         children: [
// //           Align(
// //             alignment: Alignment.centerLeft,
// //             child: IconButton(
// //               padding: EdgeInsets.zero,
// //               constraints: const BoxConstraints(),
// //               alignment: Alignment.centerLeft,
// //               icon: Icon(
// //                 Icons.arrow_back,
// //                 color: ThemeColors.text(context),
// //                 size: 24,
// //               ),
// //               onPressed: () => Navigator.of(context).pop(),
// //             ),
// //           ),
// //           const SizedBox(height: 6),
// //           RouteHeading(
// //             from: activeRoute.from,
// //             to: activeRoute.to,
// //             color: ThemeColors.text(context),
// //             size: 18,
// //           ),
// //           const SizedBox(height: 14),
// //           for (var i = 0; i < activeRoute.rides.length; i++) ...[
// //             _step(
// //               i + 1,
// //               activeRoute.rides[i].modeIndex == 5
// //                   ? 'From ${activeRoute.rides[i].startPoint}, walk going to ${activeRoute.rides[i].dropOffPoint}.'
// //                   : 'Ride a ${kModes[activeRoute.rides[i].modeIndex].label.toLowerCase()} with signboards:',
// //               activeRoute.rides[i].modeIndex == 5
// //                   ? null
// //                   : (activeRoute.rides[i].isTrain
// //                         ? '${activeRoute.rides[i].trainLine}: ${activeRoute.rides[i].stationFrom} ➜ ${activeRoute.rides[i].stationTo}'
// //                         : (activeRoute.rides[i].signboard != null &&
// //                                   activeRoute.rides[i].signboard!.isNotEmpty
// //                               ? activeRoute.rides[i].signboard
// //                               : 'To ${activeRoute.rides[i].dropOffPoint}')),
// //             ),
// //           ],
// //           _step(activeRoute.rides.length + 1, 'Drop off at ${activeRoute.to}.'),
// //           Padding(
// //             padding: const EdgeInsets.only(top: 6, bottom: 8, left: 4),
// //             child: Text(
// //               'Photos',
// //               style: GoogleFonts.poppins(
// //                 color: ThemeColors.text(context),
// //                 fontSize: 13,
// //                 fontWeight: FontWeight.w700,
// //               ),
// //             ),
// //           ),
// //           if (uploadedPhotos.isEmpty)
// //             DarkCard(
// //               radius: 16,
// //               padding: const EdgeInsets.all(14),
// //               child: Text(
// //                 'No commuter photos uploaded for this route yet.',
// //                 style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
// //               ),
// //             )
// //           else
// //             SizedBox(
// //               height: 92,
// //               child: ListView.separated(
// //                 scrollDirection: Axis.horizontal,
// //                 itemCount: uploadedPhotos.length,
// //                 separatorBuilder: (_, __) => const SizedBox(width: 8),
// //                 itemBuilder: (_, idx) => GestureDetector(
// //                   onTap: () => showDialog(
// //                     context: context,
// //                     builder: (_) => Dialog(
// //                       backgroundColor: C.bg,
// //                       child: ClipRRect(
// //                         borderRadius: BorderRadius.circular(16),
// //                         child: Image.memory(
// //                           uploadedPhotos[idx],
// //                           fit: BoxFit.contain,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   child: ClipRRect(
// //                     borderRadius: BorderRadius.circular(14),
// //                     child: Image.memory(
// //                       uploadedPhotos[idx],
// //                       width: 92,
// //                       height: 92,
// //                       fit: BoxFit.cover,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class LiveMapScreen extends StatefulWidget {
// //   final List<LatLng> routePoints;
// //   final LatLng destination;
// //   final String durationLabel;
// //   final String distanceLabel;
// //   final String etaLabel;

// //   const LiveMapScreen({
// //     super.key,
// //     this.routePoints = const [
// //       kFeuManila,
// //       LatLng(14.5794, 121.0359),
// //       kMarketMarket,
// //     ],
// //     this.destination = kMarketMarket,
// //     this.durationLabel = '1h 30m',
// //     this.distanceLabel = '22 km',
// //     this.etaLabel = '10:00 am',
// //   });

// //   @override
// //   State<LiveMapScreen> createState() => _LiveMapScreenState();
// // }

// // class _LiveMapScreenState extends State<LiveMapScreen> {
// //   final _liveMapController = LiveMapController();

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: Column(
// //         children: [
// //           const TopBar(),
// //           Expanded(
// //             child: LiveGpsMap(
// //               controller: _liveMapController,
// //               routePoints: widget.routePoints,
// //               destinationPin: widget.destination,
// //               autoFollow: true,
// //             ),
// //           ),
// //           Container(
// //             color: C.bg,
// //             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 GestureDetector(
// //                   onTap: () => Navigator.of(context).pop(),
// //                   child: const CircleAvatar(
// //                     backgroundColor: C.pink,
// //                     child: Icon(Icons.close, color: Colors.white),
// //                   ),
// //                 ),
// //                 Column(
// //                   children: [
// //                     Text(
// //                       widget.durationLabel,
// //                       style: GoogleFonts.poppins(
// //                         color: C.lime,
// //                         fontWeight: FontWeight.w800,
// //                         fontSize: 20,
// //                       ),
// //                     ),
// //                     Text(
// //                       '${widget.distanceLabel} • ${widget.etaLabel}',
// //                       style: GoogleFonts.poppins(
// //                         color: Colors.white70,
// //                         fontSize: 12,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 GestureDetector(
// //                   onTap: () => _liveMapController.recenter(),
// //                   child: const CircleAvatar(
// //                     backgroundColor: C.cyan,
// //                     child: Icon(Icons.my_location, color: Colors.black),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:latlong2/latlong.dart';

// import 'app_state.dart';
// import 'common.dart';
// import 'live_gps_map.dart';
// import 'map_widget.dart';
// import 'share_route.dart';

// class RouteBox extends StatelessWidget {
//   final TextEditingController from;
//   final TextEditingController to;
//   final VoidCallback? onUseLiveGpsFrom;
//   final VoidCallback? onPinFromMap;
//   final VoidCallback? onPinToMap;
//   final int activePinTarget;

//   const RouteBox({
//     super.key,
//     required this.from,
//     required this.to,
//     this.onUseLiveGpsFrom,
//     this.onPinFromMap,
//     this.onPinToMap,
//     this.activePinTarget = 0,
//   });

//   Widget _field(
//     TextEditingController c,
//     String hint,
//     bool bold, {
//     Widget? trailing,
//   }) => Row(
//     children: [
//       Expanded(
//         child: TextField(
//           controller: c,
//           style: GoogleFonts.poppins(
//             color: Colors.white,
//             fontSize: bold ? 14 : 13,
//             fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
//           ),
//           decoration: InputDecoration(
//             hintText: hint,
//             hintStyle: GoogleFonts.poppins(
//               color: bold ? Colors.white : Colors.white54,
//               fontSize: bold ? 14 : 13,
//               fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
//             ),
//             isDense: true,
//             border: InputBorder.none,
//             contentPadding: EdgeInsets.zero,
//           ),
//         ),
//       ),
//       if (trailing != null) trailing,
//     ],
//   );

//   @override
//   Widget build(BuildContext context) {
//     return DarkCard(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         children: [
//           const Column(
//             children: [
//               Icon(Icons.radio_button_unchecked, color: C.cyan, size: 18),
//               SizedBox(height: 8),
//               Icon(Icons.more_vert, size: 14, color: Colors.white70),
//               SizedBox(height: 8),
//               Icon(Icons.location_on, color: C.pink, size: 22),
//             ],
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               children: [
//                 _field(
//                   from,
//                   'Coming from?',
//                   false,
//                   trailing: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       if (onUseLiveGpsFrom != null)
//                         IconButton(
//                           tooltip: 'Use Current Live GPS',
//                           padding: EdgeInsets.zero,
//                           constraints: const BoxConstraints(),
//                           icon: const Icon(
//                             Icons.my_location,
//                             color: C.cyan,
//                             size: 18,
//                           ),
//                           onPressed: onUseLiveGpsFrom,
//                         ),
//                       if (onPinFromMap != null) ...[
//                         const SizedBox(width: 8),
//                         IconButton(
//                           tooltip: 'Pin Origin on Map',
//                           padding: EdgeInsets.zero,
//                           constraints: const BoxConstraints(),
//                           icon: Icon(
//                             Icons.push_pin,
//                             color: activePinTarget == 0
//                                 ? C.lime
//                                 : Colors.white54,
//                             size: 18,
//                           ),
//                           onPressed: onPinFromMap,
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//                 const Divider(color: Colors.white12, height: 16),
//                 _field(
//                   to,
//                   'Saan ka pupunta? (Going to?)',
//                   true,
//                   trailing: onPinToMap != null
//                       ? IconButton(
//                           tooltip: 'Pin Destination on Map',
//                           padding: EdgeInsets.zero,
//                           constraints: const BoxConstraints(),
//                           icon: Icon(
//                             Icons.push_pin,
//                             color: activePinTarget == 1
//                                 ? C.lime
//                                 : Colors.white54,
//                             size: 18,
//                           ),
//                           onPressed: onPinToMap,
//                         )
//                       : null,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   final _from = TextEditingController();
//   final _to = TextEditingController();
//   LatLng _pinnedLocation = kFeuManila;
//   int _pinTarget = 0;
//   bool _locating = false;

//   @override
//   void dispose() {
//     _from.dispose();
//     _to.dispose();
//     super.dispose();
//   }

//   Future<void> _detectCurrentGps() async {
//     if (_locating) return;
//     setState(() => _locating = true);

//     try {
//       var perm = await Geolocator.checkPermission();
//       if (perm == LocationPermission.denied) {
//         perm = await Geolocator.requestPermission();
//       }
//       final pos = await Geolocator.getCurrentPosition(
//         locationSettings: const LocationSettings(
//           accuracy: LocationAccuracy.medium,
//           timeLimit: Duration(seconds: 6),
//         ),
//       );
//       final latLng = LatLng(pos.latitude, pos.longitude);
//       if (!mounted) return;
//       setState(() {
//         _pinnedLocation = latLng;
//         _from.text = reverseGeocodeLabel(latLng);
//       });
//     } catch (_) {
//       if (!mounted) return;
//       setState(() {
//         _pinnedLocation = kFeuManila;
//         _from.text = reverseGeocodeLabel(kFeuManila);
//       });
//     } finally {
//       if (mounted) setState(() => _locating = false);
//     }
//   }

//   void _handleMapTap(LatLng latLng) {
//     setState(() {
//       _pinnedLocation = latLng;
//       final address = reverseGeocodeLabel(latLng);
//       if (_pinTarget == 0) {
//         _from.text = address;
//       } else {
//         _to.text = address;
//       }
//     });
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           _pinTarget == 0
//               ? 'Origin pinned! Tap push-pin on "Saan ka pupunta?" to pin destination.'
//               : 'Destination pinned!',
//         ),
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }

//   void _search() {
//     final f = _from.text.trim().isEmpty ? 'FEU Manila' : _from.text.trim();
//     final t = _to.text.trim().isEmpty ? 'SM Fairview' : _to.text.trim();
//     Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (_) => SearchResultsScreen(from: f, to: t),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ListenableBuilder(
//       listenable: AppState.instance,
//       builder: (context, _) {
//         final history = AppState.instance.commuteHistory;
//         return MapSheetPage(
//           sheetFraction: 0.66,
//           showPin: true,
//           pinCenter: _pinnedLocation,
//           onMapTap: _handleMapTap,
//           sheet: ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               Text(
//                 _pinTarget == 0
//                     ? 'Tip: Tap the map above to pin "Coming from" or tap GPS icon'
//                     : 'Tip: Tap the map above to pin "Saan ka pupunta?"',
//                 style: GoogleFonts.poppins(
//                   color: ThemeColors.isDark(context)
//                       ? C.cyan
//                       : const Color(0xFF007A82),
//                   fontSize: 10,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               RouteBox(
//                 from: _from,
//                 to: _to,
//                 activePinTarget: _pinTarget,
//                 onUseLiveGpsFrom: _detectCurrentGps,
//                 onPinFromMap: () => setState(() => _pinTarget = 0),
//                 onPinToMap: () => setState(() => _pinTarget = 1),
//               ),
//               const SizedBox(height: 12),
//               PillButton(
//                 label: _locating ? 'Detecting GPS...' : 'Search Routes',
//                 icon: Icons.search,
//                 color: C.lime,
//                 height: 46,
//                 onTap: _search,
//               ),
//               const SizedBox(height: 12),
//               if (history.isEmpty)
//                 DarkCard(
//                   radius: 24,
//                   padding: const EdgeInsets.symmetric(vertical: 28),
//                   child: Column(
//                     children: [
//                       const Icon(Icons.history, color: Colors.grey, size: 38),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Recent Trips',
//                         style: GoogleFonts.poppins(color: Colors.grey),
//                       ),
//                     ],
//                   ),
//                 )
//               else ...[
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 8, left: 4),
//                   child: Text(
//                     'Recent Trips & Saved Activity',
//                     style: GoogleFonts.poppins(
//                       color: ThemeColors.isDark(context)
//                           ? C.lime
//                           : const Color(0xFF2E5C00),
//                       fontWeight: FontWeight.w700,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//                 for (final route in history.take(3))
//                   Padding(
//                     padding: const EdgeInsets.only(bottom: 8),
//                     child: InkWell(
//                       borderRadius: BorderRadius.circular(18),
//                       onTap: () => Navigator.of(context).push(
//                         MaterialPageRoute(
//                           builder: (_) => RouteDetailsScreen(route: route),
//                         ),
//                       ),
//                       child: DarkCard(
//                         radius: 18,
//                         padding: const EdgeInsets.all(12),
//                         child: Row(
//                           children: [
//                             const Icon(Icons.history, color: C.cyan, size: 22),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: RouteHeading(
//                                 from: route.from,
//                                 to: route.to,
//                                 color: Colors.white,
//                                 size: 13,
//                               ),
//                             ),
//                             const Icon(Icons.chevron_right, color: C.lime),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

// class SearchResultsScreen extends StatefulWidget {
//   final String from;
//   final String to;
//   const SearchResultsScreen({super.key, required this.from, required this.to});

//   @override
//   State<SearchResultsScreen> createState() => _SearchResultsScreenState();
// }

// class _SearchResultsScreenState extends State<SearchResultsScreen> {
//   late final _from = TextEditingController(text: widget.from);
//   late final _to = TextEditingController(text: widget.to);

//   @override
//   void dispose() {
//     _from.dispose();
//     _to.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ListenableBuilder(
//       listenable: AppState.instance,
//       builder: (context, _) {
//         final results = AppState.instance.searchRoutes(_from.text, _to.text);
//         return MapSheetPage(
//           sheetFraction: 0.72,
//           showPin: true,
//           sheet: ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               RouteBox(from: _from, to: _to),
//               const SizedBox(height: 12),
//               PillButton(
//                 label: 'Search Routes',
//                 icon: Icons.search,
//                 color: C.lime,
//                 height: 46,
//                 onTap: () => setState(() {}),
//               ),
//               Padding(
//                 padding: const EdgeInsets.only(top: 14, bottom: 6, left: 4),
//                 child: Text(
//                   'Route Results (${results.length})',
//                   style: GoogleFonts.poppins(
//                     color: ThemeColors.subtext(context),
//                     fontSize: 12,
//                   ),
//                 ),
//               ),
//               for (final route in results)
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 12),
//                   child: DarkCard(
//                     radius: 22,
//                     padding: const EdgeInsets.all(16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         RouteHeading(from: route.from, to: route.to),
//                         const SizedBox(height: 4),
//                         Text(
//                           'By ${route.ownerUsername} • ₱${route.totalFare.toStringAsFixed(2)} • ${route.summaryModes}',
//                           style: GoogleFonts.poppins(
//                             color: Colors.white70,
//                             fontSize: 11,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 14,
//                             vertical: 8,
//                           ),
//                           decoration: BoxDecoration(
//                             color: C.card2,
//                             borderRadius: BorderRadius.circular(22),
//                           ),
//                           child: CommuterStats(
//                             sharedCount: route.sharedCount,
//                             approvedCount: route.likes,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         Align(
//                           alignment: Alignment.centerRight,
//                           child: PillButton(
//                             label: 'Full Route Details ➜',
//                             color: C.cyan,
//                             height: 30,
//                             fontSize: 10,
//                             onTap: () {
//                               try {
//                                 AppState.instance.recordHistory(route);
//                               } catch (_) {}
//                               Navigator.of(context).push(
//                                 MaterialPageRoute(
//                                   builder: (_) =>
//                                       RouteDetailsScreen(route: route),
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

// class RouteDetailsScreen extends StatelessWidget {
//   final CommuteRoute? route;
//   final String from;
//   final String to;

//   const RouteDetailsScreen({
//     super.key,
//     this.route,
//     this.from = 'FEU Manila',
//     this.to = 'SM Fairview',
//   });

//   Widget _numbered(String n, Mode m) => Padding(
//     padding: const EdgeInsets.only(right: 10),
//     child: Column(
//       children: [
//         Text(
//           n,
//           style: GoogleFonts.poppins(
//             color: Colors.white,
//             fontSize: 10,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         const SizedBox(height: 2),
//         ModeTile(mode: m, size: 46, bg: C.lime, showLabel: false),
//       ],
//     ),
//   );

//   Widget _infoCard(IconData icon, String label, String value) => DarkCard(
//     radius: 22,
//     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//     child: Row(
//       children: [
//         Icon(icon, color: Colors.white, size: 28),
//         const SizedBox(width: 14),
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               label,
//               style: GoogleFonts.poppins(color: Colors.white70, fontSize: 10),
//             ),
//             Text(
//               value,
//               style: GoogleFonts.poppins(
//                 color: C.lime,
//                 fontWeight: FontWeight.w800,
//                 fontSize: 15,
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );

//   @override
//   Widget build(BuildContext context) {
//     final matching = AppState.instance.searchRoutes(from, to);
//     final activeRoute =
//         route ??
//         (matching.isNotEmpty
//             ? matching.first
//             : AppState.instance.allRoutes.first);
//     final points = activeRoute.routePoints.isNotEmpty
//         ? activeRoute.routePoints
//         : buildRoutePoints(activeRoute.from, activeRoute.to);

//     return ListenableBuilder(
//       listenable: AppState.instance,
//       builder: (context, _) {
//         final isSaved = AppState.instance.isRouteSaved(activeRoute.id);
//         return MapSheetPage(
//           sheetFraction: 0.64,
//           showRoute: true,
//           routePoints: points,
//           sheet: ListView(
//             padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
//             children: [
//               Row(
//                 children: [
//                   const Icon(Icons.location_on, color: C.pink, size: 22),
//                   const SizedBox(width: 6),
//                   Expanded(
//                     child: RouteHeading(
//                       from: activeRoute.from,
//                       to: activeRoute.to,
//                       color: ThemeColors.text(context),
//                       size: 16,
//                     ),
//                   ),
//                   IconButton(
//                     padding: EdgeInsets.zero,
//                     constraints: const BoxConstraints(),
//                     tooltip: isSaved ? 'Saved' : 'Save Route',
//                     onPressed: () {
//                       AppState.instance.toggleSaveRoute(activeRoute);
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text(
//                             AppState.instance.isRouteSaved(activeRoute.id)
//                                 ? 'Route saved to Saved Routes!'
//                                 : 'Removed from Saved Routes.',
//                           ),
//                           duration: const Duration(seconds: 2),
//                         ),
//                       );
//                     },
//                     icon: Icon(
//                       isSaved ? Icons.bookmark : Icons.bookmark_border,
//                       color: isSaved ? Colors.white : ThemeColors.text(context),
//                       size: 24,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               DarkCard(
//                 radius: 22,
//                 padding: const EdgeInsets.fromLTRB(16, 10, 12, 12),
//                 child: Row(
//                   children: [
//                     const Icon(
//                       Icons.directions_bus,
//                       color: Colors.white,
//                       size: 30,
//                     ),
//                     const SizedBox(width: 14),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Transportation Modes',
//                             style: GoogleFonts.poppins(
//                               color: Colors.white70,
//                               fontSize: 10,
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           SingleChildScrollView(
//                             scrollDirection: Axis.horizontal,
//                             child: Row(
//                               children: [
//                                 for (
//                                   var i = 0;
//                                   i < activeRoute.rides.length;
//                                   i++
//                                 )
//                                   _numbered(
//                                     '${i + 1}',
//                                     kModes[activeRoute.rides[i].modeIndex],
//                                   ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 8),
//               _infoCard(
//                 Icons.payments_outlined,
//                 'Fare',
//                 activeRoute.totalFare.toStringAsFixed(2),
//               ),
//               const SizedBox(height: 8),
//               _infoCard(
//                 Icons.schedule,
//                 'Travel Time',
//                 activeRoute.totalDurationLabel,
//               ),
//               const SizedBox(height: 8),
//               DarkCard(
//                 radius: 22,
//                 padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: CommuterStats(
//                         sharedCount: activeRoute.sharedCount,
//                         approvedCount: activeRoute.likes,
//                       ),
//                     ),
//                     GestureDetector(
//                       onTap: () =>
//                           AppState.instance.toggleLikeRoute(activeRoute),
//                       child: CircleAvatar(
//                         radius: 15,
//                         backgroundColor: C.lime,
//                         child: Icon(
//                           activeRoute.liked
//                               ? Icons.thumb_up_alt
//                               : Icons.arrow_forward,
//                           size: 16,
//                           color: Colors.black,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Row(
//                 children: [
//                   Expanded(
//                     child: PillButton(
//                       label: 'Step-by-step guide',
//                       color: C.cyan,
//                       height: 36,
//                       fontSize: 10.5,
//                       onTap: () => Navigator.of(context).push(
//                         MaterialPageRoute(
//                           builder: (_) => StepGuideScreen(route: activeRoute),
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: PillButton(
//                       label: 'Start Travel',
//                       color: C.pink,
//                       textColor: Colors.white,
//                       height: 36,
//                       fontSize: 11,
//                       onTap: () {
//                         try {
//                           AppState.instance.recordHistory(activeRoute);
//                         } catch (_) {}
//                         Navigator.of(context).push(
//                           MaterialPageRoute(
//                             builder: (_) => LiveMapScreen(
//                               routePoints: points,
//                               destination: points.last,
//                               durationLabel: activeRoute.totalDurationLabel,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: PillButton(
//                       label: 'Share',
//                       color: C.lime,
//                       height: 36,
//                       fontSize: 11,
//                       onTap: () {
//                         activeRoute.sharedCount++;
//                         AppState.instance.notifyListeners();
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text(
//                               'Route shared! You can also attach it in Community comments.',
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

// class StepGuideScreen extends StatelessWidget {
//   final CommuteRoute? route;
//   const StepGuideScreen({super.key, this.route});

//   Widget _step(int n, String text, [String? highlight]) => Padding(
//     padding: const EdgeInsets.only(bottom: 10),
//     child: DarkCard(
//       radius: 32,
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//       color: const Color(0xFF353733),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 22,
//             backgroundColor: C.lime,
//             child: Text(
//               '$n',
//               style: GoogleFonts.poppins(
//                 color: Colors.black,
//                 fontWeight: FontWeight.w800,
//                 fontSize: 18,
//               ),
//             ),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   text,
//                   style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
//                 ),
//                 if (highlight != null && highlight.isNotEmpty)
//                   Text(
//                     highlight,
//                     style: GoogleFonts.poppins(
//                       color: C.lime,
//                       fontSize: 11.5,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   @override
//   Widget build(BuildContext context) {
//     final activeRoute = route ?? AppState.instance.allRoutes.first;
//     final uploadedPhotos = activeRoute.allPhotos;

//     return MapSheetPage(
//       sheetFraction: 0.88,
//       showRoute: true,
//       routePoints: activeRoute.routePoints,
//       sheet: ListView(
//         padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
//         children: [
//           Align(
//             alignment: Alignment.centerLeft,
//             child: IconButton(
//               padding: EdgeInsets.zero,
//               constraints: const BoxConstraints(),
//               alignment: Alignment.centerLeft,
//               icon: Icon(
//                 Icons.arrow_back,
//                 color: ThemeColors.text(context),
//                 size: 24,
//               ),
//               onPressed: () => Navigator.of(context).pop(),
//             ),
//           ),
//           const SizedBox(height: 6),
//           RouteHeading(
//             from: activeRoute.from,
//             to: activeRoute.to,
//             color: ThemeColors.text(context),
//             size: 18,
//           ),
//           const SizedBox(height: 14),
//           for (var i = 0; i < activeRoute.rides.length; i++) ...[
//             _step(
//               i + 1,
//               activeRoute.rides[i].modeIndex == 5
//                   ? 'From ${activeRoute.rides[i].startPoint}, walk going to ${activeRoute.rides[i].dropOffPoint}.'
//                   : 'Ride a ${kModes[activeRoute.rides[i].modeIndex].label.toLowerCase()} with signboards:',
//               activeRoute.rides[i].modeIndex == 5
//                   ? null
//                   : (activeRoute.rides[i].isTrain
//                         ? '${activeRoute.rides[i].trainLine}: ${activeRoute.rides[i].stationFrom} ➜ ${activeRoute.rides[i].stationTo}'
//                         : (activeRoute.rides[i].signboard != null &&
//                                   activeRoute.rides[i].signboard!.isNotEmpty
//                               ? activeRoute.rides[i].signboard
//                               : 'To ${activeRoute.rides[i].dropOffPoint}')),
//             ),
//           ],
//           _step(activeRoute.rides.length + 1, 'Drop off at ${activeRoute.to}.'),
//           Padding(
//             padding: const EdgeInsets.only(top: 6, bottom: 8, left: 4),
//             child: Text(
//               'Photos',
//               style: GoogleFonts.poppins(
//                 color: ThemeColors.text(context),
//                 fontSize: 13,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//           if (uploadedPhotos.isEmpty)
//             DarkCard(
//               radius: 16,
//               padding: const EdgeInsets.all(14),
//               child: Text(
//                 'No commuter photos uploaded for this route yet.',
//                 style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
//               ),
//             )
//           else
//             SizedBox(
//               height: 92,
//               child: ListView.separated(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: uploadedPhotos.length,
//                 separatorBuilder: (_, __) => const SizedBox(width: 8),
//                 itemBuilder: (_, idx) => GestureDetector(
//                   onTap: () => showDialog(
//                     context: context,
//                     builder: (_) => Dialog(
//                       backgroundColor: C.bg,
//                       child: ClipRRect(
//                         borderRadius: BorderRadius.circular(16),
//                         child: Image.memory(
//                           uploadedPhotos[idx],
//                           fit: BoxFit.contain,
//                         ),
//                       ),
//                     ),
//                   ),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(14),
//                     child: Image.memory(
//                       uploadedPhotos[idx],
//                       width: 92,
//                       height: 92,
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// class LiveMapScreen extends StatefulWidget {
//   final List<LatLng> routePoints;
//   final LatLng destination;
//   final String durationLabel;
//   final String distanceLabel;
//   final String etaLabel;

//   const LiveMapScreen({
//     super.key,
//     this.routePoints = const [
//       kFeuManila,
//       LatLng(14.5794, 121.0359),
//       kMarketMarket,
//     ],
//     this.destination = kMarketMarket,
//     this.durationLabel = '1h 30m',
//     this.distanceLabel = '22 km',
//     this.etaLabel = '10:00 am',
//   });

//   @override
//   State<LiveMapScreen> createState() => _LiveMapScreenState();
// }

// class _LiveMapScreenState extends State<LiveMapScreen> {
//   final _liveMapController = LiveMapController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         children: [
//           const TopBar(),
//           Expanded(
//             child: LiveGpsMap(
//               controller: _liveMapController,
//               routePoints: widget.routePoints,
//               destinationPin: widget.destination,
//               autoFollow: true,
//             ),
//           ),
//           Container(
//             color: C.bg,
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 GestureDetector(
//                   onTap: () => Navigator.of(context).pop(),
//                   child: const CircleAvatar(
//                     backgroundColor: C.pink,
//                     child: Icon(Icons.close, color: Colors.white),
//                   ),
//                 ),
//                 Column(
//                   children: [
//                     Text(
//                       widget.durationLabel,
//                       style: GoogleFonts.poppins(
//                         color: C.lime,
//                         fontWeight: FontWeight.w800,
//                         fontSize: 20,
//                       ),
//                     ),
//                     Text(
//                       '${widget.distanceLabel} • ${widget.etaLabel}',
//                       style: GoogleFonts.poppins(
//                         color: Colors.white70,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//                 GestureDetector(
//                   onTap: () => _liveMapController.recenter(),
//                   child: const CircleAvatar(
//                     backgroundColor: C.cyan,
//                     child: Icon(Icons.my_location, color: Colors.black),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import 'app_state.dart';
import 'common.dart';
import 'live_gps_map.dart';
import 'map_widget.dart';
import 'share_route.dart';

List<LatLng> _resolvePointToPointPoints(CommuteRoute route) {
  if (route.routePoints.length >= 2) {
    return route.routePoints;
  }

  final fallback = buildRoutePoints(route.from, route.to);
  final start = fallback.isNotEmpty ? fallback.first : kFeuManila;
  final end = fallback.length > 1 ? fallback.last : kMarketMarket;

  final waypoints = <String>[route.from];
  for (final r in route.rides) {
    if (r.isTrain) {
      if (r.stationFrom != null && r.stationFrom!.trim().isNotEmpty) {
        waypoints.add(r.stationFrom!.trim());
      }
      if (r.stationTo != null && r.stationTo!.trim().isNotEmpty) {
        waypoints.add(r.stationTo!.trim());
      }
    } else {
      if (r.startPoint.trim().isNotEmpty) {
        waypoints.add(r.startPoint.trim());
      }
      if (r.dropOffPoint.trim().isNotEmpty) {
        waypoints.add(r.dropOffPoint.trim());
      }
    }
  }
  waypoints.add(route.to);

  final points = <LatLng>[];
  for (var i = 0; i < waypoints.length; i++) {
    LatLng p;
    if (i == 0) {
      p = start;
    } else if (i == waypoints.length - 1) {
      p = end;
    } else {
      final matched = buildRoutePoints(waypoints[i], waypoints[i]);
      if (matched.isNotEmpty &&
          (matched.first.latitude != start.latitude ||
              matched.first.longitude != start.longitude)) {
        p = matched.first;
      } else {
        final t = i / (waypoints.length - 1);
        p = LatLng(
          start.latitude + (end.latitude - start.latitude) * t,
          start.longitude + (end.longitude - start.longitude) * t,
        );
      }
    }
    if (points.isEmpty ||
        points.last.latitude != p.latitude ||
        points.last.longitude != p.longitude) {
      points.add(p);
    }
  }

  return points.length >= 2 ? points : [start, end];
}

double _computePathDistanceKm(List<LatLng> points) {
  if (points.length < 2) return 0.5;
  const dist = Distance();
  var totalKm = 0.0;
  for (var i = 0; i < points.length - 1; i++) {
    totalKm += dist.as(LengthUnit.Kilometer, points[i], points[i + 1]);
  }
  return totalKm > 0 ? totalKm : 0.5;
}

Duration _parseTotalDuration(String label) {
  final clean = label.trim().toLowerCase();
  var hours = 0;
  var minutes = 0;
  var seconds = 0;

  final hrMatch = RegExp(r'(\d+)\s*h').firstMatch(clean);
  final minMatch = RegExp(r'(\d+)\s*m').firstMatch(clean);
  final secMatch = RegExp(r'(\d+)\s*s').firstMatch(clean);

  if (hrMatch != null || minMatch != null || secMatch != null) {
    hours = int.tryParse(hrMatch?.group(1) ?? '0') ?? 0;
    minutes = int.tryParse(minMatch?.group(1) ?? '0') ?? 0;
    seconds = int.tryParse(secMatch?.group(1) ?? '0') ?? 0;
    final total = Duration(hours: hours, minutes: minutes, seconds: seconds);
    if (total > Duration.zero) return total;
  }

  final parts = clean.split(':').map(int.tryParse).toList();
  if (parts.length == 3 && !parts.any((e) => e == null)) {
    return Duration(hours: parts[0]!, minutes: parts[1]!, seconds: parts[2]!);
  }
  if (parts.length == 2 && !parts.any((e) => e == null)) {
    return Duration(minutes: parts[0]!, seconds: parts[1]!);
  }

  return const Duration(minutes: 25);
}

String _formatCountdown(Duration d) {
  final safe = d.isNegative ? Duration.zero : d;
  final h = safe.inHours;
  final m = safe.inMinutes.remainder(60);
  final s = safe.inSeconds.remainder(60);
  if (h > 0) {
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }
  if (m > 0) {
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }
  return '${s}s';
}

String _formatRealClockTime(DateTime dt) {
  final hour24 = dt.hour;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = hour24 >= 12 ? 'pm' : 'am';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  return '$hour12:$minute $period';
}

class RouteBox extends StatelessWidget {
  final TextEditingController from;
  final TextEditingController to;
  final VoidCallback? onUseLiveGpsFrom;
  final VoidCallback? onPinFromMap;
  final VoidCallback? onPinToMap;
  final int activePinTarget;

  const RouteBox({
    super.key,
    required this.from,
    required this.to,
    this.onUseLiveGpsFrom,
    this.onPinFromMap,
    this.onPinToMap,
    this.activePinTarget = 0,
  });

  Widget _field(
    TextEditingController c,
    String hint,
    bool bold, {
    Widget? trailing,
  }) => Row(
    children: [
      Expanded(
        child: TextField(
          controller: c,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: bold ? 14 : 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              color: bold ? Colors.white : Colors.white54,
              fontSize: bold ? 14 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            ),
            isDense: true,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
      if (trailing != null) trailing,
    ],
  );

  @override
  Widget build(BuildContext context) {
    return DarkCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Column(
            children: [
              Icon(Icons.radio_button_unchecked, color: C.cyan, size: 18),
              SizedBox(height: 8),
              Icon(Icons.more_vert, size: 14, color: Colors.white70),
              SizedBox(height: 8),
              Icon(Icons.location_on, color: C.pink, size: 22),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                _field(
                  from,
                  'Coming from?',
                  false,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onUseLiveGpsFrom != null)
                        IconButton(
                          tooltip: 'Use Current Live GPS',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.my_location,
                            color: C.cyan,
                            size: 18,
                          ),
                          onPressed: onUseLiveGpsFrom,
                        ),
                      if (onPinFromMap != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Pin Origin on Map',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(
                            Icons.push_pin,
                            color: activePinTarget == 0
                                ? C.lime
                                : Colors.white54,
                            size: 18,
                          ),
                          onPressed: onPinFromMap,
                        ),
                      ],
                    ],
                  ),
                ),
                const Divider(color: Colors.white12, height: 16),
                _field(
                  to,
                  'Saan ka pupunta? (Going to?)',
                  true,
                  trailing: onPinToMap != null
                      ? IconButton(
                          tooltip: 'Pin Destination on Map',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(
                            Icons.push_pin,
                            color: activePinTarget == 1
                                ? C.lime
                                : Colors.white54,
                            size: 18,
                          ),
                          onPressed: onPinToMap,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _from = TextEditingController();
  final _to = TextEditingController();
  LatLng _pinnedLocation = kFeuManila;
  int _pinTarget = 0;
  bool _locating = false;

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  Future<void> _detectCurrentGps() async {
    if (_locating) return;
    setState(() => _locating = true);

    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
      final latLng = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _pinnedLocation = latLng;
        _from.text = reverseGeocodeLabel(latLng);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pinnedLocation = kFeuManila;
        _from.text = reverseGeocodeLabel(kFeuManila);
      });
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _handleMapTap(LatLng latLng) {
    setState(() {
      _pinnedLocation = latLng;
      final address = reverseGeocodeLabel(latLng);
      if (_pinTarget == 0) {
        _from.text = address;
      } else {
        _to.text = address;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _pinTarget == 0
              ? 'Origin pinned! Tap push-pin on "Saan ka pupunta?" to pin destination.'
              : 'Destination pinned!',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _search() {
    final f = _from.text.trim().isEmpty ? 'FEU Manila' : _from.text.trim();
    final t = _to.text.trim().isEmpty ? 'SM Fairview' : _to.text.trim();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SearchResultsScreen(from: f, to: t),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final history = AppState.instance.commuteHistory;
        return MapSheetPage(
          sheetFraction: 0.66,
          showPin: true,
          pinCenter: _pinnedLocation,
          onMapTap: _handleMapTap,
          sheet: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                _pinTarget == 0
                    ? 'Tip: Tap the map above to pin "Coming from" or tap GPS icon'
                    : 'Tip: Tap the map above to pin "Saan ka pupunta?"',
                style: GoogleFonts.poppins(
                  color: ThemeColors.isDark(context)
                      ? C.cyan
                      : const Color(0xFF007A82),
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 8),
              RouteBox(
                from: _from,
                to: _to,
                activePinTarget: _pinTarget,
                onUseLiveGpsFrom: _detectCurrentGps,
                onPinFromMap: () => setState(() => _pinTarget = 0),
                onPinToMap: () => setState(() => _pinTarget = 1),
              ),
              const SizedBox(height: 12),
              PillButton(
                label: _locating ? 'Detecting GPS...' : 'Search Routes',
                icon: Icons.search,
                color: C.lime,
                height: 46,
                onTap: _search,
              ),
              const SizedBox(height: 12),
              if (history.isEmpty)
                DarkCard(
                  radius: 24,
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      const Icon(Icons.history, color: Colors.grey, size: 38),
                      const SizedBox(height: 6),
                      Text(
                        'Recent Trips',
                        style: GoogleFonts.poppins(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, left: 4),
                  child: Text(
                    'Recent Trips & Saved Activity',
                    style: GoogleFonts.poppins(
                      color: ThemeColors.isDark(context)
                          ? C.lime
                          : const Color(0xFF2E5C00),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                for (final route in history.take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RouteDetailsScreen(route: route),
                        ),
                      ),
                      child: DarkCard(
                        radius: 18,
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const Icon(Icons.history, color: C.cyan, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: RouteHeading(
                                from: route.from,
                                to: route.to,
                                color: Colors.white,
                                size: 13,
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: C.lime),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class SearchResultsScreen extends StatefulWidget {
  final String from;
  final String to;
  const SearchResultsScreen({super.key, required this.from, required this.to});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late final _from = TextEditingController(text: widget.from);
  late final _to = TextEditingController(text: widget.to);

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final results = AppState.instance.searchRoutes(_from.text, _to.text);
        final topPoints = results.isNotEmpty
            ? _resolvePointToPointPoints(results.first)
            : buildRoutePoints(_from.text, _to.text);

        return MapSheetPage(
          sheetFraction: 0.72,
          showPin: topPoints.length < 2,
          showRoute: topPoints.length >= 2,
          pinCenter: topPoints.isNotEmpty ? topPoints.first : kFeuManila,
          routePoints: topPoints.length >= 2 ? topPoints : null,
          sheet: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              RouteBox(from: _from, to: _to),
              const SizedBox(height: 12),
              PillButton(
                label: 'Search Routes',
                icon: Icons.search,
                color: C.lime,
                height: 46,
                onTap: () => setState(() {}),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 6, left: 4),
                child: Text(
                  'Route Results (${results.length})',
                  style: GoogleFonts.poppins(
                    color: ThemeColors.subtext(context),
                    fontSize: 12,
                  ),
                ),
              ),
              for (final route in results)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DarkCard(
                    radius: 22,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RouteHeading(from: route.from, to: route.to),
                        const SizedBox(height: 4),
                        Text(
                          'By ${route.ownerUsername} • ₱${route.totalFare.toStringAsFixed(2)} • ${route.summaryModes}',
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: C.card2,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: CommuterStats(
                            sharedCount: route.sharedCount,
                            approvedCount: route.likes,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: PillButton(
                            label: 'Full Route Details ➜',
                            color: C.cyan,
                            height: 30,
                            fontSize: 10,
                            onTap: () {
                              try {
                                AppState.instance.recordHistory(route);
                              } catch (_) {}
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RouteDetailsScreen(route: route),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class RouteDetailsScreen extends StatelessWidget {
  final CommuteRoute? route;
  final String from;
  final String to;

  const RouteDetailsScreen({
    super.key,
    this.route,
    this.from = 'FEU Manila',
    this.to = 'SM Fairview',
  });

  Widget _numbered(String n, Mode m) => Padding(
    padding: const EdgeInsets.only(right: 10),
    child: Column(
      children: [
        Text(
          n,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        ModeTile(mode: m, size: 46, bg: C.lime, showLabel: false),
      ],
    ),
  );

  Widget _infoCard(IconData icon, String label, String value) => DarkCard(
    radius: 22,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 10),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                color: C.lime,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final matching = AppState.instance.searchRoutes(from, to);
    final activeRoute =
        route ??
        (matching.isNotEmpty
            ? matching.first
            : AppState.instance.allRoutes.first);
    final points = _resolvePointToPointPoints(activeRoute);
    final totalKm = _computePathDistanceKm(points);

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final isSaved = AppState.instance.isRouteSaved(activeRoute.id);
        return MapSheetPage(
          sheetFraction: 0.64,
          showRoute: true,
          routePoints: points,
          sheet: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, color: C.pink, size: 22),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RouteHeading(
                      from: activeRoute.from,
                      to: activeRoute.to,
                      color: ThemeColors.text(context),
                      size: 16,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: isSaved ? 'Saved' : 'Save Route',
                    onPressed: () {
                      AppState.instance.toggleSaveRoute(activeRoute);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppState.instance.isRouteSaved(activeRoute.id)
                                ? 'Route saved to Saved Routes!'
                                : 'Removed from Saved Routes.',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: isSaved ? Colors.white : ThemeColors.text(context),
                      size: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DarkCard(
                radius: 22,
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.directions_bus,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Transportation Modes',
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (
                                  var i = 0;
                                  i < activeRoute.rides.length;
                                  i++
                                )
                                  _numbered(
                                    '${i + 1}',
                                    kModes[activeRoute.rides[i].modeIndex],
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _infoCard(
                Icons.payments_outlined,
                'Fare',
                activeRoute.totalFare.toStringAsFixed(2),
              ),
              const SizedBox(height: 8),
              _infoCard(
                Icons.schedule,
                'Travel Time',
                activeRoute.totalDurationLabel,
              ),
              const SizedBox(height: 8),
              DarkCard(
                radius: 22,
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: CommuterStats(
                        sharedCount: activeRoute.sharedCount,
                        approvedCount: activeRoute.likes,
                      ),
                    ),
                    GestureDetector(
                      onTap: () =>
                          AppState.instance.toggleLikeRoute(activeRoute),
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: C.lime,
                        child: Icon(
                          activeRoute.liked
                              ? Icons.thumb_up_alt
                              : Icons.arrow_forward,
                          size: 16,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: PillButton(
                      label: 'Step-by-step guide',
                      color: C.cyan,
                      height: 36,
                      fontSize: 10.5,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => StepGuideScreen(route: activeRoute),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PillButton(
                      label: 'Start Travel',
                      color: C.pink,
                      textColor: Colors.white,
                      height: 36,
                      fontSize: 11,
                      onTap: () {
                        try {
                          AppState.instance.recordHistory(activeRoute);
                        } catch (_) {}
                        final now = DateTime.now();
                        final estDuration = _parseTotalDuration(
                          activeRoute.totalDurationLabel,
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => LiveMapScreen(
                              routePoints: points,
                              destination: points.last,
                              durationLabel: activeRoute.totalDurationLabel,
                              distanceLabel: '${totalKm.toStringAsFixed(1)} km',
                              etaLabel: _formatRealClockTime(
                                now.add(estDuration),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PillButton(
                      label: 'Share',
                      color: C.lime,
                      height: 36,
                      fontSize: 11,
                      onTap: () {
                        activeRoute.sharedCount++;
                        AppState.instance.notifyListeners();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Route shared! You can also attach it in Community comments.',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class StepGuideScreen extends StatelessWidget {
  final CommuteRoute? route;
  const StepGuideScreen({super.key, this.route});

  Widget _step(int n, String text, [String? highlight]) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DarkCard(
      radius: 32,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      color: const Color(0xFF353733),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: C.lime,
            child: Text(
              '$n',
              style: GoogleFonts.poppins(
                color: Colors.black,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                ),
                if (highlight != null && highlight.isNotEmpty)
                  Text(
                    highlight,
                    style: GoogleFonts.poppins(
                      color: C.lime,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final activeRoute = route ?? AppState.instance.allRoutes.first;
    final uploadedPhotos = activeRoute.allPhotos;
    final points = _resolvePointToPointPoints(activeRoute);

    return MapSheetPage(
      sheetFraction: 0.88,
      showRoute: true,
      routePoints: points,
      sheet: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              alignment: Alignment.centerLeft,
              icon: Icon(
                Icons.arrow_back,
                color: ThemeColors.text(context),
                size: 24,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(height: 6),
          RouteHeading(
            from: activeRoute.from,
            to: activeRoute.to,
            color: ThemeColors.text(context),
            size: 18,
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < activeRoute.rides.length; i++) ...[
            _step(
              i + 1,
              activeRoute.rides[i].modeIndex == 5
                  ? 'From ${activeRoute.rides[i].startPoint}, walk going to ${activeRoute.rides[i].dropOffPoint}.'
                  : 'Ride a ${kModes[activeRoute.rides[i].modeIndex].label.toLowerCase()} with signboards:',
              activeRoute.rides[i].modeIndex == 5
                  ? null
                  : (activeRoute.rides[i].isTrain
                        ? '${activeRoute.rides[i].trainLine}: ${activeRoute.rides[i].stationFrom} ➜ ${activeRoute.rides[i].stationTo}'
                        : (activeRoute.rides[i].signboard != null &&
                                  activeRoute.rides[i].signboard!.isNotEmpty
                              ? activeRoute.rides[i].signboard
                              : 'To ${activeRoute.rides[i].dropOffPoint}')),
            ),
          ],
          _step(activeRoute.rides.length + 1, 'Drop off at ${activeRoute.to}.'),
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8, left: 4),
            child: Text(
              'Photos',
              style: GoogleFonts.poppins(
                color: ThemeColors.text(context),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (uploadedPhotos.isEmpty)
            DarkCard(
              radius: 16,
              padding: const EdgeInsets.all(14),
              child: Text(
                'No commuter photos uploaded for this route yet.',
                style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
              ),
            )
          else
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: uploadedPhotos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) => GestureDetector(
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      backgroundColor: C.bg,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.memory(
                          uploadedPhotos[idx],
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(
                      uploadedPhotos[idx],
                      width: 92,
                      height: 92,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LiveMapScreen extends StatefulWidget {
  final List<LatLng> routePoints;
  final LatLng destination;
  final String durationLabel;
  final String distanceLabel;
  final String etaLabel;

  const LiveMapScreen({
    super.key,
    this.routePoints = const [
      kFeuManila,
      LatLng(14.5794, 121.0359),
      kMarketMarket,
    ],
    this.destination = kMarketMarket,
    this.durationLabel = '1h 30m',
    this.distanceLabel = '22 km',
    this.etaLabel = '10:00 am',
  });

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  final _liveMapController = LiveMapController();
  late final DateTime _tripStart;
  late final Duration _initialDuration;
  late final double _totalDistanceKm;
  StreamSubscription<Position>? _positionSub;
  Timer? _ticker;
  double _traveledKm = 0.0;
  LatLng? _lastPos;

  @override
  void initState() {
    super.initState();
    _tripStart = DateTime.now();
    _initialDuration = _parseTotalDuration(widget.durationLabel);
    _totalDistanceKm = _computePathDistanceKm(widget.routePoints);
    _startClockTicker();
    _startGpsTracking();
  }

  void _startClockTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  Future<void> _startGpsTracking() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return;
      }

      const dist = Distance();
      _positionSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 10,
            ),
          ).listen((pos) {
            final current = LatLng(pos.latitude, pos.longitude);
            if (_lastPos != null) {
              final deltaKm = dist.as(LengthUnit.Kilometer, _lastPos!, current);
              if (deltaKm > 0.005 && deltaKm < 5.0) {
                _traveledKm = (_traveledKm + deltaKm).clamp(
                  0.0,
                  _totalDistanceKm,
                );
              }
            }
            _lastPos = current;
            if (mounted) setState(() {});
          });
    } catch (_) {}
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _positionSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final elapsed = now.difference(_tripStart);
    final remainingDuration = _initialDuration - elapsed;
    final safeRemaining = remainingDuration.isNegative
        ? Duration.zero
        : remainingDuration;

    final progressByTime = _initialDuration.inSeconds > 0
        ? (elapsed.inSeconds / _initialDuration.inSeconds).clamp(0.0, 1.0)
        : 0.0;
    final effectiveTraveledKm = _traveledKm > 0.0
        ? _traveledKm
        : (_totalDistanceKm * progressByTime);
    final remainingKm = (_totalDistanceKm - effectiveTraveledKm).clamp(
      0.0,
      _totalDistanceKm,
    );

    final liveDurationText = _formatCountdown(safeRemaining);
    final liveDistanceText = '${remainingKm.toStringAsFixed(1)} km left';
    final liveEtaText = _formatRealClockTime(now.add(safeRemaining));

    return Scaffold(
      body: Column(
        children: [
          const TopBar(),
          Expanded(
            child: LiveGpsMap(
              controller: _liveMapController,
              routePoints: widget.routePoints,
              destinationPin: widget.destination,
              autoFollow: true,
            ),
          ),
          Container(
            color: C.bg,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const CircleAvatar(
                    backgroundColor: C.pink,
                    child: Icon(Icons.close, color: Colors.white),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      liveDurationText,
                      style: GoogleFonts.poppins(
                        color: C.lime,
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                      ),
                    ),
                    Text(
                      '$liveDistanceText • ETA $liveEtaText',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => _liveMapController.recenter(),
                  child: const CircleAvatar(
                    backgroundColor: C.cyan,
                    child: Icon(Icons.my_location, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
