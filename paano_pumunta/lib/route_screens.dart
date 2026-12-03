import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import 'app_state.dart';
import 'common.dart';
import 'live_gps_map.dart';
import 'map_widget.dart';
import 'share_route.dart';

/// Two-field "Coming from? / Going to?" box with Live GPS & Map Pin buttons.
class RouteBox extends StatelessWidget {
  final TextEditingController from;
  final TextEditingController to;
  final VoidCallback? onUseLiveGpsFrom;
  final VoidCallback? onPinFromMap;
  final VoidCallback? onPinToMap;
  final int activePinTarget; // 0 = from, 1 = to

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

/// Slide 4 - Home tab
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _from = TextEditingController();
  final _to = TextEditingController();
  LatLng _pinnedLocation = kFeuManila;
  int _pinTarget = 0; // 0 = Coming from, 1 = Going to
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
                style: GoogleFonts.poppins(color: C.cyan, fontSize: 10),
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
                      color: C.lime,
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

/// Slide 4 - Search Results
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
        return MapSheetPage(
          sheetFraction: 0.72,
          showPin: true,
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
                    color: Colors.white54,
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
                              AppState.instance.recordHistory(route);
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

/// Slide 5 - Full Route Details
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
    padding: const EdgeInsets.only(right: 8),
    child: Column(
      children: [
        Text(n, style: GoogleFonts.poppins(color: Colors.white, fontSize: 10)),
        ModeTile(mode: m, size: 44, bg: C.lime, showLabel: false),
      ],
    ),
  );

  Widget _infoCard(IconData icon, String label, String value) => DarkCard(
    radius: 22,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    child: Row(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(width: 12),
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
    final activeRoute = route ?? AppState.instance.searchRoutes(from, to).first;
    final points = activeRoute.routePoints.isNotEmpty
        ? activeRoute.routePoints
        : buildRoutePoints(activeRoute.from, activeRoute.to);

    return MapSheetPage(
      sheetFraction: 0.76,
      showRoute: true,
      routePoints: points,
      sheet: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final isSaved = AppState.instance.isRouteSaved(activeRoute.id);
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.location_on, color: C.pink),
                    const SizedBox(width: 6),
                    Expanded(
                      child: RouteHeading(
                        from: activeRoute.from,
                        to: activeRoute.to,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    IconButton(
                      tooltip: isSaved ? 'Saved' : 'Save Route',
                      onPressed: () {
                        AppState.instance.toggleSaveRoute(activeRoute);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppState.instance.isRouteSaved(activeRoute.id)
                                  ? 'Route saved to Saved Routes & Commute History!'
                                  : 'Removed from Saved Routes.',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: Icon(
                        isSaved ? Icons.bookmark : Icons.bookmark_border,
                        color: isSaved ? C.lime : Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DarkCard(
                  radius: 22,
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
                  'Total Fare',
                  '₱${activeRoute.totalFare.toStringAsFixed(2)}',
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
                  padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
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
                          radius: 16,
                          backgroundColor: activeRoute.liked ? C.lime : C.card2,
                          child: Icon(
                            Icons.thumb_up_alt,
                            size: 16,
                            color: activeRoute.liked ? Colors.black : C.cyan,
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
                        fontSize: 11,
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
                        fontSize: 11,
                        onTap: () {
                          AppState.instance.recordHistory(activeRoute);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LiveMapScreen(
                                routePoints: points,
                                destination: points.last,
                                durationLabel: activeRoute.totalDurationLabel,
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
      ),
    );
  }
}

/// Slide 5 - Step by step guide (Displays steps & user-uploaded photos)
class StepGuideScreen extends StatelessWidget {
  final CommuteRoute? route;
  const StepGuideScreen({super.key, this.route});

  Widget _step(int n, String text, [String? highlight]) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DarkCard(
      radius: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
                fontSize: 20,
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
                      fontSize: 11,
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

    return MapSheetPage(
      sheetFraction: 0.82,
      showRoute: true,
      routePoints: activeRoute.routePoints,
      sheet: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          RouteHeading(from: activeRoute.from, to: activeRoute.to, size: 18),
          const SizedBox(height: 14),
          for (var i = 0; i < activeRoute.rides.length; i++) ...[
            _step(
              i + 1,
              'From ${activeRoute.rides[i].startPoint}, take ${kModes[activeRoute.rides[i].modeIndex].label} to ${activeRoute.rides[i].dropOffPoint}.',
              activeRoute.rides[i].isTrain
                  ? '${activeRoute.rides[i].trainLine}: ${activeRoute.rides[i].stationFrom} ➜ ${activeRoute.rides[i].stationTo} (₱${activeRoute.rides[i].fare.toStringAsFixed(2)})'
                  : (activeRoute.rides[i].signboard != null &&
                            activeRoute.rides[i].signboard!.isNotEmpty
                        ? 'Signboard: ${activeRoute.rides[i].signboard} • ₱${activeRoute.rides[i].fare.toStringAsFixed(2)}'
                        : 'Fare: ₱${activeRoute.rides[i].fare.toStringAsFixed(2)}'),
            ),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8, left: 4),
            child: Text(
              'Uploaded Commuter Photos (${uploadedPhotos.length})',
              style: GoogleFonts.poppins(
                color: C.lime,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (uploadedPhotos.isEmpty)
            DarkCard(
              radius: 16,
              padding: const EdgeInsets.all(16),
              child: Text(
                'No photos attached to this route yet.',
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

/// Slide 5 - Live Map (Responsive, non-freezing navigation)
class LiveMapScreen extends StatefulWidget {
  final List<LatLng> routePoints;
  final LatLng destination;
  final String durationLabel;

  const LiveMapScreen({
    super.key,
    this.routePoints = const [
      kFeuManila,
      LatLng(14.5794, 121.0359),
      kMarketMarket,
    ],
    this.destination = kMarketMarket,
    this.durationLabel = '1h 30m',
  });

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  final _liveMapController = LiveMapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const TopBar(),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: LiveGpsMap(
                    controller: _liveMapController,
                    routePoints: widget.routePoints,
                    destinationPin: widget.destination,
                    autoFollow: true,
                  ),
                ),
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B2FE0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Live Navigation Active',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: const BoxDecoration(
              color: C.bg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const CircleAvatar(
                    radius: 22,
                    backgroundColor: C.lime,
                    child: Icon(Icons.arrow_back, color: Colors.black),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        widget.durationLabel,
                        style: GoogleFonts.poppins(
                          color: C.lime,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Live GPS Tracking • Tap arrow to exit',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _liveMapController.recenter,
                  child: const CircleAvatar(
                    radius: 22,
                    backgroundColor: C.cyan,
                    child: Icon(Icons.explore_outlined, color: Colors.black),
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
