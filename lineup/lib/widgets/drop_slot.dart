import 'package:flutter/material.dart';

/// Present above the item currently being dragged.
class Lifted extends InheritedWidget {
  const Lifted({super.key, required super.child});
  static bool of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<Lifted>() != null;
  @override
  bool updateShouldNotify(Lifted old) => false;
}

/// Finds the hole the list has opened between items and draws a dashed slot in it.
class DropSlotPainter extends CustomPainter {
  DropSlotPainter({
    required Listenable repaint,
    required this.area,
    required this.keys,
    required this.height,
    required this.color,
    required this.fill,
  }) : super(repaint: repaint);

  final GlobalKey area;
  final List<GlobalKey> keys;
  final double height;
  final Color color, fill;

  @override
  void paint(Canvas canvas, Size size) {
    final root = area.currentContext?.findRenderObject();
    if (root is! RenderBox) return;
    final rects = <Rect>[];
    for (final k in keys) {
      final box = k.currentContext?.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) {
        rects.add(box.localToGlobal(Offset.zero, ancestor: root) & box.size);
      }
    }
    rects.sort((a, b) => a.top.compareTo(b.top));

    double? top;
    for (var i = 1; i < rects.length; i++) {
      if (rects[i].top - rects[i - 1].bottom > height * .5) top = rects[i - 1].bottom;
    }
    if (top == null) {
      if (rects.isEmpty) {
        top = 0;
      } else {
        top = rects.first.top > height * .8 ? rects.first.top - height : rects.last.bottom;
      }
    }

    final slot = RRect.fromRectAndRadius(
      Rect.fromLTWH(16, top, size.width - 32, (height - 10).clamp(20, 600)),
      Radius.circular(height > 60 ? 20 : 14),
    );
    canvas.drawRRect(slot, Paint()..color = fill);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final m in (Path()..addRRect(slot)).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 11) {
        canvas.drawPath(m.extractPath(d, d + 6), stroke);
      }
    }
  }

  @override
  bool shouldRepaint(DropSlotPainter old) => true;
}
