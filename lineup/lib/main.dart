import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = TodoStore();
  await store.load();
  runApp(TodoApp(store: store));
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key, required this.store});
  final TodoStore store;
  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  static const _themeKey = 'theme_mode';
  final _prefs = SharedPreferencesAsync();
  ThemeMode _mode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final saved = await _prefs.getString(_themeKey);
      if (!mounted) return;
      if (saved == 'light' || saved == 'dark') {
        setState(() => _mode = saved == 'dark' ? ThemeMode.dark : ThemeMode.light);
      }
    } catch (e) {
      debugPrint('Could not load theme: $e');
    }
  }

  ThemeMode get _effectiveMode => _mode == ThemeMode.system
      ? (WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light)
      : _mode;

  void _toggleTheme() {
    final next = _effectiveMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setState(() => _mode = next);
    _prefs.setString(_themeKey, next.name).catchError((Object e) => debugPrint('Could not save theme: $e'));
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Tasks',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: _mode,
        home: HomeScreen(store: widget.store, onToggleTheme: _toggleTheme),
      );
}
