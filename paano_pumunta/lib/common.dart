import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colors taken from the slide palette.
class C {
  static const lime = Color(0xFFE1FF00);
  static const cyan = Color(0xFF00F0FF);
  static const pink = Color(0xFFFF2A68);
  static const bg = Color(0xFF1B1B1D);
  static const card = Color(0xFF2A2C29);
  static const card2 = Color(0xFF3A3C39);
  static const field = Color(0xFFFAFAFA);
  static const grey = Color(0xFFBFC4C5);
}

void comingSoon(BuildContext context,
    [String msg = 'This button has no redirection in the slides.']) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
  );
}

// ---------------------------------------------------------------- modes
class Mode {
  final String label;
  final IconData icon;
  const Mode(this.label, this.icon);
}

const kModes = [
  Mode('Train', Icons.train),
  Mode('Jeepney', Icons.directions_bus_filled),
  Mode('Bus', Icons.directions_bus),
  Mode('U/V Express', Icons.airport_shuttle),
  Mode('Tricycle', Icons.electric_rickshaw),
  Mode('Walk', Icons.directions_walk),
];

class ModeTile extends StatelessWidget {
  final Mode mode;
  final bool selected;
  final VoidCallback? onTap;
  final double size;
  final Color? bg;
  final bool showLabel;

  const ModeTile({
    super.key,
    required this.mode,
    this.selected = false,
    this.onTap,
    this.size = 76,
    this.bg,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: selected ? Colors.white : (bg ?? C.grey),
              borderRadius: BorderRadius.circular(size * 0.22),
              border: selected ? Border.all(color: C.lime, width: 3) : null,
            ),
            child: Icon(
              mode.icon,
              size: size * 0.5,
              color: selected ? C.pink : Colors.black87,
            ),
          ),
          if (showLabel) ...[
            const SizedBox(height: 4),
            Text(mode.label,
                style: GoogleFonts.poppins(color: C.cyan, fontSize: 10)),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- logo
class LogoMark extends StatelessWidget {
  final double size;
  const LogoMark({super.key, this.size = 40});

  Widget _ring(double d, Color c, double w) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c, width: w),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _ring(size, C.lime, size * 0.12),
          _ring(size * 0.7, C.cyan, size * 0.1),
          _ring(size * 0.4, C.pink, size * 0.1),
        ],
      ),
    );
  }
}

class LogoText extends StatelessWidget {
  final double size;

  const LogoText({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/log_in.png',
      height: size,
      fit: BoxFit.contain,
    );
  }
}

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: C.bg,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: const SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [LogoText(size: 20), LogoMark(size: 26)],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- inputs / buttons
class PillField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final bool obscure;
  final Widget? prefix;
  final Widget? suffix;
  final Color fill;
  final Color textColor;
  final Color hintColor;
  final TextInputType? keyboardType;

  const PillField({
    super.key,
    this.controller,
    required this.hint,
    this.obscure = false,
    this.prefix,
    this.suffix,
    this.fill = C.field,
    this.textColor = Colors.black87,
    this.hintColor = const Color(0xFF8A8A8A),
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(color: textColor, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: hintColor, fontSize: 13),
        filled: true,
        fillColor: fill,
        isDense: true,
        prefixIcon: prefix,
        suffixIcon: suffix,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class PillButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;
  final IconData? icon;
  final double height;
  final double fontSize;

  const PillButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.textColor = Colors.black,
    this.icon,
    this.height = 44,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 0,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 6)],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: fontSize),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(text,
            style: GoogleFonts.poppins(
                color: C.lime, fontWeight: FontWeight.w800, fontSize: 14)),
      );
}

// ---------------------------------------------------------------- cards
class DarkCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;

  const DarkCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 20,
    this.color = C.card,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      );
}

class Avatar extends StatelessWidget {
  final double size;
  final Color bg;
  const Avatar({super.key, this.size = 36, this.bg = Colors.white});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(Icons.person, color: Colors.black, size: size * 0.65),
      );
}

class CommuterStats extends StatelessWidget {
  const CommuterStats({super.key});

  @override
  Widget build(BuildContext context) {
    const base = TextStyle(color: Colors.white, fontSize: 11);
    const hi =
        TextStyle(color: C.lime, fontSize: 11, fontWeight: FontWeight.w700);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: const [
        Icon(Icons.person, color: Colors.white, size: 30),
        SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(TextSpan(style: base, children: [
              TextSpan(text: 'Shared by '),
              TextSpan(text: '5 commuters', style: hi),
            ])),
            Text.rich(TextSpan(style: base, children: [
              TextSpan(text: 'Approved by '),
              TextSpan(text: '50 commuters', style: hi),
            ])),
          ],
        ),
      ],
    );
  }
}

/// "FEU Manila ⇄ SM Fairview" heading used in several screens.
class RouteHeading extends StatelessWidget {
  final String from;
  final String to;
  final Color color;
  final double size;
  const RouteHeading(
      {super.key,
      this.from = 'FEU Manila',
      this.to = 'SM Fairview',
      this.color = C.cyan,
      this.size = 17});

  @override
  Widget build(BuildContext context) {
    final style =
        GoogleFonts.poppins(color: color, fontWeight: FontWeight.w800, fontSize: size);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(from, style: style, overflow: TextOverflow.ellipsis)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Icon(Icons.swap_horiz, color: color, size: size + 1),
        ),
        Flexible(child: Text(to, style: style, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

// ---------------------------------------------------------------- map placeholder
class MapPlaceholder extends StatelessWidget {
  final bool showRoute;
  final bool showPin;
  final Color bg;
  final Color line;
  final Color? water;

  const MapPlaceholder({
    super.key,
    this.showRoute = false,
    this.showPin = false,
    this.bg = const Color(0xFFE9EEF1),
    this.line = Colors.white,
    this.water = const Color(0xFFA6D8EE),
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _MapPainter(bg, line, water, showRoute)),
        if (showPin)
          const Center(
            child: Icon(Icons.location_on, color: Color(0xFF1E88E5), size: 34),
          ),
      ],
    );
  }
}

class _MapPainter extends CustomPainter {
  final Color bg;
  final Color line;
  final Color? water;
  final bool route;
  _MapPainter(this.bg, this.line, this.water, this.route);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    if (water != null) {
      final p = Path()
        ..moveTo(0, size.height * 0.35)
        ..quadraticBezierTo(size.width * 0.22, size.height * 0.5,
            size.width * 0.12, size.height * 0.8)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(p, Paint()..color = water!);
    }
    final rnd = Random(11);
    final minor = Paint()
      ..color = line
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final major = Paint()
      ..color = line
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    Offset pt() =>
        Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height);
    for (var i = 0; i < 45; i++) {
      canvas.drawLine(pt(), pt(), minor);
    }
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(pt(), pt(), major);
    }
    if (route) {
      final path = Path()
        ..moveTo(size.width * 0.2, size.height * 0.95)
        ..lineTo(size.width * 0.45, size.height * 0.62)
        ..lineTo(size.width * 0.5, size.height * 0.3)
        ..lineTo(size.width * 0.62, size.height * 0.05);
      canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0xFF1A1A6E)
            ..strokeWidth = 9
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round);
      canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0xFF5B3DF5)
            ..strokeWidth = 5
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round);
      canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.95), 7,
          Paint()..color = const Color(0xFF1E88E5));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Big round "map" card used on the popup and success screens.
class CircleMapCard extends StatelessWidget {
  final Widget badge;
  const CircleMapCard({super.key, required this.badge});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF4A4D4A),
        borderRadius: BorderRadius.circular(28),
      ),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          children: [
            const Positioned.fill(
              child: ClipOval(
                child: MapPlaceholder(
                  bg: Color(0xFF00C8FF),
                  line: Color(0xFF55D9FF),
                  water: null,
                ),
              ),
            ),
            Align(alignment: const Alignment(0.45, -0.75), child: badge),
          ],
        ),
      ),
    );
  }
}

/// Map on top, rounded dark sheet on the bottom (Home / Details / Guide screens).
class MapSheetPage extends StatelessWidget {
  final Widget sheet;
  final double sheetFraction;
  final bool showRoute;
  final bool showPin;

  const MapSheetPage({
    super.key,
    required this.sheet,
    this.sheetFraction = 0.6,
    this.showRoute = false,
    this.showPin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const TopBar(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, cons) => Stack(
                children: [
                  Positioned.fill(
                    child: MapPlaceholder(showRoute: showRoute, showPin: showPin),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: cons.maxHeight * sheetFraction,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: C.bg,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(28)),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          Expanded(child: sheet),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
