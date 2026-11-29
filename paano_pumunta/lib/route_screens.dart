import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import 'common.dart';
import 'live_gps_map.dart';
import 'map_widget.dart';

/// Two-field "Coming from? / Going to?" box.
class RouteBox extends StatelessWidget {
  final TextEditingController from;
  final TextEditingController to;
  const RouteBox({super.key, required this.from, required this.to});

  Widget _field(TextEditingController c, String hint, bool bold) => TextField(
    controller: c,
    style: GoogleFonts.poppins(
      color: Colors.white,
      fontSize: bold ? 15 : 13,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    ),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        color: bold ? Colors.white : Colors.white54,
        fontSize: bold ? 15 : 13,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      ),
      isDense: true,
      border: InputBorder.none,
      contentPadding: EdgeInsets.zero,
    ),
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
              SizedBox(height: 4),
              Icon(Icons.more_vert, size: 14, color: Colors.white70),
              SizedBox(height: 4),
              Icon(Icons.location_on, color: C.pink, size: 22),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                _field(from, 'Coming from?', false),
                const SizedBox(height: 14),
                _field(to, 'Saan ka papunta? (Going to?)', true),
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

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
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
    return MapSheetPage(
      sheetFraction: 0.66,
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
            onTap: _search,
          ),
          const SizedBox(height: 12),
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
          ),
        ],
      ),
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
              'Route Results',
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
            ),
          ),
          DarkCard(
            radius: 22,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RouteHeading(from: _from.text, to: _to.text),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: C.card2,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const CommuterStats(),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: PillButton(
                    label: 'Full Route Details ➜',
                    color: C.cyan,
                    height: 28,
                    fontSize: 10,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            RouteDetailsScreen(from: _from.text, to: _to.text),
                      ),
                    ),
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

/// Slide 5 - Full Route Details
class RouteDetailsScreen extends StatefulWidget {
  final String from;
  final String to;

  const RouteDetailsScreen({
    super.key,
    this.from = 'FEU Manila',
    this.to = 'SM Fairview',
  });

  @override
  State<RouteDetailsScreen> createState() => _RouteDetailsScreenState();
}

class _RouteDetailsScreenState extends State<RouteDetailsScreen> {
  bool _saved = false;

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
    final points = buildRoutePoints(widget.from, widget.to);

    return MapSheetPage(
      sheetFraction: 0.76,
      showRoute: true,
      routePoints: points,
      sheet: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: C.pink),
              const SizedBox(width: 6),
              Expanded(
                child: RouteHeading(
                  from: widget.from,
                  to: widget.to,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _saved = !_saved),
                icon: Icon(
                  _saved ? Icons.bookmark : Icons.bookmark_border,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DarkCard(
            radius: 22,
            child: Row(
              children: [
                const Icon(Icons.directions_bus, color: Colors.white, size: 30),
                const SizedBox(width: 14),
                Column(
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
                    Row(
                      children: [
                        _numbered('1', kModes[5]),
                        _numbered('2', kModes[2]),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _infoCard(Icons.payments_outlined, 'Fare', '45.00'),
          const SizedBox(height: 8),
          _infoCard(Icons.schedule, 'Travel Time', '1h 30 m'),
          const SizedBox(height: 8),
          DarkCard(
            radius: 22,
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            child: Row(
              children: [
                const Expanded(child: CommuterStats()),
                GestureDetector(
                  onTap: () => comingSoon(context),
                  child: const CircleAvatar(
                    radius: 14,
                    backgroundColor: C.lime,
                    child: Icon(
                      Icons.arrow_forward,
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
                  fontSize: 11,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const StepGuideScreen()),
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
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LiveMapScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PillButton(
                  label: 'Share',
                  color: C.lime,
                  fontSize: 11,
                  onTap: () => comingSoon(context, 'Route shared!'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Slide 5 - Step by step guide
class StepGuideScreen extends StatelessWidget {
  const StepGuideScreen({super.key});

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
                if (highlight != null)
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
    return MapSheetPage(
      sheetFraction: 0.82,
      showRoute: true,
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
          const RouteHeading(size: 18),
          const SizedBox(height: 14),
          _step(1, 'From Nicanor Reyes St., walk\ngoing to España Ave.'),
          _step(
            2,
            'Ride a bus with signboards:',
            'SM Fairview, Palmera Tungko',
          ),
          _step(3, 'Drop off at SM Fairview.'),
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8, left: 4),
            child: Text(
              'Photos',
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
            ),
          ),
          SizedBox(
            height: 70,
            child: Row(
              children: [
                for (final c in const [
                  Color(0xFF6B7A80),
                  Color(0xFFB0413E),
                  Color(0xFF4B7A4B),
                  Color(0xFF4A4F8A),
                ])
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: c,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.image, color: Colors.white54),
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

/// Slide 5 - Live Map
class LiveMapScreen extends StatefulWidget {
  final List<LatLng> routePoints;
  final LatLng destination;

  const LiveMapScreen({
    super.key,
    this.routePoints = const [
      kFeuManila,
      LatLng(14.5794, 121.0359),
      kMarketMarket,
    ],
    this.destination = kMarketMarket,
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
                    autoFollow: false,
                  ),
                ),
                Align(
                  alignment: const Alignment(-0.1, 0.35),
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
                      'Road 170',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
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
                        '1h 30m',
                        style: GoogleFonts.poppins(
                          color: C.lime,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '22 km  •  10:00 am',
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
