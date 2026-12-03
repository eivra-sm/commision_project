import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import 'map_widget.dart';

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

class ThemeColors {
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) =>
      isDark(context) ? C.bg : const Color(0xFFF3F4F6);

  static Color card(BuildContext context) =>
      isDark(context) ? C.card : const Color(0xFF232522);

  static Color text(BuildContext context) =>
      isDark(context) ? Colors.white : const Color(0xFF1B1B1D);

  static Color subtext(BuildContext context) =>
      isDark(context) ? Colors.white70 : Colors.black54;
}

void comingSoon(
  BuildContext context, [
  String msg = 'This button has no redirection in the slides.',
]) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
  );
}

// ---------------------------------------------------------------- modes
class Mode {
  final String label;
  final String imgPath;
  const Mode(this.label, this.imgPath);
}

const kModes = [
  Mode('Train', 'assets/train.png'),
  Mode('Jeepney', 'assets/jeep.png'),
  Mode('Bus', 'assets/bus.png'),
  Mode('UV Express', 'assets/uv_express.png'),
  Mode('Tricycle', 'assets/tricycle.png'),
  Mode('Walk', 'assets/walk.png'),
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
            child: Image.asset(mode.imgPath, height: size * 0.5),
          ),
          if (showLabel) ...[
            const SizedBox(height: 4),
            Text(
              mode.label,
              style: GoogleFonts.poppins(color: C.cyan, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- logo
class LogoMark extends StatelessWidget {
  final double size;

  const LogoMark({super.key, this.size = 10});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/paano_pumunta_logo.png',
      height: size,
      fit: BoxFit.contain,
    );
  }
}

class LogoText extends StatelessWidget {
  final double size;

  const LogoText({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/log_in.png', height: size, fit: BoxFit.contain);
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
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
            if (icon != null) ...[
              Icon(icon, size: 18),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: fontSize,
                ),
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
    child: Text(
      text,
      style: GoogleFonts.poppins(
        color: C.lime,
        fontWeight: FontWeight.w800,
        fontSize: 14,
      ),
    ),
  );
}

// ---------------------------------------------------------------- cards
class DarkCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;

  const DarkCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? ThemeColors.card(context),
      borderRadius: BorderRadius.circular(radius),
    ),
    child: child,
  );
}

class Avatar extends StatelessWidget {
  final double size;
  final Color bg;
  final Uint8List? imageBytes;
  const Avatar({
    super.key,
    this.size = 36,
    this.bg = Colors.white,
    this.imageBytes,
  });

  @override
  Widget build(BuildContext context) {
    if (imageBytes != null) {
      return ClipOval(
        child: Image.memory(
          imageBytes!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(Icons.person, color: Colors.black, size: size * 0.65),
    );
  }
}

class CommuterStats extends StatelessWidget {
  final int sharedCount;
  final int approvedCount;
  const CommuterStats({
    super.key,
    this.sharedCount = 5,
    this.approvedCount = 50,
  });

  @override
  Widget build(BuildContext context) {
    const base = TextStyle(color: Colors.white, fontSize: 11);
    const hi = TextStyle(
      color: C.lime,
      fontSize: 11,
      fontWeight: FontWeight.w700,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.person, color: Colors.white, size: 30),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                style: base,
                children: [
                  const TextSpan(text: 'Shared by '),
                  TextSpan(text: '$sharedCount commuters', style: hi),
                ],
              ),
            ),
            Text.rich(
              TextSpan(
                style: base,
                children: [
                  const TextSpan(text: 'Approved by '),
                  TextSpan(text: '$approvedCount commuters', style: hi),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class RouteHeading extends StatelessWidget {
  final String from;
  final String to;
  final Color color;
  final double size;
  const RouteHeading({
    super.key,
    this.from = 'FEU Manila',
    this.to = 'SM Fairview',
    this.color = C.cyan,
    this.size = 17,
  });

  @override
  Widget build(BuildContext context) {
    final style = GoogleFonts.poppins(
      color: color,
      fontWeight: FontWeight.w800,
      fontSize: size,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(from, style: style, overflow: TextOverflow.ellipsis),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Icon(Icons.swap_horiz, color: color, size: size + 1),
        ),
        Flexible(
          child: Text(to, style: style, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class CircleMapCard extends StatelessWidget {
  final String imgPath;

  const CircleMapCard({super.key, required this.imgPath});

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
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(imgPath, height: 30),
        ),
      ),
    );
  }
}

class MapSheetPage extends StatefulWidget {
  final Widget sheet;
  final double sheetFraction;
  final double minFraction;
  final double maxFraction;
  final bool showRoute;
  final bool showPin;
  final LatLng? pinCenter;
  final ValueChanged<LatLng>? onMapTap;
  final List<LatLng>? routePoints;

  const MapSheetPage({
    super.key,
    required this.sheet,
    this.sheetFraction = 0.66,
    this.minFraction = 0.22,
    this.maxFraction = 0.92,
    this.showRoute = false,
    this.showPin = false,
    this.pinCenter,
    this.onMapTap,
    this.routePoints,
  });

  @override
  State<MapSheetPage> createState() => _MapSheetPageState();
}

class _MapSheetPageState extends State<MapSheetPage> {
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  Widget _attachController(ScrollController controller) {
    final w = widget.sheet;
    if (w is ListView && w.childrenDelegate is SliverChildListDelegate) {
      final delegate = w.childrenDelegate as SliverChildListDelegate;
      return ListView(
        controller: controller,
        padding: w.padding,
        physics: const ClampingScrollPhysics(),
        children: delegate.children,
      );
    }
    return SingleChildScrollView(
      controller: controller,
      physics: const ClampingScrollPhysics(),
      child: w,
    );
  }

  void _onHandleDrag(DragUpdateDetails details, double availableHeight) {
    if (availableHeight <= 0 || !_sheetController.isAttached) return;
    final deltaFraction = details.primaryDelta! / availableHeight;
    final nextSize = (_sheetController.size - deltaFraction).clamp(
      widget.minFraction,
      widget.maxFraction,
    );
    _sheetController.jumpTo(nextSize);
  }

  void _onHandleDragEnd(DragEndDetails details) {
    if (!_sheetController.isAttached) return;
    final current = _sheetController.size;
    final midLow = (widget.minFraction + widget.sheetFraction) / 2;
    final midHigh = (widget.sheetFraction + widget.maxFraction) / 2;

    final target = current < midLow
        ? widget.minFraction
        : (current < midHigh ? widget.sheetFraction : widget.maxFraction);

    _sheetController.animateTo(
      target,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.sheetFraction.clamp(
      widget.minFraction,
      widget.maxFraction,
    );

    return Scaffold(
      body: Column(
        children: [
          const TopBar(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight = constraints.maxHeight;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: AppMapView(
                        showRoute: widget.showRoute,
                        showPin: widget.showPin,
                        center:
                            widget.pinCenter ?? const LatLng(14.6038, 120.9896),
                        onMapTap: widget.onMapTap,
                        routePoints: widget.routePoints,
                      ),
                    ),
                    DraggableScrollableSheet(
                      controller: _sheetController,
                      initialChildSize: initial,
                      minChildSize: widget.minFraction,
                      maxChildSize: widget.maxFraction,
                      snap: false,
                      builder: (context, scrollController) {
                        return Container(
                          decoration: BoxDecoration(
                            color: ThemeColors.bg(context),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                            boxShadow: const [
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
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 44,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: Colors.grey,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: _attachController(scrollController),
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
          ),
        ],
      ),
    );
  }
}
