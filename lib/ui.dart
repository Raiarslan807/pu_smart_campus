import 'dart:ui';
import 'package:flutter/material.dart';

const green = Color(0xFF145A3A), gold = Color(0xFFD4AF37), ink = Color(0xFF101A15);
const brandGradient = LinearGradient(colors: [green, Color(0xFF23794F), Color(0xFFB8962E)]);

/// Blurred campus photo with a tinted overlay behind every page.
class Backdrop extends StatelessWidget {
  const Backdrop({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(fit: StackFit.expand, children: [
      RepaintBoundary(
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Image.asset('assets/campus.jpg', fit: BoxFit.cover),
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? const [Color(0xF207140E), Color(0xD90F3D28), Color(0xF2101A15)]
                : const [Color(0xE6F5F7F5), Color(0xC7DCEFE3), Color(0xE6FBF3D9)],
          ),
        ),
      ),
      child,
    ]);
  }
}

class GlassTransitions extends PageTransitionsBuilder {
  const GlassTransitions();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context,
      Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, .06), end: Offset.zero).animate(curve),
        child: Backdrop(child: child),
      ),
    );
  }
}

ThemeData premiumTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final glass = dark ? const Color(0x9916261E) : const Color(0xBFFFFFFF);
  final round = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22), side: BorderSide(color: gold.withAlpha(100)));
  return ThemeData(
    brightness: b,
    colorScheme: ColorScheme.fromSeed(seedColor: green, secondary: gold, brightness: b),
    scaffoldBackgroundColor: Colors.transparent,
    pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: GlassTransitions()}),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: dark ? gold : green),
    ),
    cardTheme: CardThemeData(
        color: glass, elevation: 0, shape: round, clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(vertical: 6)),
    dialogTheme: DialogThemeData(
        backgroundColor: dark ? const Color(0xF516261E) : const Color(0xF7FFFFFF), shape: round),
    navigationBarTheme: NavigationBarThemeData(
        backgroundColor: glass, elevation: 0, indicatorColor: gold.withAlpha(120)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: glass,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
    ),
    chipTheme: ChipThemeData(
        backgroundColor: glass, selectedColor: gold.withAlpha(150),
        shape: const StadiumBorder(), side: BorderSide(color: gold.withAlpha(130))),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 54),
        backgroundColor: Colors.transparent,
        disabledBackgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        shadowColor: green,
        elevation: 8,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        backgroundBuilder: (context, states, child) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: states.contains(WidgetState.disabled)
                ? const LinearGradient(colors: [Colors.grey, Colors.blueGrey])
                : states.contains(WidgetState.pressed)
                    ? const LinearGradient(colors: [Color(0xFFB8962E), green])
                    : brandGradient,
          ),
          child: child,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 50), backgroundColor: glass,
          side: const BorderSide(color: gold, width: 1.5), shape: const StadiumBorder()),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: gold, foregroundColor: ink, shape: StadiumBorder()),
  );
}

Widget fadeIn(int i, Widget child) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + i * 60),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
          opacity: v, child: Transform.translate(offset: Offset(0, 28 * (1 - v)), child: c)),
      child: child,
    );

class Pressable extends StatefulWidget {
  const Pressable({required this.onTap, required this.child, super.key});
  final VoidCallback onTap;
  final Widget child;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => down = true),
        onTapUp: (_) => setState(() => down = false),
        onTapCancel: () => setState(() => down = false),
        child: AnimatedScale(
            scale: down ? .92 : 1,
            duration: const Duration(milliseconds: 120),
            child: widget.child),
      );
}
