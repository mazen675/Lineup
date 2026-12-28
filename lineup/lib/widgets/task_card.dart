import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../item.dart';
import '../theme.dart';
import 'drop_slot.dart';

class DragHandle extends StatelessWidget {
  const DragHandle({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ReorderableDragStartListener(
      index: index,
      child: Container(
        width: 44,
        height: 36,
        color: Colors.transparent,
        child: Icon(Icons.drag_indicator, size: 20, color: Lifted.of(context) ? p.accent : p.muted.withValues(alpha: .5)),
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.item,
    required this.index,
    required this.expanded,
    required this.onTap,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });
  final Item item;
  final int index;
  final bool expanded;
  final VoidCallback onTap, onToggle, onEdit, onDelete;

  Future<void> _menu(BuildContext context) async {
    HapticFeedback.mediumImpact();
    final p = Palette.of(context);
    final box = context.findRenderObject()! as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final anchor = box.localToGlobal(Offset(box.size.width, box.size.height + 4), ancestor: overlay);
    PopupMenuItem<String> entry(String label, IconData icon, Color color) => PopupMenuItem(
          value: label,
          child: Row(children: [Icon(icon, size: 20, color: color), const SizedBox(width: 12), Text(label, style: TextStyle(color: color))]),
        );
    final choice = await showMenu<String>(
      context: context,
      color: p.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: p.border)),
      constraints: const BoxConstraints(minWidth: 160),
      position: RelativeRect.fromLTRB(anchor.dx - 160, anchor.dy, overlay.size.width - anchor.dx, 0),
      items: [entry('Edit', Icons.edit_outlined, p.text), entry('Delete', Icons.delete_outline, p.delete)],
    );
    if (choice == 'Edit') onEdit();
    if (choice == 'Delete') onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final lifted = Lifted.of(context);
    final radius = BorderRadius.circular(20);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: lifted ? p.tint : (item.isDone ? p.sunken : p.card),
        borderRadius: radius,
        border: Border.all(color: lifted ? p.accent : (expanded ? p.activeBorder : p.border), width: lifted || expanded ? 1.5 : 1),
        boxShadow: item.isDone && !lifted ? null : p.shadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          onLongPress: () => _menu(context),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
                child: Row(children: [
                  DragHandle(index: index),
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: p.text.withValues(alpha: item.isDone ? .45 : 1),
                        decoration: item.isDone ? TextDecoration.lineThrough : null,
                        decorationColor: p.text.withValues(alpha: .45),
                      ),
                    ),
                  ),
                  if (item.hasDetails)
                    AnimatedRotation(
                      turns: expanded ? .5 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(Icons.keyboard_arrow_down, size: 20, color: p.muted),
                    ),
                  Checkbox(
                    value: item.isDone,
                    onChanged: (_) => onToggle(),
                    semanticLabel: item.title,
                    activeColor: p.accent,
                    checkColor: Colors.white,
                    side: BorderSide(color: p.muted.withValues(alpha: .5), width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ]),
              ),
              if (expanded) ...[
                Divider(height: 1, indent: 16, endIndent: 16, color: p.border),
                InkWell(
                  onTap: item.hasDetails ? onTap : onEdit,
                  onLongPress: () => _menu(context),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(item.details ?? 'Add details',
                          style: TextStyle(height: 1.45, color: item.hasDetails ? p.muted : p.accent)),
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
