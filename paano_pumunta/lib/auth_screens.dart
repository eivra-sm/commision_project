import 'package:flutter/material.dart';
import 'common.dart';
import 'shell.dart';
import 'share_route.dart';
import 'package:google_fonts/google_fonts.dart';

// ======================================================================
// HARDCODED LOGIN CREDENTIALS - change these two values to whatever you want
// ======================================================================
const String kUsername = 'admin';
const String kPassword = '1234';

/// Slide 1 - Loading page
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: LogoMark(size: 64)));
  }
}

/// Slide 1 - Sign in / Log in page
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _login() {
    if (_user.text.trim() == kUsername && _pass.text == kPassword) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SharePopupScreen()),
      );
    } else {
      setState(() => _error = 'Incorrect username or password.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LogoText(size: 50),
                const SizedBox(height: 10),
                Text(
                  'Pag may gustong puntahan, may paraan!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                      color: C.lime, fontSize: 11, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 70),
                PillField(controller: _user, hint: 'Username'),
                const SizedBox(height: 14),
                PillField(controller: _pass, hint: 'Password', obscure: true),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!,
                      style: GoogleFonts.poppins(color: C.pink, fontSize: 12)),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: PillButton(
                    label: 'Log in',
                    color: C.pink,
                    textColor: Colors.white,
                    onTap: _login,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: PillButton(
                    label: 'Sign up',
                    color: C.cyan,
                    onTap: () => comingSoon(
                        context, 'Sign up is not part of this prototype.'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Slide 1 - After log in, share a route pop up
class SharePopupScreen extends StatelessWidget {
  const SharePopupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 40, 30, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Share a route you know',
                  style: GoogleFonts.poppins(
                      color: C.lime, fontSize: 30, fontWeight: FontWeight.w500)),
              Text('to your kapwa commuter!',
                  style: GoogleFonts.poppins(color: C.lime, fontSize: 20)),
              const SizedBox(height: 20),
              const Expanded(
                child: Center(
                  child: CircleMapCard(
                    badge: Icon(Icons.location_on, size: 110, color: C.pink),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: PillButton(
                  label: 'Continue',
                  color: C.lime,
                  // -> Share a route (slide 2)
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ShareRouteScreen()),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: PillButton(
                  label: 'Share later',
                  color: C.pink,
                  textColor: Colors.white,
                  // -> Home tab (slide 4)
                  onTap: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const MainShell()),
                    (r) => false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
