import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'item.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets/drop_slot.dart';
import 'widgets/editor_sheet.dart';
import 'widgets/header.dart';
import 'widgets/separator_tile.dart';
import 'widgets/task_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store, required this.onToggleTheme});
  final TodoStore store;
  final VoidCallback onToggleTheme;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  final _expanded = <String>{};
  final _keys = <String, GlobalKey>{};
  final _area = GlobalKey();
  String? _selected, _dragging;
  double _dragHeight = 0;
  TodoStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(vsync: this, duration: const Duration(seconds: 1));
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _startDrag(int index) {
    final id = store.items[index].id;
    final box = _keys[id]?.currentContext?.findRenderObject() as RenderBox?;
    HapticFeedback.selectionClick();
    setState(() {
      _dragging = id;
      _dragHeight = box?.size.height ?? 0;
    });
    _ticker.repeat();
  }

  void _endDrag() {
    if (_dragging == null) return;
    _ticker.stop();
    setState(() => _dragging = null);
  }

  Future<void> _edit(Item item) async {
    final result = await showEditor(context, type: item.type, title: item.title, details: item.details);
    if (result != null && mounted) store.edit(item, result.title, result.details);
  }

  Future<void> _addTask() async {
    final result = await showEditor(context, type: ItemType.task, isNew: true);
    if (result != null) store.add(ItemType.task, title: result.title, details: result.details);
  }

  void _delete(Item item) {
    final index = store.remove(item);
    if (index < 0) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        persist: false,
        content: Text(item.isTask ? 'Task deleted' : 'Separator deleted'),
        action: SnackBarAction(label: 'Undo', onPressed: () => store.restore(item, index)),
      ));
  }

  Future<void> _confirmClearAll() async {
    final p = Palette.of(context);
    final clear = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: p.border)),
        title: Text('Clear all data?', style: TextStyle(fontWeight: FontWeight.w700, color: p.text)),
        content: Text('This will delete all tasks and separators.', style: TextStyle(color: p.muted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: p.muted)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: p.delete),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (clear != true || !mounted) return;
    _endDrag();
    store.clear();
    setState(() {
      _selected = null;
      _expanded.clear();
      _keys.clear();
    });
  }

  Widget _tile(int index) {
    final item = store.items[index];
    final p = Palette.of(context);
    final child = item.isTask
        ? TaskCard(
            item: item,
            index: index,
            expanded: _expanded.contains(item.id),
            onTap: () => setState(() {
              _selected = null;
              if (!_expanded.remove(item.id)) _expanded.add(item.id);
            }),
            onToggle: () => store.toggle(item),
            onEdit: () => _edit(item),
            onDelete: () => _delete(item),
          )
        : ReorderableDelayedDragStartListener(
            index: index,
            child: SeparatorTile(
              item: item,
              selected: _selected == item.id,
              onSelect: () => setState(() => _selected = _selected == item.id ? null : item.id),
              onDismiss: () {
                if (_selected == item.id) setState(() => _selected = null);
              },
              onEdit: () => _edit(item),
              onDelete: () => _delete(item),
            ),
          );

    return KeyedSubtree(
      key: ValueKey(item.id),
      child: Padding(
        key: _keys.putIfAbsent(item.id, GlobalKey.new),
        padding: const EdgeInsets.only(bottom: 10),
        child: Dismissible(
          key: ValueKey('swipe_${item.id}'),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _delete(item),
          background: Container(
            margin: EdgeInsets.symmetric(vertical: item.isTask ? 0 : 3),
            padding: const EdgeInsets.only(right: 20),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(color: p.delete, borderRadius: BorderRadius.circular(item.isTask ? 20 : 12)),
            child: Icon(Icons.delete_outline, color: Colors.white, size: item.isTask ? 24 : 18),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(children: [
        Positioned(
          top: -180,
          left: -80,
          right: -80,
          height: 420,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(colors: [
                  p.accent.withValues(alpha: p.dark ? .12 : .10),
                  p.accent.withValues(alpha: 0),
                ]),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) => Column(children: [
              Header(
                done: store.done,
                total: store.total,
                onAddTask: _addTask,
                onAddSeparator: () => store.add(ItemType.separator),
                onToggleTheme: widget.onToggleTheme,
                onClearAll: _confirmClearAll,
              ),
              Expanded(child: store.items.isEmpty ? _empty(p) : _list(p)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _empty(Palette p) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.checklist_rounded, size: 48, color: p.accent),
          const SizedBox(height: 12),
          Text('No tasks yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.text)),
          const SizedBox(height: 4),
          Text('Tap + to add your first one.', style: TextStyle(color: p.muted)),
        ]),
      );

  Widget _list(Palette p) => Listener(
        onPointerCancel: (_) => _endDrag(),
        child: Stack(key: _area, children: [
          if (_dragging != null)
            Positioned.fill(
              child: CustomPaint(
                painter: DropSlotPainter(
                  repaint: _ticker,
                  area: _area,
                  keys: [
                    for (final i in store.items)
                      if (i.id != _dragging) _keys[i.id]!
                  ],
                  height: _dragHeight,
                  color: p.activeBorder,
                  fill: p.accent.withValues(alpha: .05),
                ),
              ),
            ),
          ReorderableListView.builder(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 96 + MediaQuery.paddingOf(context).bottom),
            buildDefaultDragHandles: false,
            itemCount: store.items.length,
            itemBuilder: (_, i) => _tile(i),
            onReorderStart: _startDrag,
            onReorderEnd: (_) => _endDrag(),
            onReorder: store.reorder,
            proxyDecorator: (child, _, animation) => AnimatedBuilder(
              animation: animation,
              builder: (_, _) => Material(
                type: MaterialType.transparency,
                child: Transform.rotate(angle: -.02 * animation.value, child: Lifted(child: child)),
              ),
            ),
          ),
        ]),
      );
}
