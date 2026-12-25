import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'screens/history.dart';
import 'screens/home.dart';
import 'screens/topics.dart';
import 'screens/us.dart';
import 'screens/welcome.dart';
import 'store.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarBrightness: Brightness.light,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  ErrorWidget.builder = (_) => const Material(
        color: Palette.bg,
        child: Center(child: Text('Что-то пошло не так. Перезапустите Созвучие.', style: TextStyle(fontFamily: 'Manrope', color: Palette.muted))),
      );
  final store = await AppStore.load();
  runApp(ConsonanceApp(store: store));
}

class ConsonanceApp extends StatelessWidget {
  const ConsonanceApp({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) => AppScope(
        store: store,
        child: MaterialApp(
          title: 'Созвучие',
          debugShowCheckedModeBanner: false,
          theme: appTheme(),
          home: const RootGate(),
          builder: (context, child) => _Frame(child: child!),
        ),
      );
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          if (c.maxWidth <= 620) return child;
          final h = math.min(c.maxHeight - 40, 900.0);
          return ColoredBox(
            color: const Color(0xFFE9E4DA),
            child: Center(
              child: Container(
                width: 430,
                height: h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(44),
                  boxShadow: [BoxShadow(color: Palette.ink.withValues(alpha: .16), blurRadius: 54, offset: const Offset(0, 22))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(44),
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(size: Size(430, h), padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero, viewInsets: EdgeInsets.zero),
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
      );
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});
  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: store.hasData ? const AppShell(key: ValueKey('shell')) : const WelcomeScreen(key: ValueKey('welcome')),
    );
  }
}

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const _pages = [HomeScreen(), TopicsScreen(), HistoryScreen(), UsScreen()];

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Scaffold(
      backgroundColor: Palette.bg,
      extendBody: true,
      body: WarmCanvas(
        child: Stack(children: [
          Positioned.fill(
            child: IndexedStack(index: store.tab, children: _pages),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: _BottomNav(current: store.tab, onTap: store.goTab, onAdd: () => showNewTopicSheet(context)),
            ),
          ),
        ]),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.current, required this.onTap, required this.onAdd});
  final int current;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  static const _left = [(Icons.home_rounded, 'Главная'), (Icons.chat_bubble_outline_rounded, 'Темы')];
  static const _right = [(Icons.bookmark_border_rounded, 'История'), (Icons.person_outline_rounded, 'Пара')];

  Widget _item(int index, IconData icon, String label) {
    final selected = current == index;
    return Expanded(
      child: Pressable(
        onTap: () => onTap(index),
        scale: .95,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: selected ? Palette.ink : null,
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 20, color: selected ? Palette.surface : Palette.muted),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontFamily: 'Manrope', fontSize: 10.5, fontWeight: selected ? FontWeight.w700 : FontWeight.w600, color: selected ? Palette.surface : Palette.muted)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: Palette.surface,
          border: Border.all(color: Palette.border),
          boxShadow: [
            BoxShadow(color: Palette.ink.withValues(alpha: 0.09), blurRadius: 26, offset: const Offset(0, 10)),
            BoxShadow(color: Palette.ink.withValues(alpha: 0.04), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(children: [
          _item(0, _left[0].$1, _left[0].$2),
          _item(1, _left[1].$1, _left[1].$2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Pressable(
              onTap: onAdd,
              scale: .92,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFE38666), Palette.accentDark]),
                  boxShadow: [BoxShadow(color: Palette.accentDark.withValues(alpha: 0.34), blurRadius: 14, offset: const Offset(0, 6))],
                ),
                child: const Icon(Icons.add_rounded, size: 26, color: Palette.surface),
              ),
            ),
          ),
          _item(2, _right[0].$1, _right[0].$2),
          _item(3, _right[1].$1, _right[1].$2),
        ]),
      );
}
