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
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarBrightness: Brightness.light, statusBarIconBrightness: Brightness.dark, systemNavigationBarColor: Colors.transparent, systemNavigationBarIconBrightness: Brightness.dark));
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
          title: 'Consonance',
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
            color: const Color(0xFFEDE7E1),
            child: Center(
              child: Container(
                width: 430,
                height: h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(46),
                  boxShadow: [BoxShadow(color: Palette.ink.withValues(alpha: .18), blurRadius: 60, offset: const Offset(0, 24)), BoxShadow(color: Palette.lilac.withValues(alpha: .12), blurRadius: 80, spreadRadius: 10)],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(46),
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
      duration: const Duration(milliseconds: 500),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: store.hasData ? const AppShell(key: ValueKey('shell')) : const WelcomeScreen(key: ValueKey('welcome')),
    );
  }
}

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    const pages = [HomeScreen(), TopicsScreen(), HistoryScreen(), UsScreen()];
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: AuroraBackground(
        child: Stack(children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 360),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: SlideTransition(position: Tween(begin: const Offset(0, .025), end: Offset.zero).animate(anim), child: child)),
              child: KeyedSubtree(key: ValueKey(store.tab), child: pages[store.tab]),
            ),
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

  static const left = [(Icons.home_rounded, 'Главная'), (Icons.forum_rounded, 'Темы')];
  static const right = [(Icons.favorite_rounded, 'История'), (Icons.people_alt_rounded, 'Мы')];

  Widget _item(BuildContext context, int index, IconData icon, String label) {
    final selected = current == index;
    return Expanded(
      child: Pressable(
        onTap: () => onTap(index),
        scale: .96,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: selected ? Palette.ink : null,
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 21, color: selected ? Colors.white : Palette.muted),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontFamily: 'Manrope', fontSize: 10.5, fontWeight: selected ? FontWeight.w800 : FontWeight.w600, color: selected ? Colors.white : Palette.muted)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Glass(
        radius: 32,
        blur: 28,
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
        child: Row(children: [
          _item(context, 0, left[0].$1, left[0].$2),
          _item(context, 1, left[1].$1, left[1].$2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Pressable(
              onTap: onAdd,
              scale: .93,
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Palette.ink,
                  boxShadow: [BoxShadow(color: Palette.ink.withValues(alpha: .24), blurRadius: 18, offset: const Offset(0, 8))],
                ),
                child: const Icon(Icons.add_rounded, size: 28, color: Colors.white),
              ),
            ),
          ),
          _item(context, 2, right[0].$1, right[0].$2),
          _item(context, 3, right[1].$1, right[1].$2),
        ]),
      );
}
