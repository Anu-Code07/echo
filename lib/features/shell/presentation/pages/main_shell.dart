import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_shadows.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/widgets/brand_widgets.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _indexFromLocation(String location) {
    if (location.startsWith('/capture')) return 1;
    if (location.startsWith('/memories')) return 2;
    if (location.startsWith('/map')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  void _onTap(int index) {
    EchoMotion.tap();
    switch (index) {
      case 0:
        context.go('/today');
      case 1:
        context.go('/capture');
      case 2:
        context.go('/memories');
      case 3:
        context.go('/map');
      case 4:
        context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final current = _indexFromLocation(location);

    return Scaffold(
      body: widget.child,
      extendBody: true,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(EchoRadii.xl),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                color: EchoColors.canvas.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(EchoRadii.xl),
                boxShadow: EchoShadows.card,
                border: Border.all(color: EchoColors.line.withValues(alpha: 0.6)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(icon: LucideIcons.home, label: 'Today', selected: current == 0, onTap: () => _onTap(0)),
                  _CaptureFab(selected: current == 1, onTap: () => _onTap(1)),
                  _NavItem(icon: LucideIcons.calendarDays, label: 'Memories', selected: current == 2, onTap: () => _onTap(2)),
                  _NavItem(icon: LucideIcons.map, label: 'Map', selected: current == 3, onTap: () => _onTap(3)),
                  _ProfileNav(selected: current == 4, onTap: () => _onTap(4)),
                ],
              ),
            ),
          ),
        ),
      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0, curve: EchoMotion.spring),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? EchoColors.fab : EchoColors.ink.withValues(alpha: 0.55);
    return EchoPressable(
      onTap: onTap,
      scale: 0.9,
      child: AnimatedContainer(
        duration: EchoMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}

class _CaptureFab extends StatelessWidget {
  const _CaptureFab({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: onTap,
      scale: 0.92,
      child: AnimatedContainer(
        duration: EchoMotion.fast,
        curve: EchoMotion.spring,
        margin: const EdgeInsets.only(bottom: 18),
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: EchoColors.fab,
          shape: BoxShape.circle,
          boxShadow: EchoShadows.float,
          border: selected ? Border.all(color: EchoColors.lime, width: 3) : null,
        ),
        child: const Icon(LucideIcons.camera, color: EchoColors.canvas, size: 26),
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(begin: const Offset(1, 1), end: const Offset(1.04, 1.04), duration: 1800.ms, curve: Curves.easeInOut);
  }
}

class _ProfileNav extends StatelessWidget {
  const _ProfileNav({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: onTap,
      scale: 0.9,
      child: AnimatedContainer(
        duration: EchoMotion.fast,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: selected ? EchoColors.fab : EchoColors.line, width: 2),
        ),
        child: const EchoMascot(variant: MascotVariant.icon, size: 28),
      ),
    );
  }
}
