import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'common.dart';
import 'shell.dart';
import 'share_route.dart';
import 'app_state.dart';


// ======================================================================
// HARDCODED LOGIN CREDENTIALS - change these two values to whatever you want
// ======================================================================
const String kUsername = 'admin';
const String kPassword = '1234';

// Tracks registered accounts during the current session
final Set<String> _registeredEmails = {};
final Map<String, String> _registeredAccounts = {};

/// Slide 1 - Loading page

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _darkProgress;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5500),
    );

    _darkProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.45,
        0.84,
        curve: Curves.easeInOutCubic,
      ),
    );

    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.80,
        0.96,
        curve: Curves.easeIn,
      ),
    );

    _logoScale = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.80,
          1.0,
          curve: Curves.easeOutBack,
        ),
      ),
    );

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    await _controller.forward();

    if (!mounted) return;

    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (context, animation, secondaryAnimation) {
          return const LoginScreen();
        },
        transitionsBuilder:
            (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut,
                ),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B1B1D),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // Liquid color background and dark pour
              CustomPaint(
                painter: LiquidSplashPainter(
                  darkProgress: _darkProgress.value,
                  wavePhase: _controller.value * math.pi * 2,
                ),
                size: Size.infinite,
              ),

              // Logo appears after the dark liquid covers the screen
              Center(
                child: FadeTransition(
                  opacity: _logoOpacity,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: const LogoMark(size: 85),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class LiquidSplashPainter extends CustomPainter {
  final double darkProgress;
  final double wavePhase;

  LiquidSplashPainter({
    required this.darkProgress,
    required this.wavePhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    final paint = Paint()
      ..style = PaintingStyle.fill;

    // Base pink layer
    paint.color = const Color(0xFFFF2469);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      paint,
    );

    // Cyan liquid layer
    final cyanPath = Path()
      ..moveTo(0, height * 0.28 + math.sin(wavePhase) * 12)
      ..cubicTo(
        width * 0.35,
        height * 0.18 + math.sin(wavePhase + 1) * 15,
        width * 0.20,
        height * 0.53 + math.sin(wavePhase + 2) * 12,
        width,
        height * 0.42 + math.sin(wavePhase + 1.5) * 12,
      )
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();

    paint.color = const Color(0xFF00F0FF);
    canvas.drawPath(cyanPath, paint);

    // Lime liquid layer
    final limePath = Path()
      ..moveTo(0, height * 0.65 + math.sin(wavePhase + 2) * 12)
      ..cubicTo(
        width * 0.35,
        height * 0.72 + math.sin(wavePhase + 1) * 15,
        width * 0.45,
        height * 0.96 + math.sin(wavePhase + 3) * 10,
        width * 0.70,
        height * 0.80 + math.sin(wavePhase + 2) * 12,
      )
      ..cubicTo(
        width * 0.88,
        height * 0.70 + math.sin(wavePhase + 1) * 12,
        width * 0.90,
        height * 0.90 + math.sin(wavePhase + 2) * 10,
        width,
        height * 0.87,
      )
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();

    paint.color = const Color(0xFFE2FF05);
    canvas.drawPath(limePath, paint);

    
    // Dark liquid pours down like a large organic blob
    if (darkProgress > 0) {
      final pourY = height * (-0.25 + darkProgress * 1.40);

      final wave = 35 * (1 - darkProgress) + 8;

      final darkPath = Path()
        ..moveTo(0, 0)
        ..lineTo(width, 0)
        ..lineTo(
          width,
          pourY + math.sin(wavePhase) * wave,
        )

        // Right rounded bulge
        ..cubicTo(
          width * 0.95,
          pourY + wave * 2.2,
          width * 0.82,
          pourY - wave * 0.8,
          width * 0.72,
          pourY + wave * 0.6,
        )

        // Large middle-right blob
        ..cubicTo(
          width * 0.62,
          pourY + wave * 2.8,
          width * 0.53,
          pourY + wave * 3.2,
          width * 0.43,
          pourY + wave * 1.2,
        )

        // Middle rounded section
        ..cubicTo(
          width * 0.32,
          pourY - wave * 0.8,
          width * 0.25,
          pourY - wave * 0.5,
          width * 0.20,
          pourY + wave * 1.0,
        )

        // Left dripping bulge
        ..cubicTo(
          width * 0.12,
          pourY + wave * 2.8,
          width * 0.05,
          pourY + wave * 2.0,
          0,
          pourY + math.sin(wavePhase + 2) * wave,
        )

        ..close();

      paint.color = const Color(0xFF1B1B1D);
      canvas.drawPath(darkPath, paint);
    }

  }

  @override
  bool shouldRepaint(covariant LiquidSplashPainter oldDelegate) {
    return oldDelegate.darkProgress != darkProgress ||
        oldDelegate.wavePhase != wavePhase;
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
  bool _obscurePass = true;
  String? _error;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _login() {
    final enteredUser = _user.text.trim();
    final enteredPass = _pass.text;

    if (enteredUser.isEmpty || enteredPass.isEmpty) {
      setState(() => _error = 'Please enter both username and password.');
      return;
    }

    final matchesDefault = enteredUser == kUsername && enteredPass == kPassword;
    final matchesRegistered = _registeredAccounts[enteredUser] == enteredPass;

    if (matchesDefault || matchesRegistered) {
      AppState.instance.loginUser(
        enteredUser,
        customDisplayName: enteredUser == kUsername ? 'Commuter1001' : enteredUser,
      );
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
                    color: C.lime,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 70),
                PillField(controller: _user, hint: 'Username'),
                const SizedBox(height: 14),
                PillField(
                  controller: _pass,
                  hint: 'Password',
                  obscure: _obscurePass,
                  suffix: IconButton(
                    icon: Icon(
                      _obscurePass ? Icons.visibility_off : Icons.visibility,
                      color: Colors.black54,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePass = !_obscurePass),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: GoogleFonts.poppins(color: C.pink, fontSize: 12),
                  ),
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
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SignUpScreen()),
                    ),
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

/// Sign up page - Dark-card registration form
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _email = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _obscurePass = true;
  String? _error;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _email.dispose();
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _register() {
    final email = _email.text.trim().toLowerCase();
    final user = _user.text.trim();
    final pass = _pass.text;

    if (email.isEmpty && user.isEmpty && pass.isEmpty) {
      setState(() => _error = 'Please fill out all required fields.');
      return;
    }
    if (email.isEmpty) {
      setState(() => _error = 'Email is required.');
      return;
    }
    if (!_emailRegex.hasMatch(email)) {
      setState(
        () => _error = 'Enter a valid email address (e.g. name@domain.com).',
      );
      return;
    }
    if (_registeredEmails.contains(email)) {
      setState(() => _error = 'This email is already registered.');
      return;
    }
    if (user.isEmpty) {
      setState(() => _error = 'Username is required.');
      return;
    }
    if (user.length < 3) {
      setState(() => _error = 'Username must be at least 3 characters.');
      return;
    }
    if (user == kUsername || _registeredAccounts.containsKey(user)) {
      setState(() => _error = 'This username is already taken.');
      return;
    }
    if (pass.isEmpty) {
      setState(() => _error = 'Password is required.');
      return;
    }
    if (pass.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters.');
      return;
    }

    _registeredEmails.add(email);
    _registeredAccounts[user] = pass;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Account created! You can now log in.',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    Navigator.of(context).pop();
  }

  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 6),
    child: Text(
      text,
      style: GoogleFonts.poppins(
        color: C.cyan,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const LogoMark(size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Join the Commute',
                          style: GoogleFonts.poppins(
                            color: C.lime,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Create your kapwa commuter account',
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              DarkCard(
                radius: 26,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Commuter Email'),
                    PillField(
                      controller: _email,
                      hint: 'juan.delacruz@email.com',
                      keyboardType: TextInputType.emailAddress,
                      fill: C.card2,
                      textColor: Colors.white,
                      hintColor: Colors.white38,
                      prefix: const Icon(
                        Icons.email_outlined,
                        color: C.cyan,
                        size: 18,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _fieldLabel('Username'),
                    PillField(
                      controller: _user,
                      hint: 'Choose a username',
                      fill: C.card2,
                      textColor: Colors.white,
                      hintColor: Colors.white38,
                      prefix: const Icon(
                        Icons.alternate_email,
                        color: C.lime,
                        size: 18,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _fieldLabel('Password'),
                    PillField(
                      controller: _pass,
                      hint: 'Create a password',
                      obscure: _obscurePass,
                      fill: C.card2,
                      textColor: Colors.white,
                      hintColor: Colors.white38,
                      prefix: const Icon(
                        Icons.lock_outline,
                        color: C.pink,
                        size: 18,
                      ),
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePass
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.white70,
                          size: 20,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePass = !_obscurePass),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: GoogleFonts.poppins(color: C.pink, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: PillButton(
                        label: 'Create Account',
                        color: C.lime,
                        textColor: Colors.black,
                        height: 48,
                        onTap: _register,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Text.rich(
                    TextSpan(
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                      children: [
                        const TextSpan(text: 'Already have an account? '),
                        TextSpan(
                          text: 'Log in',
                          style: GoogleFonts.poppins(
                            color: C.cyan,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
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
              Text(
                'Share a route you know',
                style: GoogleFonts.poppins(
                  color: C.lime,
                  fontSize: 30,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'to your kapwa commuter!',
                style: GoogleFonts.poppins(color: C.lime, fontSize: 20),
              ),
              const SizedBox(height: 20),
              const Expanded(
                child: Center(
                  child: CircleMapCard(imgPath: 'assets/share_route_map.png'),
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
