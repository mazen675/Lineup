import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme.dart';

class Header extends StatelessWidget {
  const Header({
    super.key,
    required this.done,
    required this.total,
    required this.onAddTask,
    required this.onAddSeparator,
    required this.onToggleTheme,
    required this.onClearAll,
  });
  final int done, total;
  final VoidCallback onAddTask, onAddSeparator, onToggleTheme, onClearAll;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final radius = BorderRadius.circular(12);
    // The logo SVG has wide transparent margins. Lay out only the visible
    // wordmark, and let the square canvas overflow around it.
    const logoWidth = 112.0, logoHeight = 48.0, logoCanvas = 190.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(children: [
        Tooltip(
          message: 'Options',
          child: PopupMenuButton<String>(
            offset: const Offset(0, 0),
            color: p.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: p.border)),
            onSelected: (value) {
              if (value == 'theme') onToggleTheme();
              if (value == 'clear') onClearAll();
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'theme',
                child: Row(children: [
                  Icon(p.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined, size: 20, color: p.accent),
                  const SizedBox(width: 12),
                  Text(p.dark ? 'Light mode' : 'Dark mode', style: TextStyle(color: p.text)),
                ]),
              ),
              PopupMenuItem(
                value: 'clear',
                child: Row(children: [
                  Icon(Icons.delete_sweep_outlined, size: 20, color: p.delete),
                  const SizedBox(width: 12),
                  Text('Clear all data', style: TextStyle(color: p.delete)),
                ]),
              ),
            ],
            child: SizedBox(
              width: logoWidth,
              height: logoHeight,
              child: OverflowBox(
                minWidth: logoCanvas,
                maxWidth: logoCanvas,
                minHeight: logoCanvas,
                maxHeight: logoCanvas,
                child: SvgPicture.asset(
                  p.dark ? 'assets/icons/white_lineup.svg' : 'assets/icons/indigo_lineup.svg',
                  semanticsLabel: 'Lineup',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          label: '$done of $total tasks completed',
          child: SizedBox.square(
            dimension: 40,
            child: Stack(fit: StackFit.expand, children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: total == 0 ? 0.0 : done / total),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) =>
                    CircularProgressIndicator(value: v, strokeWidth: 2.5, color: p.accent, backgroundColor: p.border),
              ),
              Padding(
                padding: const EdgeInsets.all(7),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('$done / $total', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.muted)),
                ),
              ),
            ]),
          ),
        ),
        const Spacer(),
        ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: _button(
              tooltip: 'Add separator',
              icon: Icons.vertical_align_center,
              color: p.text,
              onTap: onAddSeparator,
              decoration: BoxDecoration(color: p.card.withValues(alpha: .65), borderRadius: radius, border: Border.all(color: p.border)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _button(
          tooltip: 'Add task',
          icon: Icons.add,
          color: Colors.white,
          onTap: onAddTask,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF635BFF), Color(0xFF4F46E5)]),
            boxShadow: [BoxShadow(color: p.accent.withValues(alpha: .4), blurRadius: 14, offset: const Offset(0, 6))],
          ),
        ),
      ]),
    );
  }

  Widget _button({required String tooltip, required IconData icon, required Color color, required VoidCallback onTap, required BoxDecoration decoration}) =>
      Tooltip(
        message: tooltip,
        child: DecoratedBox(
          decoration: decoration,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: SizedBox.square(dimension: 44, child: Icon(icon, color: color)),
            ),
          ),
        ),
      );
}
