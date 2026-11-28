import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'common.dart';
import 'route_screens.dart';
import 'share_route.dart';
import 'auth_screens.dart';

void _openShareRoute(BuildContext context) {
  // Opens full-screen "Share a Route" (slide 2) above the tab bar
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(builder: (_) => const ShareRouteScreen()),
  );
}

Widget _routeCard({
  required String buttonLabel,
  required VoidCallback onTap,
}) {
  return DarkCard(
    radius: 22,
    padding: const EdgeInsets.fromLTRB(18, 14, 14, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const RouteHeading(color: Colors.white, size: 16),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.thumb_up_alt, color: C.cyan, size: 16),
            SizedBox(width: 6),
            Text.rich(TextSpan(
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 11),
                children: [
                  TextSpan(text: 'Approved by '),
                  TextSpan(
                      text: '50 commuters',
                      style: GoogleFonts.poppins(
                          color: C.cyan, fontWeight: FontWeight.w700)),
                ])),
          ],
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: PillButton(
            label: buttonLabel,
            color: C.pink,
            textColor: Colors.white,
            height: 28,
            fontSize: 10,
            onTap: onTap,
          ),
        ),
      ],
    ),
  );
}

Widget _title(String t) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 12),
      child: Center(
        child: Text(t,
            style: GoogleFonts.poppins(
                color: C.lime, fontSize: 20, fontWeight: FontWeight.w800)),
      ),
    );

/// Slide 7 - Share a route tab
class ShareTabScreen extends StatelessWidget {
  const ShareTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const TopBar(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _title('Shared Routes'),
                _routeCard(
                  buttonLabel: 'Edit Route ➜',
                  onTap: () => _openShareRoute(context),
                ),
                const SizedBox(height: 12),
                PillButton(
                  label: '+  Share New Route',
                  color: C.lime,
                  height: 42,
                  // -> back to Share a route (slide 2)
                  onTap: () => _openShareRoute(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 7 - Saved routes tab
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const TopBar(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _title('Saved Routes'),
                _routeCard(
                  buttonLabel: 'Full Route Details ➜',
                  // -> Full Route Details (slide 5)
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const RouteDetailsScreen())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 8 - Account tab
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Widget _header(String t) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Text(t,
            style: GoogleFonts.poppins(
                color: C.cyan, fontWeight: FontWeight.w800, fontSize: 14)),
      );

  Widget _tile(BuildContext context, IconData icon, String label,
      {Color color = Colors.white, Color? iconBg}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => comingSoon(context),
        child: DarkCard(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              iconBg == null
                  ? Icon(icon, color: Colors.white, size: 18)
                  : CircleAvatar(
                      radius: 14,
                      backgroundColor: iconBg,
                      child: Icon(icon, color: Colors.white, size: 16)),
              const SizedBox(width: 12),
              Text(label, style: GoogleFonts.poppins(color: color, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const TopBar(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                const SizedBox(height: 24),
                Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                          color: C.lime, shape: BoxShape.circle),
                      child: const Icon(Icons.person,
                          size: 56, color: Color(0xFF222222)),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Commuter1001',
                            style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800)),
                        Text('Member since 2026',
                            style:
                                GoogleFonts.poppins(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
                _header('My Contributions'),
                _tile(context, Icons.route, 'My Shared Routes'),
                _tile(context, Icons.chat_bubble, 'My Posts and Comments'),
                _tile(context, Icons.history, 'Commute History'),
                _header('Membership'),
                _tile(context, Icons.workspace_premium, 'Paano Pumunta? Premium',
                    color: C.lime, iconBg: C.pink),
                _header('Preferences & Support'),
                _tile(context, Icons.settings, 'Settings'),
                _tile(context, Icons.notifications, 'Notifications'),
                _tile(context, Icons.help, 'Help and Support'),
                _tile(context, Icons.description, 'Terms and Conditions'),
                const SizedBox(height: 10),
                Center(
                  child: TextButton.icon(
                    // -> Back to Log In page (slide 1)
                    onPressed: () =>
                        Navigator.of(context, rootNavigator: true)
                            .pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (r) => false,
                    ),
                    icon: const Icon(Icons.logout, color: C.pink),
                    label: Text('Log Out',
                        style: GoogleFonts.poppins(
                            color: C.pink, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
