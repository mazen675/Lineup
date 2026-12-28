import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Palette {
  Palette.of(BuildContext c) : dark = Theme.of(c).brightness == Brightness.dark;
  final bool dark;
  Color _p(int l, int d) => Color(dark ? d : l);

  Color get bg => _p(0xFFF3F5F9, 0xFF0C0E13);
  Color get card => _p(0xFFFFFFFF, 0xFF161922);
  Color get sunken => _p(0xFFEBEDF2, 0xFF12141B);
  Color get border => _p(0xFFE5E7EB, 0xFF2A2F3E);
  Color get text => _p(0xFF0F172A, 0xFFF3F4F6);
  Color get muted => _p(0xFF64748B, 0xFF9CA3AF);
  Color get accent => _p(0xFF635BFF, 0xFF7C73FF);
  Color get activeBorder => _p(0xFFC7D2FE, 0xFF7C73FF);
  Color get tint => _p(0xFFEEF0FF, 0xFF1F2038);
  Color get delete => _p(0xFFEF4444, 0xFFF87171);

  List<BoxShadow> get shadow => [
        BoxShadow(color: Colors.black.withValues(alpha: dark ? .25 : .04), blurRadius: 3, offset: const Offset(0, 1)),
        BoxShadow(color: Colors.black.withValues(alpha: dark ? .2 : .05), blurRadius: 16, offset: const Offset(0, 6)),
      ];
}

ThemeData buildTheme(Brightness b) {
  final base = ThemeData(
    brightness: b,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF635BFF), brightness: b),
  );
  return base.copyWith(textTheme: GoogleFonts.interTextTheme(base.textTheme));
}
