import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'app_state.dart';
import 'auth_screens.dart';
import 'common.dart';
import 'route_screens.dart';
import 'share_route.dart';

void _openShareRoute(BuildContext context, {CommuteRoute? existingRoute}) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(
      builder: (_) => ShareRouteScreen(existingRoute: existingRoute),
    ),
  );
}

void _openRouteDetails(BuildContext context, CommuteRoute route) {
  AppState.instance.recordHistory(route);
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => RouteDetailsScreen(route: route)));
}

Widget _title(String t) => Padding(
  padding: const EdgeInsets.only(top: 18, bottom: 12),
  child: Center(
    child: Text(
      t,
      style: GoogleFonts.poppins(
        color: C.lime,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
  ),
);

Widget _dynamicRouteCard({
  required CommuteRoute route,
  required String buttonLabel,
  required VoidCallback onTap,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DarkCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(18, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RouteHeading(
            from: route.from,
            to: route.to,
            color: Colors.white,
            size: 16,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.thumb_up_alt, color: C.cyan, size: 16),
              const SizedBox(width: 6),
              Text.rich(
                TextSpan(
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 11),
                  children: [
                    const TextSpan(text: 'Approved by '),
                    TextSpan(
                      text: '${route.likes} commuters',
                      style: GoogleFonts.poppins(
                        color: C.cyan,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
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
    ),
  );
}

class ShareTabScreen extends StatelessWidget {
  const ShareTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final myRoutes = AppState.instance.mySharedRoutes;
        return Scaffold(
          body: Column(
            children: [
              const TopBar(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _title('Shared Routes'),
                    if (myRoutes.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'You haven\'t shared any routes yet.',
                            style: GoogleFonts.poppins(
                              color: ThemeColors.subtext(context),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                    else
                      for (final route in myRoutes)
                        _dynamicRouteCard(
                          route: route,
                          buttonLabel: 'Edit Route ➜',
                          onTap: () =>
                              _openShareRoute(context, existingRoute: route),
                        ),
                    const SizedBox(height: 8),
                    PillButton(
                      label: '+  Share New Route',
                      color: C.lime,
                      height: 42,
                      onTap: () => _openShareRoute(context),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final saved = AppState.instance.savedRoutes;
        return Scaffold(
          body: Column(
            children: [
              const TopBar(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _title('Saved Routes'),
                    if (saved.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            'No saved routes yet. Bookmark a route to see it here!',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: ThemeColors.subtext(context),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                    else
                      for (final route in saved)
                        _dynamicRouteCard(
                          route: route,
                          buttonLabel: 'Full Route Details ➜',
                          onTap: () => _openRouteDetails(context, route),
                        ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Widget _header(String t) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 6),
    child: Text(
      t,
      style: GoogleFonts.poppins(
        color: C.cyan,
        fontWeight: FontWeight.w800,
        fontSize: 14,
      ),
    ),
  );

  Widget _tile(
    BuildContext context,
    IconData icon,
    String label, {
    Color color = Colors.white,
    Color? iconBg,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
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
                      child: Icon(icon, color: Colors.white, size: 16),
                    ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(color: color, fontSize: 12),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final nameCtrl = TextEditingController(text: AppState.instance.displayName);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.card,
        title: Text(
          'Edit Profile',
          style: GoogleFonts.poppins(
            color: C.lime,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PillButton(
              label: 'Upload Profile Photo',
              icon: Icons.photo_camera,
              color: C.cyan,
              height: 38,
              fontSize: 11,
              onTap: () async {
                final picker = ImagePicker();
                final picked = await picker.pickImage(
                  source: ImageSource.gallery,
                );
                if (picked != null) {
                  final bytes = await picked.readAsBytes();
                  AppState.instance.updateProfile(newAvatarBytes: bytes);
                }
              },
            ),
            const SizedBox(height: 14),
            PillField(controller: nameCtrl, hint: 'Display Name'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final updatedName = nameCtrl.text;
              Navigator.pop(ctx);
              AppState.instance.updateProfile(newDisplayName: updatedName);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    Future.delayed(const Duration(milliseconds: 350), nameCtrl.dispose);
  }

  void _openPremiumSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final isPrem = AppState.instance.isPremium;
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.workspace_premium, color: C.lime, size: 48),
                const SizedBox(height: 8),
                Text(
                  'Paano Pumunta? Premium',
                  style: GoogleFonts.poppins(
                    color: C.lime,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '• Offline downloadable route guides\n• Ad-free live GPS navigation\n• Priority verified commuter badge',
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: PillButton(
                    label: isPrem
                        ? 'Subscribed (Active)'
                        : 'Subscribe Now — ₱99 / month',
                    color: isPrem ? C.cyan : C.pink,
                    textColor: isPrem ? Colors.black : Colors.white,
                    onTap: () {
                      if (!isPrem) {
                        AppState.instance.activatePremium();
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Welcome to Paano Pumunta? Premium!'),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final mode = AppState.instance.themeMode;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance Settings',
                  style: GoogleFonts.poppins(
                    color: C.lime,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                RadioListTile<ThemeMode>(
                  title: Text(
                    'Daylight (Light Mode)',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  value: ThemeMode.light,
                  groupValue: mode,
                  activeColor: C.lime,
                  onChanged: (v) => AppState.instance.setThemeMode(v!),
                ),
                RadioListTile<ThemeMode>(
                  title: Text(
                    'Dark Mode',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  value: ThemeMode.dark,
                  groupValue: mode,
                  activeColor: C.lime,
                  onChanged: (v) => AppState.instance.setThemeMode(v!),
                ),
                RadioListTile<ThemeMode>(
                  title: Text(
                    'System Default',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  value: ThemeMode.system,
                  groupValue: mode,
                  activeColor: C.lime,
                  onChanged: (v) => AppState.instance.setThemeMode(v!),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openNotificationsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: SwitchListTile(
              title: Text(
                'Commute & Reply Notifications',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                AppState.instance.notificationsEnabled
                    ? 'Notifications are ON'
                    : 'Notifications are OFF',
                style: GoogleFonts.poppins(color: Colors.white60, fontSize: 11),
              ),
              activeColor: C.lime,
              value: AppState.instance.notificationsEnabled,
              onChanged: (v) => AppState.instance.toggleNotifications(v),
            ),
          );
        },
      ),
    );
  }

  void _openMyContributions(BuildContext context, int initialTab) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => _ContributionsScreen(initialTab: initialTab),
      ),
    );
  }

  void _openInfoDialog(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.card,
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: C.lime,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          body,
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        return Scaffold(
          body: Column(
            children: [
              const TopBar(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: () => _editProfile(context),
                      child: Row(
                        children: [
                          Stack(
                            children: [
                              state.profileImageBytes != null
                                  ? Avatar(
                                      size: 80,
                                      imageBytes: state.profileImageBytes,
                                    )
                                  : Container(
                                      width: 80,
                                      height: 80,
                                      decoration: const BoxDecoration(
                                        color: C.lime,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.person,
                                        size: 56,
                                        color: Color(0xFF222222),
                                      ),
                                    ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: CircleAvatar(
                                  radius: 13,
                                  backgroundColor: C.pink,
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        state.displayName,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          color: ThemeColors.text(context),
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    if (state.isPremium) ...[
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.verified,
                                        color: C.cyan,
                                        size: 18,
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  '@${state.currentUsername} • Member since 2026',
                                  style: GoogleFonts.poppins(
                                    color: ThemeColors.subtext(context),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.edit, color: C.cyan, size: 18),
                        ],
                      ),
                    ),
                    _header('My Contributions'),
                    _tile(
                      context,
                      Icons.route,
                      'My Shared Routes (${state.mySharedRoutes.length})',
                      onTap: () => _openMyContributions(context, 0),
                    ),
                    _tile(
                      context,
                      Icons.chat_bubble,
                      'My Posts and Comments (${state.myPosts.length + state.myComments.length})',
                      onTap: () => _openMyContributions(context, 1),
                    ),
                    _tile(
                      context,
                      Icons.history,
                      'Commute History (${state.commuteHistory.length})',
                      onTap: () => _openMyContributions(context, 2),
                    ),
                    _header('Membership'),
                    _tile(
                      context,
                      Icons.workspace_premium,
                      state.isPremium
                          ? 'Paano Pumunta? Premium (Active)'
                          : 'Paano Pumunta? Premium',
                      color: C.lime,
                      iconBg: C.pink,
                      onTap: () => _openPremiumSheet(context),
                    ),
                    _header('Preferences & Support'),
                    _tile(
                      context,
                      Icons.settings,
                      'Settings',
                      trailing: Text(
                        state.themeMode.name.toUpperCase(),
                        style: GoogleFonts.poppins(color: C.cyan, fontSize: 10),
                      ),
                      onTap: () => _openSettingsSheet(context),
                    ),
                    _tile(
                      context,
                      Icons.notifications,
                      'Notifications',
                      trailing: Text(
                        state.notificationsEnabled ? 'ON' : 'OFF',
                        style: GoogleFonts.poppins(
                          color: state.notificationsEnabled
                              ? C.lime
                              : Colors.white54,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: () => _openNotificationsSheet(context),
                    ),
                    _tile(
                      context,
                      Icons.help,
                      'Help and Support',
                      onTap: () => _openInfoDialog(
                        context,
                        'Help and Support',
                        'Need help navigating Metro Manila routes or reporting inaccurate fares? Contact support@paanopumunta.ph.',
                      ),
                    ),
                    _tile(
                      context,
                      Icons.description,
                      'Terms and Conditions',
                      onTap: () => _openInfoDialog(
                        context,
                        'Terms and Conditions',
                        'Routes, fares, and travel times are crowdsourced by kapwa commuters and may vary depending on traffic and LGU fare matrices.',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton.icon(
                        onPressed: () =>
                            Navigator.of(
                              context,
                              rootNavigator: true,
                            ).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                              (r) => false,
                            ),
                        icon: const Icon(Icons.logout, color: C.pink),
                        label: Text(
                          'Log Out',
                          style: GoogleFonts.poppins(
                            color: C.pink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ContributionsScreen extends StatelessWidget {
  final int initialTab;
  const _ContributionsScreen({required this.initialTab});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: initialTab,
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          return Scaffold(
            appBar: AppBar(
              backgroundColor: C.bg,
              title: Text(
                'My Activity',
                style: GoogleFonts.poppins(
                  color: C.lime,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              bottom: TabBar(
                indicatorColor: C.pink,
                labelColor: C.lime,
                unselectedLabelColor: Colors.white60,
                labelStyle: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                tabs: const [
                  Tab(text: 'Shared Routes'),
                  Tab(text: 'Posts & Comments'),
                  Tab(text: 'Commute History'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (state.mySharedRoutes.isEmpty)
                      Center(
                        child: Text(
                          'No shared routes yet.',
                          style: GoogleFonts.poppins(
                            color: ThemeColors.subtext(context),
                          ),
                        ),
                      )
                    else
                      for (final r in state.mySharedRoutes)
                        _dynamicRouteCard(
                          route: r,
                          buttonLabel: 'Full Route Details ➜',
                          onTap: () => _openRouteDetails(context, r),
                        ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'My Posts (${state.myPosts.length})',
                      style: GoogleFonts.poppins(
                        color: C.cyan,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final p in state.myPosts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: DarkCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.text,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${p.likes} likes • ${p.totalCommentCount} comments',
                                style: GoogleFonts.poppins(
                                  color: Colors.white54,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Text(
                      'My Comments (${state.myComments.length})',
                      style: GoogleFonts.poppins(
                        color: C.cyan,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final c in state.myComments)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: DarkCard(
                          child: Text(
                            c.text,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (state.commuteHistory.isEmpty)
                      Center(
                        child: Text(
                          'No commute history recorded yet.',
                          style: GoogleFonts.poppins(
                            color: ThemeColors.subtext(context),
                          ),
                        ),
                      )
                    else
                      for (final r in state.commuteHistory)
                        _dynamicRouteCard(
                          route: r,
                          buttonLabel: 'View Again ➜',
                          onTap: () => _openRouteDetails(context, r),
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
