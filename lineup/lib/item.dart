enum ItemType { task, separator }

class Item {
  Item({required this.id, required this.type, this.title = '', this.details, this.isDone = false, this.order = 0});
  final String id;
  final ItemType type;
  String title;
  String? details;
  bool isDone;
  int order;

  bool get isTask => type == ItemType.task;
  bool get hasDetails => details?.isNotEmpty ?? false;

  Map<String, dynamic> toJson() =>
      {'id': id, 'type': type.name, 'title': title, 'details': details, 'isDone': isDone, 'order': order};

  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id: j['id'] as String,
        type: ItemType.values.byName(j['type'] as String),
        title: j['title'] as String? ?? '',
        details: j['details'] as String?,
        isDone: j['isDone'] as bool? ?? false,
        order: j['order'] as int? ?? 0,
      );
}
