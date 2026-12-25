import 'package:flutter/material.dart';
import '../art.dart';
import '../store.dart';
import '../ui.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _pages = PageController();
  final _name = TextEditingController();
  final _partner = TextEditingController();
  final _code = TextEditingController();
  int _slide = 0;
  bool _authStep = false;
  bool _joinMode = false;
  bool _busy = false;
  String? _error;

  static const _slides = [
    ('Ближе друг к другу', 'Тихое пространство для двоих'),
    ('Слышать без спешки', 'ИИ помогает понять друг друга'),
    ('Беречь важное', 'Договорённости всегда под рукой'),
  ];

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    _partner.dispose();
    _code.dispose();
    super.dispose();
  }

  void _nextSlide() {
    if (_slide < _slides.length - 1) {
      _pages.nextPage(duration: const Duration(milliseconds: 340), curve: Curves.easeOutCubic);
    } else {
      setState(() => _authStep = true);
    }
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Введите ваше имя');
      return;
    }
    if (_joinMode && _code.text.trim().length < 4) {
      setState(() => _error = 'Введите код пары');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final store = AppScope.read(context);
    if (_joinMode) {
      await store.joinCouple(name, _code.text);
    } else {
      await store.createAccount(name, partnerName: _partner.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.read(context);
    return Scaffold(
      backgroundColor: Palette.bg,
      body: WarmCanvas(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 18, 4),
              child: Row(children: [
                const AppLogo(size: 34),
                const SizedBox(width: 10),
                const Text('Созвучие', style: TextStyle(fontFamily: 'Cormorant', fontSize: 22, fontWeight: FontWeight.w700, color: Palette.ink, letterSpacing: -0.3)),
                const Spacer(),
                Pressable(
                  onTap: _authStep ? () => setState(() => _authStep = false) : () => store.loadDemo(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Text(_authStep ? 'Назад' : 'Демо', style: const TextStyle(fontFamily: 'Manrope', fontSize: 13.5, fontWeight: FontWeight.w700, color: Palette.muted)),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 340),
                switchInCurve: Curves.easeOutCubic,
                child: _authStep ? _accountView(context, store) : _onboardingView(context, store),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _onboardingView(BuildContext context, AppStore store) => Column(
        key: const ValueKey('intro'),
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _slide = i),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CoupleSceneArt(size: 230, variant: i),
                  const SizedBox(height: 24),
                  Text(_slides[i].$1, textAlign: TextAlign.center, style: Theme.of(context).textTheme.displayMedium),
                  const SizedBox(height: 8),
                  Text(_slides[i].$2, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                ]),
              ),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _slides.length; i++) ...[
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: i == _slide ? 24 : 7,
                height: 7,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: i == _slide ? Palette.accent : Palette.border),
              ),
              if (i < _slides.length - 1) const SizedBox(width: 7),
            ],
          ]),
          const SizedBox(height: 24),
          Pressable(
            onTap: _nextSlide,
            scale: .93,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2D2B28), Palette.ink]),
                boxShadow: [BoxShadow(color: Palette.ink.withValues(alpha: .22), blurRadius: 18, offset: const Offset(0, 8))],
              ),
              child: const Icon(Icons.arrow_forward_rounded, color: Palette.surface, size: 24),
            ),
          ),
          const SizedBox(height: 12),
          Pressable(
            onTap: () => store.loadDemo(),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text('Посмотреть демо', style: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w600, color: Palette.muted)),
            ),
          ),
          const SizedBox(height: 12),
        ],
      );

  Widget _accountView(BuildContext context, AppStore store) => SingleChildScrollView(
        key: const ValueKey('auth'),
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
        child: Column(children: [
          const CoupleSceneArt(size: 136, variant: 0),
          const SizedBox(height: 12),
          Text('Ваш аккаунт', textAlign: TextAlign.center, style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 32)),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Pill('Создать пару', selected: !_joinMode, onTap: () => setState(() => _joinMode = false)),
            const SizedBox(width: 8),
            Pill('Есть код пары', selected: _joinMode, color: Palette.sage, onTap: () => setState(() => _joinMode = true)),
          ]),
          const SizedBox(height: 16),
          SurfaceCard(
            radius: 26,
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              WarmField(controller: _name, hint: 'Например, Аня', label: 'Ваше имя', textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.next),
              const SizedBox(height: 12),
              if (_joinMode)
                WarmField(controller: _code, hint: 'Например, K7M-492', label: 'Код пары от партнёра', textCapitalization: TextCapitalization.characters, textInputAction: TextInputAction.done, onSubmitted: (_) => _submit())
              else
                WarmField(controller: _partner, hint: 'Например, Максим (необязательно)', label: 'Имя партнёра', textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.done, onSubmitted: (_) => _submit()),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10, left: 4),
                  child: Align(alignment: Alignment.centerLeft, child: Text(_error!, style: const TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w600, color: Palette.danger))),
                ),
              const SizedBox(height: 16),
              PrimaryButton(label: _joinMode ? 'Присоединиться' : 'Начать', icon: Icons.arrow_forward_rounded, accent: true, busy: _busy, onTap: _submit),
            ]),
          ),
          const SizedBox(height: 10),
          Pressable(
            onTap: () => store.loadDemo(),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text('Посмотреть демо', style: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w600, color: Palette.muted)),
            ),
          ),
        ]),
      );
}
