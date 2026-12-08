// Маркетинговые скриншоты для App Store: настоящие экраны приложения в
// рамке телефона с заголовком, на русском и английском.
// Снимает в симуляторе iPhone 17 Pro Max (экран 6.9″, 1320×2868): там
// настоящие шрифты iOS. App Store сам уменьшает кадры для других iPhone.
//
// Симулятор не может писать в папки на Рабочем столе, поэтому кадры
// сначала сохраняются во временную папку:
//
// flutter test integration_test/store_shots_test.dart \
//   -d "iPhone 17 Pro Max" --dart-define=STORE_DIR=/tmp/nosmoke-store
// cp -R /tmp/nosmoke-store/ store/screenshots/
//
// В STORE_DIR/<язык>/ — готовые кадры, в raw/ — экраны без рамки.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/features/diary/domain/craving_entry.dart';
import 'package:nosmoke/features/profile/domain/profile.dart';
import 'package:nosmoke/features/progress/presentation/share_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/helpers/fakes.dart';

// Логический размер 6.9″ iPhone; снимок в 3 раза больше: 1320×2868.
const _w = 440.0;
const _h = 956.0;
const _dpr = 3.0;

const _storeDir = String.fromEnvironment('STORE_DIR');

const _paper = Color(0xFFFBF8F4);
const _ink = Color(0xFF1C1B1A);
const _inkSoft = Color(0xFF6B655E);
const _red = Color(0xFFE3112B);
const _night = Color(0xFF110F0E);

/// Один кадр стора: какой экран снять и что написать над ним.
/// В заголовке *звёздочками* выделено слово, которое красится акцентом.
class _Frame {
  const _Frame(this.id, this.title, this.sub, {this.style = _Style.paper});
  final String id;
  final String title;
  final String sub;
  final _Style style;
}

enum _Style { paper, red, night }

class _Lang {
  const _Lang({
    required this.code,
    required this.currency,
    required this.packPrice,
    required this.motivation,
    required this.tabs,
    required this.frames,
    required this.notes,
    required this.sos,
  });
  final String code;
  final String currency;
  final double packPrice;
  final String motivation;

  /// Подписи вкладок: главная, дневник, здоровье.
  final List<String> tabs;
  final List<_Frame> frames;
  final List<String> notes;

  /// Подпись кнопки SOS на главной.
  final String sos;
}

const _ru = _Lang(
  code: 'ru',
  currency: '₽',
  packPrice: 250,
  motivation: 'Хочу играть с дочерью и бегать по утрам',
  tabs: ['Главная', 'Дневник', 'Здоровье'],
  sos: 'Хочу курить — помогите',
  notes: ['Стресс на работе', 'После кофе', 'Друзья курили', ''],
  frames: [
    _Frame(
      'home',
      'Каждый день без сигарет *на счету*',
      'Дни, сэкономленные деньги и не выкуренные сигареты',
    ),
    _Frame(
      'sos',
      'Тянет курить? *Жми SOS*',
      '5 минут: дыхание, чем отвлечься и твоя причина бросить',
      style: _Style.red,
    ),
    _Frame(
      'health',
      'Тело *восстанавливается* уже через 20 минут',
      'Что меняется в организме день за днём',
    ),
    _Frame(
      'patterns',
      'Узнай, *что* тянет тебя к сигарете',
      'Дневник тяги находит триггеры и опасные часы',
    ),
    _Frame(
      'helper',
      'Помоги *близкому* бросить',
      'Сколько стоят сигареты и как говорить без давления',
    ),
    _Frame(
      'share',
      'Делись *победами*',
      'Карточка прогресса для сторис и чатов',
      style: _Style.night,
    ),
  ],
);

const _en = _Lang(
  code: 'en',
  currency: r'$',
  packPrice: 12,
  motivation: 'Play with my daughter and run in the mornings',
  tabs: ['Home', 'Diary', 'Health'],
  sos: 'I want to smoke — help',
  notes: ['Stress at work', 'After coffee', 'Friends were smoking', ''],
  frames: [
    _Frame(
      'home',
      'Every smoke-free day *counts*',
      'Days, money saved and cigarettes not smoked',
    ),
    _Frame(
      'sos',
      'Craving? *Hit SOS*',
      '5 minutes of breathing, distractions and your reason to quit',
      style: _Style.red,
    ),
    _Frame(
      'health',
      'Your body starts to *heal* in 20 minutes',
      'See what changes in your body, day by day',
    ),
    _Frame(
      'patterns',
      'Learn *what* makes you crave',
      'Your craving diary finds triggers and risky hours',
    ),
    _Frame(
      'helper',
      'Help *someone you love* quit',
      'What smoking costs them and how to talk without pressure',
    ),
    _Frame(
      'share',
      'Share your *wins*',
      'A progress card for stories and chats',
      style: _Style.night,
    ),
  ],
);

/// Заголовки — PT Sans из приложения (кириллица и латиница).
Future<void> _loadFonts() async {
  await (FontLoader('StoreHead')
        ..addFont(rootBundle.load('assets/fonts/PT_Sans-Web-Bold.ttf'))
        ..addFont(rootBundle.load('assets/fonts/PT_Sans-Web-Regular.ttf')))
      .load();
}

Map<String, Object> _prefs(_Lang lang, {required bool onboarded}) {
  if (!onboarded) return {};
  final now = DateTime.now();
  final profile = Profile(
    cigsPerDay: 20,
    packPrice: lang.packPrice,
    cigsPerPack: 20,
    yearsSmoking: 8,
    triggers: const {Trigger.coffee, Trigger.stress},
    motivations: const {Motivation.health},
    motivationText: lang.motivation,
    quitMode: QuitMode.cold,
    quitDate: DateTime(now.year, now.month, now.day - 47, 8, 30),
    currency: lang.currency,
  );
  // Тяга по будням утром с кофе, по пятницам и субботам вечером с
  // алкоголем, иногда днём от стресса — чтобы аналитике было что показать.
  final entries = <CravingEntry>[];
  for (var d = 0; d < 21; d++) {
    final day = DateTime(now.year, now.month, now.day - d);
    final wd = day.weekday;
    void add(int hour, Trigger t, int intensity, bool overcame) => entries.add(
      CravingEntry(
        id: 'e${entries.length}',
        at: DateTime(day.year, day.month, day.day, hour, (d * 13) % 60),
        trigger: t,
        intensity: intensity,
        overcame: overcame,
        note: lang.notes[entries.length % lang.notes.length],
      ),
    );
    if (wd <= 5) add(8, Trigger.coffee, 3 + d % 2, d % 6 != 4);
    if (wd == 5 || wd == 6) add(22, Trigger.alcohol, 4, d % 3 != 0);
    if (wd == 5) add(20, Trigger.stress, 4, true);
    if (wd == 3 && d < 14) add(14, Trigger.stress, 3, true);
  }
  return {
    'profile_v1': profile.encode(),
    'relapses_v1': jsonEncode([]),
    'diary_v1': jsonEncode([for (final e in entries) e.toJson()]),
  };
}

/// Заголовок, где *слово* выделено акцентом.
List<TextSpan> _spans(String s, Color base, Color accent) {
  final parts = s.split('*');
  return [
    for (var i = 0; i < parts.length; i++)
      TextSpan(
        text: parts[i],
        style: TextStyle(color: i.isOdd ? accent : base),
      ),
  ];
}

class _StoreFrame extends StatelessWidget {
  const _StoreFrame({required this.frame, required this.shot, this.card});
  final _Frame frame;
  final ui.Image shot;

  /// Если задано — вместо телефона крупно показывается этот кусок снимка
  /// (карточка прогресса), в логических точках экрана.
  final Rect? card;

  @override
  Widget build(BuildContext context) {
    final (bg, ink, soft, accent) = switch (frame.style) {
      _Style.paper => (_paper, _ink, _inkSoft, _red),
      _Style.red => (
        _red,
        const Color(0xFFFFFFFF),
        const Color(0xEEFFFFFF),
        const Color(0xFF1C1B1A),
      ),
      _Style.night => (
        _night,
        const Color(0xFFF5F1EC),
        const Color(0xFFA09A92),
        const Color(0xFFFF453A),
      ),
    };
    const phoneW = _w * 0.80;
    const bezel = 9.0;
    const radius = 54.0;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: _w,
        height: _h,
        color: bg,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: 30,
              right: 30,
              top: 64,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(children: _spans(frame.title, ink, accent)),
                    style: const TextStyle(
                      fontFamily: 'StoreHead',
                      fontWeight: FontWeight.w700,
                      fontSize: 40,
                      height: 1.08,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    frame.sub,
                    style: TextStyle(
                      fontFamily: 'StoreHead',
                      fontSize: 19,
                      height: 1.3,
                      color: soft,
                    ),
                  ),
                ],
              ),
            ),
            if (card != null)
              _bigCard(card!)
            else
              // Телефон уходит за нижний край: верх экрана — главное.
              Positioned(
                left: (_w - phoneW) / 2,
                top: 262,
                child: Container(
                  width: phoneW,
                  padding: const EdgeInsets.all(bezel),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B0B0B),
                    borderRadius: BorderRadius.circular(radius + bezel),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 40,
                        offset: Offset(0, 18),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(radius),
                    child: Stack(
                      children: [
                        RawImage(
                          image: shot,
                          width: phoneW - bezel * 2,
                          fit: BoxFit.fitWidth,
                        ),
                        // Dynamic Island.
                        Positioned(
                          top: 11,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 96,
                              height: 28,
                              decoration: BoxDecoration(
                                color: const Color(0xFF000000),
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const Positioned(
                          top: 14,
                          left: 34,
                          right: 26,
                          child: _StatusBar(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

extension on _StoreFrame {
  /// Карточка прогресса крупно и чуть под наклоном, как фото в сторис.
  Widget _bigCard(Rect r) {
    const cardW = _w * 0.78;
    final scale = cardW / r.width;
    return Positioned(
      left: (_w - cardW) / 2,
      top: 250,
      child: Transform.rotate(
        angle: -0.035,
        child: Container(
          width: cardW,
          height: r.height * scale,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24 * scale),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 50,
                offset: Offset(0, 24),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24 * scale),
            child: CustomPaint(painter: _CropPainter(shot, r)),
          ),
        ),
      ),
    );
  }
}

class _CropPainter extends CustomPainter {
  _CropPainter(this.image, this.rect);
  final ui.Image image;
  final Rect rect;

  @override
  void paint(Canvas canvas, Size size) {
    final src = Rect.fromLTRB(
      rect.left * _dpr,
      rect.top * _dpr,
      rect.right * _dpr,
      rect.bottom * _dpr,
    );
    canvas.drawImageRect(
      image,
      src,
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.high,
    );
  }

  @override
  bool shouldRepaint(_CropPainter old) => false;
}

/// Статус-бар iPhone: время, сеть, Wi-Fi, батарея.
class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    const ink = _ink;
    return Row(
      children: [
        const Text(
          '9:41',
          style: TextStyle(
            fontFamily: '.SF Pro Text',
            fontWeight: FontWeight.w600,
            fontSize: 15.5,
            color: ink,
          ),
        ),
        const Spacer(),
        for (final h in [4.0, 6.5, 9.0, 11.5])
          Container(
            width: 3,
            height: h,
            margin: const EdgeInsets.only(left: 1.5),
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        const SizedBox(width: 5),
        const Icon(CupertinoIcons.wifi, size: 15, color: ink),
        const SizedBox(width: 5),
        Container(
          width: 23,
          height: 11.5,
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            border: Border.all(color: ink.withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(3.5),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
        ),
      ],
    );
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Кадры рисуются по-настоящему, а не только когда тест вызывает pump.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('store screenshots', skip: _storeDir.isEmpty, (tester) async {
    await _loadFonts();
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final key = GlobalKey();

    Future<void> wait([int ms = 900]) async {
      await Future<void>.delayed(Duration(milliseconds: ms));
      await tester.pump();
    }

    Future<ui.Image> grab() async {
      await wait(1200);
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return b.toImage(pixelRatio: _dpr);
    }

    Future<void> save(ui.Image image, String path) async {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File(path)
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    }

    Future<void> app(_Lang lang, {required bool onboarded}) async {
      await tester.pumpWidget(const SizedBox());
      SharedPreferences.setMockInitialValues(
        _prefs(lang, onboarded: onboarded),
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: NoSmokeApp(services: makeServices()),
        ),
      );
      await wait(1500);
    }

    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await wait(400);
      await tester.tap(f);
      await wait();
    }

    Future<void> tab(String label) => tap(
      find.descendant(
        of: find.byType(CupertinoTabBar),
        matching: find.text(label),
      ),
    );

    for (final lang in [_ru, _en]) {
      tester.platformDispatcher.localesTestValue = [Locale(lang.code)];
      tester.platformDispatcher.localeTestValue = Locale(lang.code);
      final raw = <String, ui.Image>{};
      Rect? card;

      await app(lang, onboarded: true);
      raw['home'] = await grab();
      await tab(lang.tabs[2]);
      raw['health'] = await grab();
      await tab(lang.tabs[1]);
      await tap(find.byKey(const Key('diary-analytics')));
      raw['patterns'] = await grab();

      await app(lang, onboarded: true);
      await tap(find.byKey(const Key('share-card-row')));
      raw['share'] = await grab();
      card = tester.getRect(find.byType(ShareCard));

      await app(lang, onboarded: true);
      await tap(find.text(lang.sos));
      raw['sos'] = await grab();

      await app(lang, onboarded: false);
      await tap(find.byKey(const Key('helper-link')));
      // Цена пачки в местной валюте вместо 2000 по умолчанию.
      await tester.enterText(
        find.byType(EditableText).first,
        lang.packPrice.toStringAsFixed(0),
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await wait(1200);
      raw['helper'] = await grab();
      await tester.pumpWidget(const SizedBox());

      for (final e in raw.entries) {
        await save(e.value, '$_storeDir/${lang.code}/raw/${e.key}.png');
      }
      for (var i = 0; i < lang.frames.length; i++) {
        final f = lang.frames[i];
        await tester.pumpWidget(
          Center(
            child: RepaintBoundary(
              key: key,
              child: _StoreFrame(
                frame: f,
                shot: raw[f.id]!,
                card: f.id == 'share' ? card : null,
              ),
            ),
          ),
        );
        await save(
          await grab(),
          '$_storeDir/${lang.code}/'
          '${(i + 1).toString().padLeft(2, '0')}_${f.id}.png',
        );
      }
    }
  });
}
