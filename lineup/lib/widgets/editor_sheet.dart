import 'package:flutter/material.dart';
import '../item.dart';
import '../theme.dart';
import 'separator_tile.dart';

typedef EditResult = ({String title, String? details});

Future<EditResult?> showEditor(BuildContext context,
        {required ItemType type, bool isNew = false, String title = '', String? details}) =>
    showModalBottomSheet<EditResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Palette.of(context).card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _Editor(type: type, isNew: isNew, title: title, details: details),
    );

class _Editor extends StatefulWidget {
  const _Editor({required this.type, required this.isNew, required this.title, this.details});
  final ItemType type;
  final bool isNew;
  final String title;
  final String? details;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final _title = TextEditingController(text: widget.title);
  late final _details = TextEditingController(text: widget.details);
  final _detailsFocus = FocusNode();
  String? _error;
  bool get isTask => widget.type == ItemType.task;

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    _detailsFocus.dispose();
    super.dispose();
  }

  void _save() {
    if (isTask && _title.text.trim().isEmpty) {
      setState(() => _error = 'Enter a title for the task.');
      return;
    }
    Navigator.pop<EditResult>(context, (title: _title.text.trim(), details: isTask ? _details.text : null));
  }

  InputDecoration _decoration(Palette p,
          {required String labelText, String? helperText, String? errorText, Widget? suffix}) =>
      InputDecoration(
        labelText: labelText,
        helperText: helperText,
        errorText: errorText,
        suffixIcon: suffix,
        filled: true,
        fillColor: p.sunken,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.accent, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.delete)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.delete, width: 1.5)),
      );

  Widget _header(Palette p) {
    final heading = isTask
        ? (widget.isNew ? 'New task' : 'Edit task')
        : 'Separator title';
    final subtitle = isTask
        ? (widget.isNew ? 'Add something to your list' : 'Update the title or details')
        : 'Name a section, or leave it blank for a plain line';
    return Row(children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: p.tint,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.accent.withValues(alpha: .25)),
        ),
        child: Icon(
          isTask
              ? (widget.isNew ? Icons.add_task_rounded : Icons.edit_note_rounded)
              : Icons.vertical_align_center_rounded,
          size: 22,
          color: p.accent,
        ),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(heading, style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700, color: p.text)),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(fontSize: 13, color: p.muted)),
      ])),
    ]);
  }

  Widget _preview(Palette p) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PREVIEW', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.4, color: p.muted)),
        const SizedBox(height: 8),
        IgnorePointer(
          child: SeparatorTile(
            item: Item(id: '', type: ItemType.separator, title: _title.text.trim()),
            selected: false,
            onSelect: () {},
            onDismiss: () {},
            onEdit: () {},
            onDelete: () {},
          ),
        ),
      ]);

  Widget _actions(Palette p) => Row(children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: p.muted,
              side: BorderSide(color: p.border),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: _save,
            icon: Icon(isTask && widget.isNew ? Icons.add_rounded : Icons.check_rounded, size: 18),
            label: Text(isTask ? (widget.isNew ? 'Add task' : 'Save changes') : 'Save title'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomInset),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _header(p),
        const SizedBox(height: 20),
        TextField(
          controller: _title,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: isTask ? TextInputAction.next : TextInputAction.done,
          onSubmitted: (_) => isTask ? _detailsFocus.requestFocus() : _save(),
          onChanged: (_) => setState(() => _error = null),
          decoration: _decoration(
            p,
            labelText: isTask ? 'Task title' : 'Separator title',
            errorText: _error,
            suffix: _title.text.isEmpty
                ? null
                : IconButton(
                    icon: Icon(Icons.close_rounded, size: 18, color: p.muted),
                    tooltip: 'Clear',
                    onPressed: () => _title.clear(),
                  ),
          ),
        ),
        if (isTask) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _details,
            focusNode: _detailsFocus,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: _decoration(
              p,
              labelText: 'Details (optional)',
              helperText: 'Tap the task to view or edit its details.',
              suffix: _details.text.isEmpty
                  ? null
                  : IconButton(
                      icon: Icon(Icons.close_rounded, size: 18, color: p.muted),
                      tooltip: 'Clear',
                      onPressed: () => _details.clear(),
                    ),
            ),
          ),
        ] else ...[
          const SizedBox(height: 16),
          _preview(p),
        ],
        const SizedBox(height: 20),
        _actions(p),
      ]),
    );
  }
}
