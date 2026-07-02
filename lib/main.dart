import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// ---------------------------------------------------------------------------
// Entry point + language detection (auto, no manual switch)
// ---------------------------------------------------------------------------

bool _isArabic = false;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final Locale deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
  _isArabic = deviceLocale.languageCode.toLowerCase() == 'ar';
  runApp(const AnimalMatchApp());
}

// ---------------------------------------------------------------------------
// Ad placeholders — no SDK wired up yet, just the call sites.
// ---------------------------------------------------------------------------

void showBannerAd() {
  // TODO: integrate a banner ad SDK here.
}

void showInterstitialAd() {
  // TODO: integrate an interstitial ad SDK here.
}

void showRewardedAd() {
  // TODO: integrate a rewarded ad SDK here.
}

// ---------------------------------------------------------------------------
// Localization (English / Arabic, auto-detected, no in-app switch)
// ---------------------------------------------------------------------------

const Map<String, String> _en = {
  'appName': 'Animal Match AI',
  'poweredByAi': 'Powered by AI',
  'homeSubtitle': 'Discover your inner spirit animal instantly',
  'uploadPhoto': 'Upload Photo',
  'privacyTitle': 'Your Privacy Matters',
  'privacy1': 'Your photo never leaves your device',
  'privacy2': 'Your photo is never stored',
  'privacy3': 'For entertainment purposes only',
  'scanStep1': 'Initializing AI...',
  'scanStep2': 'Loading Neural Engine...',
  'scanStep3': 'Matching Animal Database...',
  'scanStep4': 'Generating Personality...',
  'scanStep5': 'Creating Report...',
  'scanStep6': 'Analysis Complete...',
  'resultsTitle': 'Your Spirit Animal',
  'matchLabel': 'Match',
  'topMatches': 'Top 5 Matches',
  'fullReport': 'Full Personality Report',
  'scanAgain': 'Scan Again',
};

const Map<String, String> _ar = {
  'appName': 'مطابقة الحيوان بالذكاء الاصطناعي',
  'poweredByAi': 'مدعوم بالذكاء الاصطناعي',
  'homeSubtitle': 'اكتشف حيوانك الروحي فورًا',
  'uploadPhoto': 'رفع صورة',
  'privacyTitle': 'خصوصيتك تهمنا',
  'privacy1': 'صورتك لا تغادر جهازك أبدًا',
  'privacy2': 'صورتك لا يتم حفظها أبدًا',
  'privacy3': 'لأغراض الترفيه فقط',
  'scanStep1': 'جارٍ تهيئة الذكاء الاصطناعي...',
  'scanStep2': 'جارٍ تحميل المحرك العصبي...',
  'scanStep3': 'جارٍ مطابقة قاعدة بيانات الحيوانات...',
  'scanStep4': 'جارٍ توليد الشخصية...',
  'scanStep5': 'جارٍ إنشاء التقرير...',
  'scanStep6': 'اكتمل التحليل...',
  'resultsTitle': 'حيوانك الروحي',
  'matchLabel': 'نسبة التطابق',
  'topMatches': 'أفضل 5 تطابقات',
  'fullReport': 'التقرير الكامل للشخصية',
  'scanAgain': 'إعادة التحليل',
};

String tr(String key) => (_isArabic ? _ar[key] : _en[key]) ?? key;

int _clampInt(int value, int lo, int hi) {
  if (value < lo) return lo;
  if (value > hi) return hi;
  return value;
}

// ---------------------------------------------------------------------------
// Data models
// ---------------------------------------------------------------------------

class _AnimalDef {
  final String en;
  final String ar;
  final String emoji;
  const _AnimalDef(this.en, this.ar, this.emoji);
}

enum _MetricType { percent, number, text }

class _MetricDef {
  final String en;
  final String ar;
  final _MetricType type;
  final List<List<String>>? options;
  final List<Color>? swatches;
  const _MetricDef(this.en, this.ar, this.type, {this.options, this.swatches});
}

class _MetricResult {
  final _MetricDef def;
  final int? percent;
  final String text;
  final Color? color;
  const _MetricResult({required this.def, this.percent, this.text = '', this.color});
}

class ScanResult {
  final _AnimalDef primary;
  final int primaryPercent;
  final List<MapEntry<_AnimalDef, int>> topMatches;
  final List<_MetricResult> metrics;
  const ScanResult({
    required this.primary,
    required this.primaryPercent,
    required this.topMatches,
    required this.metrics,
  });
}

// ---------------------------------------------------------------------------
// Animal database (80+ entries)
// ---------------------------------------------------------------------------

final List<_AnimalDef> _animals = [
  _AnimalDef('Lion', 'الأسد', '🦁'),
  _AnimalDef('Tiger', 'النمر', '🐯'),
  _AnimalDef('Wolf', 'الذئب', '🐺'),
  _AnimalDef('Fox', 'الثعلب', '🦊'),
  _AnimalDef('Eagle', 'النسر', '🦅'),
  _AnimalDef('Owl', 'البومة', '🦉'),
  _AnimalDef('Falcon', 'الصقر', '🦅'),
  _AnimalDef('Hawk', 'الباز', '🦅'),
  _AnimalDef('Panther', 'الفهد الأسود', '🐆'),
  _AnimalDef('Leopard', 'النمر المرقط', '🐆'),
  _AnimalDef('Cheetah', 'الفهد', '🐆'),
  _AnimalDef('Jaguar', 'الجاغوار', '🐆'),
  _AnimalDef('Lynx', 'الوشق', '🐱'),
  _AnimalDef('Bear', 'الدب', '🐻'),
  _AnimalDef('Panda', 'الباندا', '🐼'),
  _AnimalDef('Koala', 'الكوالا', '🐨'),
  _AnimalDef('Elephant', 'الفيل', '🐘'),
  _AnimalDef('Rhino', 'وحيد القرن', '🦏'),
  _AnimalDef('Hippo', 'فرس النهر', '🦛'),
  _AnimalDef('Giraffe', 'الزرافة', '🦒'),
  _AnimalDef('Zebra', 'الحمار الوحشي', '🦓'),
  _AnimalDef('Camel', 'الجمل', '🐫'),
  _AnimalDef('Horse', 'الحصان', '🐴'),
  _AnimalDef('Deer', 'الغزال', '🦌'),
  _AnimalDef('Bison', 'البيسون', '🦬'),
  _AnimalDef('Buffalo', 'الجاموس', '🐃'),
  _AnimalDef('Goat', 'الماعز', '🐐'),
  _AnimalDef('Sheep', 'الخروف', '🐑'),
  _AnimalDef('Cow', 'البقرة', '🐄'),
  _AnimalDef('Pig', 'الخنزير', '🐷'),
  _AnimalDef('Donkey', 'الحمار', '🐴'),
  _AnimalDef('Rabbit', 'الأرنب', '🐰'),
  _AnimalDef('Squirrel', 'السنجاب', '🐿️'),
  _AnimalDef('Hedgehog', 'القنفذ', '🦔'),
  _AnimalDef('Beaver', 'القندس', '🦫'),
  _AnimalDef('Otter', 'ثعلب الماء', '🦦'),
  _AnimalDef('Raccoon', 'الراكون', '🦝'),
  _AnimalDef('Skunk', 'الظربان', '🦨'),
  _AnimalDef('Bat', 'الخفاش', '🦇'),
  _AnimalDef('Mouse', 'الفأر', '🐭'),
  _AnimalDef('Rat', 'الجرذ', '🐀'),
  _AnimalDef('Hamster', 'الهامستر', '🐹'),
  _AnimalDef('Cat', 'القطة', '🐱'),
  _AnimalDef('Dog', 'الكلب', '🐶'),
  _AnimalDef('Wolverine', 'الولفرين', '🦡'),
  _AnimalDef('Badger', 'الغرير', '🦡'),
  _AnimalDef('Gorilla', 'الغوريلا', '🦍'),
  _AnimalDef('Chimpanzee', 'الشمبانزي', '🐵'),
  _AnimalDef('Monkey', 'القرد', '🐒'),
  _AnimalDef('Orangutan', 'إنسان الغاب', '🦧'),
  _AnimalDef('Sloth', 'الكسلان', '🦥'),
  _AnimalDef('Kangaroo', 'الكنغر', '🦘'),
  _AnimalDef('Dolphin', 'الدلفين', '🐬'),
  _AnimalDef('Whale', 'الحوت', '🐳'),
  _AnimalDef('Shark', 'القرش', '🦈'),
  _AnimalDef('Seal', 'الفقمة', '🦭'),
  _AnimalDef('Octopus', 'الأخطبوط', '🐙'),
  _AnimalDef('Crab', 'السلطعون', '🦀'),
  _AnimalDef('Jellyfish', 'قنديل البحر', '🎐'),
  _AnimalDef('Starfish', 'نجم البحر', '⭐'),
  _AnimalDef('Seahorse', 'فرس البحر', '🐠'),
  _AnimalDef('Turtle', 'السلحفاة', '🐢'),
  _AnimalDef('Crocodile', 'التمساح', '🐊'),
  _AnimalDef('Snake', 'الثعبان', '🐍'),
  _AnimalDef('Chameleon', 'الحرباء', '🦎'),
  _AnimalDef('Frog', 'الضفدع', '🐸'),
  _AnimalDef('Penguin', 'البطريق', '🐧'),
  _AnimalDef('Swan', 'البجعة', '🦢'),
  _AnimalDef('Peacock', 'الطاووس', '🦚'),
  _AnimalDef('Flamingo', 'طائر النحام', '🦩'),
  _AnimalDef('Parrot', 'الببغاء', '🦜'),
  _AnimalDef('Hummingbird', 'الطائر الطنان', '🐦'),
  _AnimalDef('Dove', 'الحمامة', '🕊️'),
  _AnimalDef('Crow', 'الغراب', '🐦'),
  _AnimalDef('Rooster', 'الديك', '🐓'),
  _AnimalDef('Turkey', 'الديك الرومي', '🦃'),
  _AnimalDef('Butterfly', 'الفراشة', '🦋'),
  _AnimalDef('Bee', 'النحلة', '🐝'),
  _AnimalDef('Spider', 'العنكبوت', '🕷️'),
  _AnimalDef('Scorpion', 'العقرب', '🦂'),
  _AnimalDef('Ant', 'النملة', '🐜'),
];

// ---------------------------------------------------------------------------
// Metric database (58 entries, well over the 50 required)
// ---------------------------------------------------------------------------

final List<_MetricDef> _percentMetrics = [
  _MetricDef('Confidence', 'الثقة', _MetricType.percent),
  _MetricDef('Leadership', 'القيادة', _MetricType.percent),
  _MetricDef('Power', 'القوة', _MetricType.percent),
  _MetricDef('Wisdom', 'الحكمة', _MetricType.percent),
  _MetricDef('Luck', 'الحظ', _MetricType.percent),
  _MetricDef('Speed', 'السرعة', _MetricType.percent),
  _MetricDef('Memory', 'الذاكرة', _MetricType.percent),
  _MetricDef('Energy', 'الطاقة', _MetricType.percent),
  _MetricDef('Charisma', 'الكاريزما', _MetricType.percent),
  _MetricDef('Adventure', 'روح المغامرة', _MetricType.percent),
  _MetricDef('Curiosity', 'الفضول', _MetricType.percent),
  _MetricDef('Communication', 'التواصل', _MetricType.percent),
  _MetricDef('Fitness', 'اللياقة', _MetricType.percent),
  _MetricDef('Creativity', 'الإبداع', _MetricType.percent),
  _MetricDef('Courage', 'الشجاعة', _MetricType.percent),
  _MetricDef('Calmness', 'الهدوء', _MetricType.percent),
  _MetricDef('Explorer Level', 'مستوى الاستكشاف', _MetricType.percent),
  _MetricDef('Guardian Level', 'مستوى الحراسة', _MetricType.percent),
  _MetricDef('Survival Rate', 'معدل البقاء', _MetricType.percent),
  _MetricDef('Hero Score', 'نقاط البطولة', _MetricType.percent),
  _MetricDef('Legend Score', 'نقاط الأسطورة', _MetricType.percent),
  _MetricDef('Future Success', 'النجاح المستقبلي', _MetricType.percent),
  _MetricDef('Aura Strength', 'قوة الهالة', _MetricType.percent),
  _MetricDef('Intuition', 'الحدس', _MetricType.percent),
  _MetricDef('Discipline', 'الانضباط', _MetricType.percent),
  _MetricDef('Patience', 'الصبر', _MetricType.percent),
  _MetricDef('Focus', 'التركيز', _MetricType.percent),
  _MetricDef('Empathy', 'التعاطف', _MetricType.percent),
  _MetricDef('Loyalty', 'الولاء', _MetricType.percent),
  _MetricDef('Independence', 'الاستقلالية', _MetricType.percent),
  _MetricDef('Humor', 'روح الدعابة', _MetricType.percent),
  _MetricDef('Kindness', 'اللطف', _MetricType.percent),
  _MetricDef('Honesty', 'الصدق', _MetricType.percent),
  _MetricDef('Resilience', 'المرونة', _MetricType.percent),
  _MetricDef('Ambition', 'الطموح', _MetricType.percent),
  _MetricDef('Stealth', 'التخفي', _MetricType.percent),
  _MetricDef('Agility', 'الرشاقة', _MetricType.percent),
  _MetricDef('Stamina', 'التحمل', _MetricType.percent),
  _MetricDef('Intelligence', 'الذكاء', _MetricType.percent),
  _MetricDef('Instinct', 'الغريزة', _MetricType.percent),
  _MetricDef('Balance', 'التوازن', _MetricType.percent),
  _MetricDef('Vision', 'البصيرة', _MetricType.percent),
  _MetricDef('Persistence', 'المثابرة', _MetricType.percent),
  _MetricDef('Optimism', 'التفاؤل', _MetricType.percent),
  _MetricDef('Adaptability', 'القدرة على التكيف', _MetricType.percent),
  _MetricDef('Teamwork', 'العمل الجماعي', _MetricType.percent),
  _MetricDef('Mystery', 'الغموض', _MetricType.percent),
  _MetricDef('Elegance', 'الأناقة', _MetricType.percent),
  _MetricDef('Boldness', 'الجرأة', _MetricType.percent),
  _MetricDef('Serenity', 'الصفاء', _MetricType.percent),
  _MetricDef('Magnetism', 'الجاذبية', _MetricType.percent),
];

final List<List<String>> _luckyColorOptions = [
  ['Red', 'أحمر'],
  ['Blue', 'أزرق'],
  ['Green', 'أخضر'],
  ['Purple', 'بنفسجي'],
  ['Gold', 'ذهبي'],
  ['Silver', 'فضي'],
  ['Orange', 'برتقالي'],
  ['Turquoise', 'فيروزي'],
];

final List<Color> _luckyColorSwatches = [
  const Color(0xFFE53935),
  const Color(0xFF1E88E5),
  const Color(0xFF43A047),
  const Color(0xFF8E24AA),
  const Color(0xFFFFB300),
  const Color(0xFFB0BEC5),
  const Color(0xFFFB8C00),
  const Color(0xFF00ACC1),
];

final List<List<String>> _luckyDayOptions = [
  ['Sunday', 'الأحد'],
  ['Monday', 'الاثنين'],
  ['Tuesday', 'الثلاثاء'],
  ['Wednesday', 'الأربعاء'],
  ['Thursday', 'الخميس'],
  ['Friday', 'الجمعة'],
  ['Saturday', 'السبت'],
];

final List<List<String>> _elementOptions = [
  ['Fire', 'نار'],
  ['Water', 'ماء'],
  ['Earth', 'تراب'],
  ['Air', 'هواء'],
  ['Lightning', 'برق'],
  ['Ice', 'جليد'],
];

final List<List<String>> _creatureOptions = [
  ['Dragon', 'تنين'],
  ['Phoenix', 'عنقاء'],
  ['Unicorn', 'يونيكورن'],
  ['Griffin', 'جريفين'],
  ['Kraken', 'كراكن'],
  ['Pegasus', 'بيغاسوس'],
  ['Sphinx', 'أبو الهول'],
  ['Chimera', 'كيميرا'],
];

final List<List<String>> _archetypeOptions = [
  ['The Guardian', 'الحارس'],
  ['The Rebel', 'المتمرد'],
  ['The Sage', 'الحكيم'],
  ['The Trickster', 'الماكر'],
  ['The Warrior', 'المحارب'],
  ['The Explorer', 'المستكشف'],
  ['The Healer', 'المعالج'],
  ['The Mastermind', 'العقل المدبر'],
];

final List<List<String>> _talentOptions = [
  ['Singing', 'الغناء'],
  ['Painting', 'الرسم'],
  ['Strategy', 'التخطيط الاستراتيجي'],
  ['Cooking', 'الطهي'],
  ['Leadership', 'القيادة'],
  ['Storytelling', 'سرد القصص'],
  ['Invention', 'الابتكار'],
  ['Athletics', 'الرياضة'],
];

final List<_MetricDef> _categoricalMetrics = [
  _MetricDef('Lucky Color', 'اللون المحظوظ', _MetricType.text,
      options: _luckyColorOptions, swatches: _luckyColorSwatches),
  _MetricDef('Lucky Number', 'الرقم المحظوظ', _MetricType.number),
  _MetricDef('Lucky Day', 'اليوم المحظوظ', _MetricType.text, options: _luckyDayOptions),
  _MetricDef('Spirit Element', 'العنصر الروحي', _MetricType.text, options: _elementOptions),
  _MetricDef('Mythical Creature', 'الكائن الأسطوري', _MetricType.text, options: _creatureOptions),
  _MetricDef('Movie Character', 'الشخصية السينمائية', _MetricType.text, options: _archetypeOptions),
  _MetricDef('Hidden Talent', 'الموهبة الخفية', _MetricType.text, options: _talentOptions),
];

final List<_MetricDef> _allMetrics = [..._percentMetrics, ..._categoricalMetrics];

// ---------------------------------------------------------------------------
// Random result generation — pure Random(), never based on the image itself.
// ---------------------------------------------------------------------------

_MetricResult _generateMetricResult(_MetricDef def, Random rnd) {
  switch (def.type) {
    case _MetricType.percent:
      return _MetricResult(def: def, percent: 40 + rnd.nextInt(61));
    case _MetricType.number:
      return _MetricResult(def: def, text: '${1 + rnd.nextInt(99)}');
    case _MetricType.text:
      final options = def.options!;
      final idx = rnd.nextInt(options.length);
      final swatches = def.swatches;
      return _MetricResult(
        def: def,
        text: _isArabic ? options[idx][1] : options[idx][0],
        color: swatches != null ? swatches[idx] : null,
      );
  }
}

ScanResult generateScanResult() {
  final rnd = Random();
  final shuffled = List<_AnimalDef>.from(_animals)..shuffle(rnd);
  final chosen = shuffled.take(5).toList();

  final percents = <int>[90 + rnd.nextInt(10)];
  for (int i = 1; i < 5; i++) {
    final next = percents.last - (5 + rnd.nextInt(12));
    percents.add(_clampInt(next, 35, 100));
  }

  final topMatches = List.generate(5, (i) => MapEntry(chosen[i], percents[i]));
  final metrics = _allMetrics.map((m) => _generateMetricResult(m, rnd)).toList();

  return ScanResult(
    primary: chosen[0],
    primaryPercent: percents[0],
    topMatches: topMatches,
    metrics: metrics,
  );
}

// ---------------------------------------------------------------------------
// App shell
// ---------------------------------------------------------------------------

class AnimalMatchApp extends StatelessWidget {
  const AnimalMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seedScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6C5CE7),
      brightness: Brightness.dark,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Animal Match AI',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: seedScheme,
        scaffoldBackgroundColor: const Color(0xFF0B0B1A),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared animated dark gradient background
// ---------------------------------------------------------------------------

class _AnimatedBackground extends StatefulWidget {
  final Widget child;
  const _AnimatedBackground({required this.child});

  @override
  State<_AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<_AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _glow(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withOpacity(0.35), color.withOpacity(0)],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-1 + t * 0.5, -1 + t * 0.3),
                  end: Alignment(1 - t * 0.3, 1 - t * 0.5),
                  colors: const [
                    Color(0xFF0B0B1A),
                    Color(0xFF1B1140),
                    Color(0xFF261653),
                  ],
                ),
              ),
            ),
            Positioned(top: -60, left: -60 + t * 30, child: _glow(220, const Color(0xFF6C5CE7))),
            Positioned(bottom: -80, right: -60 - t * 30, child: _glow(260, const Color(0xFF00CEC9))),
            widget.child,
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Glassmorphism card
// ---------------------------------------------------------------------------

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const _GlassCard({required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Splash screen
// ---------------------------------------------------------------------------

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scale = Tween<double>(begin: 0.7, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();

    _timer = Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _AnimatedBackground(
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C5CE7), Color(0xFF00CEC9)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6C5CE7).withOpacity(0.6),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Center(child: Text('🐾', style: TextStyle(fontSize: 64))),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    tr('appName'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr('poweredByAi'),
                    style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.7)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Home screen
// ---------------------------------------------------------------------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    showBannerAd();
  }

  Future<void> _pickImage() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (file == null || !mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ScanScreen(imageFile: File(file.path))),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Widget _privacyRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.white.withOpacity(0.75)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _AnimatedBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C5CE7), Color(0xFF00CEC9)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6C5CE7).withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 6,
                        ),
                      ],
                    ),
                    child: const Center(child: Text('🐾', style: TextStyle(fontSize: 42))),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  tr('appName'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  tr('homeSubtitle'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.7)),
                ),
                const SizedBox(height: 32),
                _GlassCard(
                  child: Column(
                    children: [
                      Icon(Icons.pets, size: 40, color: Colors.white.withOpacity(0.9)),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: _picking ? null : _pickImage,
                        icon: _picking
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.photo_library),
                        label: Text(tr('uploadPhoto')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C5CE7),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.shield, color: Color(0xFF00CEC9)),
                          const SizedBox(width: 8),
                          Text(
                            tr('privacyTitle'),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _privacyRow(Icons.lock, tr('privacy1')),
                      _privacyRow(Icons.cloud_off, tr('privacy2')),
                      _privacyRow(Icons.emoji_emotions, tr('privacy3')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fake AI scan screen
// ---------------------------------------------------------------------------

class ScanScreen extends StatefulWidget {
  final File imageFile;
  const ScanScreen({super.key, required this.imageFile});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<String> _stepKeys = const [
    'scanStep1',
    'scanStep2',
    'scanStep3',
    'scanStep4',
    'scanStep5',
    'scanStep6',
  ];
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    final rnd = Random();
    final durationMs = 6000 + rnd.nextInt(2001); // 6.0s - 8.0s
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: durationMs));
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_finished) {
        _finished = true;
        _finishScan();
      }
    });
    _controller.forward();
  }

  void _finishScan() {
    final result = generateScanResult();
    showInterstitialAd();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ResultsScreen(imageFile: widget.imageFile, result: result)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _AnimatedBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final v = _controller.value;
                  final stepIndex = _clampInt((v * _stepKeys.length).floor(), 0, _stepKeys.length - 1);
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 220,
                            height: 220,
                            child: CircularProgressIndicator(
                              value: v,
                              strokeWidth: 6,
                              backgroundColor: Colors.white.withOpacity(0.1),
                              valueColor: const AlwaysStoppedAnimation(Color(0xFF00CEC9)),
                            ),
                          ),
                          Transform.rotate(
                            angle: v * 2 * pi,
                            child: Container(
                              width: 180,
                              height: 180,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF6C5CE7).withOpacity(0.5), width: 2),
                              ),
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF6C5CE7)),
                                ),
                              ),
                            ),
                          ),
                          ClipOval(
                            child: SizedBox(
                              width: 150,
                              height: 150,
                              child: Image.file(widget.imageFile, fit: BoxFit.cover),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        '${(v * 100).toInt()}%',
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tr(_stepKeys[stepIndex]),
                        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 15),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Results screen
// ---------------------------------------------------------------------------

class _AnimatedPercentText extends StatelessWidget {
  final int target;
  const _AnimatedPercentText({required this.target});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: target),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Text(
          '${tr('matchLabel')}: $value%',
          style: const TextStyle(color: Color(0xFF00CEC9), fontSize: 16, fontWeight: FontWeight.bold),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final _MetricResult result;
  const _MetricCard({required this.result});

  Widget _percentContent(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
            ),
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: result.percent ?? 0),
              duration: const Duration(milliseconds: 1000),
              builder: (context, value, child) {
                return Text('$value%', style: const TextStyle(color: Color(0xFF00CEC9), fontWeight: FontWeight.bold));
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: (result.percent ?? 0) / 100),
          duration: const Duration(milliseconds: 1000),
          builder: (context, value, child) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 7,
                backgroundColor: Colors.white.withOpacity(0.1),
                valueColor: const AlwaysStoppedAnimation(Color(0xFF6C5CE7)),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _textContent(String name) {
    return Row(
      children: [
        Expanded(
          child: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
        ),
        if (result.color != null)
          Container(
            width: 16,
            height: 16,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: result.color,
              border: Border.all(color: Colors.white24),
            ),
          ),
        Text(result.text, style: const TextStyle(color: Color(0xFF00CEC9), fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = _isArabic ? result.def.ar : result.def.en;
    return _GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: result.def.type == _MetricType.percent ? _percentContent(name) : _textContent(name),
    );
  }
}

class ResultsScreen extends StatelessWidget {
  final File imageFile;
  final ScanResult result;
  const ResultsScreen({super.key, required this.imageFile, required this.result});

  Widget _matchRow(_AnimalDef animal, int percent) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(animal.emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isArabic ? animal.ar : animal.en,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: percent / 100,
                    minHeight: 6,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF6C5CE7)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('$percent%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _AnimatedBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              Center(
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF6C5CE7), width: 3),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF6C5CE7).withOpacity(0.5), blurRadius: 30, spreadRadius: 4),
                    ],
                  ),
                  child: ClipOval(child: Image.file(imageFile, fit: BoxFit.cover)),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(tr('resultsTitle'), style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  '${result.primary.emoji}  ${_isArabic ? result.primary.ar : result.primary.en}',
                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              Center(child: _AnimatedPercentText(target: result.primaryPercent)),
              const SizedBox(height: 28),
              Text(tr('topMatches'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _GlassCard(
                child: Column(children: result.topMatches.map((e) => _matchRow(e.key, e.value)).toList()),
              ),
              const SizedBox(height: 28),
              Text(tr('fullReport'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...result.metrics.map(
                (m) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _MetricCard(result: m)),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  showBannerAd();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: const Icon(Icons.refresh),
                label: Text(tr('scanAgain')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00CEC9),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
