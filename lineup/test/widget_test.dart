import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lineup/home_screen.dart';
import 'package:lineup/item.dart';
import 'package:lineup/store.dart';
import 'package:lineup/theme.dart';
import 'package:lineup/widgets/separator_tile.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Widget buildApp(TodoStore store, {ThemeMode themeMode = ThemeMode.light, VoidCallback? onToggleTheme}) => MaterialApp(
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeMode,
      home: HomeScreen(store: store, onToggleTheme: onToggleTheme ?? () {}),
    );

void main() {
  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

  testWidgets('header shows the lineup SVG instead of the Tasks label', (tester) async {
    await tester.pumpWidget(buildApp(TodoStore(), themeMode: ThemeMode.dark));
    await tester.pumpAndSettle();

    expect(find.text('Tasks'), findsNothing);
    expect(find.bySemanticsLabel('Lineup'), findsOneWidget);
    expect(tester.getSize(find.bySemanticsLabel('Lineup')).width, closeTo(190, 0.1));
    expect(tester.getSize(find.bySemanticsLabel('Lineup')).height, closeTo(190, 0.1));
  });

  testWidgets('header fits on narrow screens', (tester) async {
    tester.view.physicalSize = const Size(960, 1920); // 320x640 logical at 3x DPR
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(buildApp(TodoStore()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('logo menu toggles theme and clears all data', (tester) async {
    final store = TodoStore()..add(ItemType.task, title: 'Task');
    var toggled = false;
    await tester.pumpWidget(buildApp(store, onToggleTheme: () => toggled = !toggled));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Options'));
    await tester.pumpAndSettle();
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('Clear all data'), findsOneWidget);
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    expect(toggled, isTrue);

    await tester.tap(find.byTooltip('Options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear all data'));
    await tester.pumpAndSettle();
    expect(find.text('Clear all data?'), findsOneWidget);
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(store.items, isEmpty);
  });

  testWidgets('tapping a selected separator closes its options', (tester) async {
    final store = TodoStore()..add(ItemType.separator, title: 'Section');
    await tester.pumpWidget(buildApp(store));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SeparatorTile));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Hold to move'), findsOneWidget);

    await tester.tap(find.byType(SeparatorTile));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Hold to move'), findsNothing);
  });

  testWidgets('separator has no drag handle and can be reordered by holding it', (tester) async {
    final store = TodoStore()
      ..add(ItemType.task, title: 'First task')
      ..add(ItemType.separator, title: 'Section A')
      ..add(ItemType.task, title: 'Second task');
    // add() inserts at the top, so the separator starts at index 1.
    await tester.pumpWidget(buildApp(store));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.drag_indicator), findsNWidgets(2));
    expect(find.text('SECTION A'), findsOneWidget);
    expect(find.text('Hold to move'), findsNothing);

    final gesture = await tester.startGesture(tester.getCenter(find.text('SECTION A')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 160));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 160));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(store.items.indexWhere((i) => i.type == ItemType.separator), isNot(1));
  });

  testWidgets('separator title dialog shows a live preview and saves', (tester) async {
    final store = TodoStore()..add(ItemType.separator);
    await tester.pumpWidget(buildApp(store));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SeparatorTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();

    expect(find.text('Separator title'), findsWidgets);
    expect(find.text('PREVIEW'), findsOneWidget);
    expect(find.text('Save title'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'My section');
    await tester.pump();
    await tester.tap(find.text('Save title'));
    await tester.pumpAndSettle();

    expect(store.items.single.title, 'My section');
  });

  testWidgets('editor buttons stay above the system nav bar', (tester) async {
    // Test view uses a 3x device pixel ratio, so 144 physical px = 48 logical px.
    tester.view.padding = const FakeViewPadding(bottom: 144);
    addTearDown(tester.view.resetPadding);
    await tester.pumpWidget(buildApp(TodoStore()));
    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();

    expect(tester.getBottomLeft(find.byType(FilledButton)).dy, lessThanOrEqualTo(600 - 48));
  });

  testWidgets('task editor validates title and saves details', (tester) async {
    final store = TodoStore();
    await tester.pumpWidget(buildApp(store));
    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();

    expect(find.text('New task'), findsOneWidget);
    await tester.tap(find.text('Add task'));
    await tester.pump();
    expect(find.text('Enter a title for the task.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Buy milk');
    await tester.enterText(find.byType(TextField).last, 'Two gallons');
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();

    expect(store.items.single.title, 'Buy milk');
    expect(store.items.single.details, 'Two gallons');
  });
}
