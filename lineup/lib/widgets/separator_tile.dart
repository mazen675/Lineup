import 'package:flutter/material.dart';
import '../item.dart';
import '../theme.dart';
import 'drop_slot.dart';

class SeparatorTile extends StatelessWidget {
  const SeparatorTile({
    super.key,
    required this.item,
    required this.selected,
    required this.onSelect,
    required this.onDismiss,
    required this.onEdit,
    required this.onDelete,
  });
  final Item item;
  final bool selected;
  final VoidCallback onSelect, onDismiss, onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final active = selected || Lifted.of(context);
    final lineColor = active ? p.accent : p.muted;

    Widget line(bool left) => Expanded(
          child: Container(
            height: 2.5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(1.25),
              gradient: LinearGradient(
                begin: left ? Alignment.centerLeft : Alignment.centerRight,
                end: left ? Alignment.centerRight : Alignment.centerLeft,
                colors: [lineColor.withValues(alpha: 0), lineColor.withValues(alpha: active ? .9 : .65)],
              ),
            ),
          ),
        );

    Widget action(IconData icon, String label, Color color, VoidCallback onTap) => InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 18, color: color),
              Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: p.muted)),
            ]),
          ),
        );

    return TapRegion(
      onTapOutside: selected ? (_) => onDismiss() : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onSelect,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                Row(children: [
                  line(true),
                  if (item.title.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180),
                      child: Text(
                        item.title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                          color: active ? p.accent : p.text.withValues(alpha: .8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  line(false),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    action(Icons.edit_outlined, 'Title', p.muted, onEdit),
                    action(Icons.delete_outline, 'Delete', p.delete, onDelete),
                  ],
                ]),
                if (selected) ...[
                  const SizedBox(height: 2),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('Hold to move', style: TextStyle(fontSize: 10, color: p.muted.withValues(alpha: .8))),
                  ),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
