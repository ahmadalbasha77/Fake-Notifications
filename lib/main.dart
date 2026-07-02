import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const FaceInsightApp());
}

class FaceInsightApp extends StatelessWidget {
  const FaceInsightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Face Insight AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A1A),
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7B61FF),
          secondary: Color(0xFF3B82F6),
        ),
      ),
      home: const HomePage(),
    );
  }
}

// ---------------------------------------------------------------------------
// Ads placeholders — wire up a real ad SDK here later.
// ---------------------------------------------------------------------------

void showInterstitialAdPlaceholder() {
  // TODO: Show interstitial ad here (e.g. before navigating to results).
}

void showRewardedAdPlaceholder() {
  // TODO: Show rewarded ad here (e.g. to unlock extra insights).
}

void showBannerAdPlaceholder() {
  // TODO: Show banner ad here (e.g. bottom of home/result page).
}

// ---------------------------------------------------------------------------
// Shared background
// ---------------------------------------------------------------------------

class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A0A1A),
            Color(0xFF16123B),
            Color(0xFF1B1440),
          ],
        ),
      ),
      child: child,
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.03),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// Home Page
// ---------------------------------------------------------------------------

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _pickImage(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    // Gallery only. The picked file is only kept in memory/state for preview
    // and is never saved, uploaded, hashed, or converted to bytes.
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScanningPage(imagePath: picked.path),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B61FF), Color(0xFF3B82F6)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7B61FF).withValues(alpha: 0.5),
                      blurRadius: 40,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.face_retouching_natural,
                  size: 64,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Face Insight AI',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Discover what AI sees in your face',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: () => _pickImage(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ).copyWith(
                    backgroundColor: WidgetStateProperty.all(Colors.transparent),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7B61FF), Color(0xFF3B82F6)],
                      ),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.upload_rounded, color: Colors.white),
                          SizedBox(width: 10),
                          Text(
                            'Upload Photo',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              GlassCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: Colors.white.withValues(alpha: 0.7), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'For entertainment purposes only.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.lock_outline,
                            color: Colors.white.withValues(alpha: 0.7), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Your photo is not saved or uploaded.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Placeholder for a banner ad at the bottom of the home page.
              const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Scanning Page — purely visual fake "AI" scan. No real processing happens.
// ---------------------------------------------------------------------------

class ScanningPage extends StatefulWidget {
  final String imagePath;
  const ScanningPage({super.key, required this.imagePath});

  @override
  State<ScanningPage> createState() => _ScanningPageState();
}

class _ScanningPageState extends State<ScanningPage>
    with SingleTickerProviderStateMixin {
  static const List<String> _steps = [
    'Initializing AI Engine...',
    'Loading Face Scanner...',
    'Detecting Image...',
    'Preparing Random Insights...',
    'Generating Entertainment Results...',
    'Finalizing Report...',
  ];

  late final AnimationController _controller;
  late final Animation<double> _progress;
  Timer? _stepTimer;
  int _stepIndex = 0;
  late final int _totalDurationMs;

  @override
  void initState() {
    super.initState();

    final rand = Random();
    // Random total scan duration between 5 and 8 seconds.
    _totalDurationMs = 5000 + rand.nextInt(3001);

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _totalDurationMs),
    );
    _progress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    final stepInterval = _totalDurationMs / _steps.length;
    _stepTimer = Timer.periodic(Duration(milliseconds: stepInterval.round()), (t) {
      setState(() {
        if (_stepIndex < _steps.length - 1) {
          _stepIndex++;
        } else {
          t.cancel();
        }
      });
    });

    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        showInterstitialAdPlaceholder();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultPage(imagePath: widget.imagePath),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipOval(
                child: SizedBox(
                  width: 160,
                  height: 160,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(File(widget.imagePath), fit: BoxFit.cover),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          return CustomPaint(
                            painter: _ScanLinePainter(progress: _progress.value),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 36),
              AnimatedBuilder(
                animation: _progress,
                builder: (context, _) {
                  return Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: LinearProgressIndicator(
                          value: _progress.value,
                          minHeight: 10,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          valueColor: const AlwaysStoppedAnimation(Color(0xFF7B61FF)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '${(_progress.value * 100).toInt()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _steps[_stepIndex],
                  key: ValueKey(_stepIndex),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Text(
                'This scan is fake and only visual.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanLinePainter extends CustomPainter {
  final double progress;
  _ScanLinePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * ((progress * 2) % 1.0);
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.cyanAccent.withValues(alpha: 0.0),
          Colors.cyanAccent.withValues(alpha: 0.8),
          Colors.cyanAccent.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, y - 10, size.width, 20));
    canvas.drawRect(Rect.fromLTWH(0, y - 10, size.width, 20), paint);

    final overlay = Paint()..color = Colors.black.withValues(alpha: 0.15);
    canvas.drawRect(Offset.zero & size, overlay);
  }

  @override
  bool shouldRepaint(covariant _ScanLinePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ---------------------------------------------------------------------------
// Result Page
// ---------------------------------------------------------------------------

class ResultItem {
  final String title;
  final String value;
  final IconData icon;
  ResultItem(this.title, this.value, this.icon);
}

class ResultPage extends StatelessWidget {
  final String imagePath;
  const ResultPage({super.key, required this.imagePath});

  List<ResultItem> _generateResults() {
    final rand = Random();

    String pick(List<String> options) => options[rand.nextInt(options.length)];
    String percent() => '${rand.nextInt(101)}%';
    String score10() => '${rand.nextInt(11)}/10';

    const countries = [
      'United States', 'Brazil', 'Italy', 'Japan', 'Egypt', 'France',
      'Spain', 'South Korea', 'India', 'Germany', 'Mexico', 'Turkey'
    ];
    const cities = [
      'Paris', 'Tokyo', 'New York', 'Cairo', 'Rome', 'Barcelona',
      'Seoul', 'Rio de Janeiro', 'Dubai', 'London'
    ];
    const personalities = [
      'The Visionary', 'The Charmer', 'The Analyst', 'The Explorer',
      'The Guardian', 'The Rebel', 'The Diplomat', 'The Dreamer'
    ];
    const careers = [
      'Astronaut', 'Chef', 'Film Director', 'Software Architect',
      'Musician', 'Entrepreneur', 'Diplomat', 'Photographer', 'Pilot'
    ];
    const jobs = [
      'Creative Director', 'Product Manager', 'Surgeon', 'Detective',
      'Architect', 'Scientist', 'Game Designer'
    ];
    const businesses = [
      'Coffee Brand', 'Tech Startup', 'Fashion Label', 'Travel Agency',
      'Fitness App', 'Restaurant Chain'
    ];
    const spiritAnimals = [
      'Wolf', 'Eagle', 'Lion', 'Dolphin', 'Fox', 'Owl', 'Tiger', 'Bear'
    ];
    const seasons = ['Spring', 'Summer', 'Autumn', 'Winter'];
    const colors = [
      'Purple', 'Blue', 'Gold', 'Emerald Green', 'Crimson Red', 'Silver'
    ];
    const cars = [
      'Tesla Model S', 'Porsche 911', 'Range Rover', 'Ford Mustang',
      'BMW M4', 'Jeep Wrangler'
    ];
    const vacations = [
      'Maldives Beach Escape', 'Swiss Alps Adventure', 'Tokyo City Lights',
      'Safari in Kenya', 'Greek Island Hopping'
    ];
    const emojis = ['🔥', '😎', '🌟', '🚀', '👑', '🎯', '💎', '🍀'];
    const quotes = [
      '"Great things take time."',
      '"Your energy is contagious."',
      '"The best is yet to come."',
      '"Trust the process."',
      '"You attract what you radiate."',
    ];
    const advice = [
      'Take a walk outside today.',
      'Say yes to a new opportunity.',
      'Reconnect with an old friend.',
      'Try something creative today.',
      'Rest more this week.',
    ];
    const predictions = [
      'Big changes are coming soon.',
      'A new opportunity will surprise you.',
      'You will meet someone important.',
      'A goal will finally come true.',
      'Unexpected good news is near.',
    ];
    const heroMatches = [
      'Iron Man', 'Wonder Woman', 'Batman', 'Spider-Man', 'Black Panther'
    ];
    const historicalFigures = [
      'Leonardo da Vinci', 'Cleopatra', 'Albert Einstein', 'Napoleon',
      'Marie Curie'
    ];
    const animals = ['Lion', 'Panda', 'Falcon', 'Dolphin', 'Cheetah', 'Wolf'];
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June', 'July',
      'August', 'September', 'October', 'November', 'December'
    ];
    const musicTastes = ['Pop', 'Rock', 'Jazz', 'Hip-Hop', 'Classical', 'Electronic'];
    const superpowers = ['Telepathy', 'Invisibility', 'Super Speed', 'Time Travel', 'Flight'];

    final results = <ResultItem>[
      ResultItem('Estimated Age', '${18 + rand.nextInt(40)} years', Icons.cake_outlined),
      ResultItem('Mental Age', '${16 + rand.nextInt(45)} years', Icons.psychology_alt_outlined),
      ResultItem('Most Likely Country', pick(countries), Icons.public),
      ResultItem('Most Likely City', pick(cities), Icons.location_city),
      ResultItem('Personality Type', pick(personalities), Icons.emoji_people),
      ResultItem('Dream Career', pick(careers), Icons.rocket_launch_outlined),
      ResultItem('Perfect Job', pick(jobs), Icons.work_outline),
      ResultItem('Future Business', pick(businesses), Icons.storefront_outlined),
      ResultItem('Confidence', percent(), Icons.shield_outlined),
      ResultItem('Charisma', percent(), Icons.auto_awesome),
      ResultItem('Intelligence', percent(), Icons.lightbulb_outline),
      ResultItem('Creativity', percent(), Icons.palette_outlined),
      ResultItem('Humor', percent(), Icons.mood),
      ResultItem('Kindness', percent(), Icons.volunteer_activism_outlined),
      ResultItem('Leadership', percent(), Icons.groups_outlined),
      ResultItem('Ambition', percent(), Icons.trending_up),
      ResultItem('Luck', percent(), Icons.casino_outlined),
      ResultItem('Happiness', percent(), Icons.sentiment_very_satisfied),
      ResultItem('Stress Level', percent(), Icons.sentiment_dissatisfied_outlined),
      ResultItem('Social Skills', percent(), Icons.diversity_3),
      ResultItem('Communication', percent(), Icons.record_voice_over_outlined),
      ResultItem('Romantic Level', percent(), Icons.favorite_border),
      ResultItem('Adventure Level', percent(), Icons.terrain),
      ResultItem('Bravery', percent(), Icons.local_fire_department_outlined),
      ResultItem('Curiosity', percent(), Icons.search),
      ResultItem('Decision Making', percent(), Icons.rule),
      ResultItem('Future Success', percent(), Icons.emoji_events_outlined),
      ResultItem('Millionaire Chance', percent(), Icons.attach_money),
      ResultItem('Entrepreneur Potential', percent(), Icons.business_center_outlined),
      ResultItem('Celebrity Potential', percent(), Icons.star_border),
      ResultItem('Fame Level', percent(), Icons.campaign_outlined),
      ResultItem('Coffee Addiction', percent(), Icons.coffee_outlined),
      ResultItem('Gaming Level', percent(), Icons.sports_esports_outlined),
      ResultItem('Music Taste', pick(musicTastes), Icons.music_note_outlined),
      ResultItem('Fitness Score', score10(), Icons.fitness_center),
      ResultItem('Sleep Quality', score10(), Icons.bedtime_outlined),
      ResultItem('Motivation', percent(), Icons.bolt_outlined),
      ResultItem('Hidden Talent', pick(careers), Icons.auto_fix_high),
      ResultItem('Spirit Animal', pick(spiritAnimals), Icons.pets_outlined),
      ResultItem('Favorite Season', pick(seasons), Icons.wb_sunny_outlined),
      ResultItem('Favorite Color', pick(colors), Icons.color_lens_outlined),
      ResultItem('Favorite Car', pick(cars), Icons.directions_car_outlined),
      ResultItem('Perfect Vacation', pick(vacations), Icons.beach_access_outlined),
      ResultItem('Estimated IQ', '${85 + rand.nextInt(60)}', Icons.psychology_outlined),
      ResultItem('Estimated EQ', '${85 + rand.nextInt(60)}', Icons.self_improvement),
      ResultItem('Relationship Score', score10(), Icons.favorite),
      ResultItem('Friendship Score', score10(), Icons.people_outline),
      ResultItem('Trust Level', percent(), Icons.handshake_outlined),
      ResultItem('Mystery Level', percent(), Icons.help_outline),
      ResultItem('Calmness', percent(), Icons.spa_outlined),
      ResultItem('Luxury Taste', percent(), Icons.diamond_outlined),
      ResultItem('Risk Taking', percent(), Icons.warning_amber_outlined),
      ResultItem('Optimism', percent(), Icons.wb_incandescent_outlined),
      ResultItem('Memory Score', score10(), Icons.memory),
      ResultItem('Brain Speed', score10(), Icons.speed),
      ResultItem('Wisdom', score10(), Icons.school_outlined),
      ResultItem('Business Mindset', percent(), Icons.insights),
      ResultItem('Technology Interest', percent(), Icons.devices_outlined),
      ResultItem('Art Interest', percent(), Icons.brush_outlined),
      ResultItem('Sports Interest', percent(), Icons.sports_soccer_outlined),
      ResultItem('Language Talent', score10(), Icons.translate_outlined),
      ResultItem('Problem Solving', score10(), Icons.extension_outlined),
      ResultItem('Negotiation Skill', score10(), Icons.gavel_outlined),
      ResultItem('Lucky Number', '${1 + rand.nextInt(99)}', Icons.tag),
      ResultItem('Lucky Day', pick(days), Icons.calendar_today_outlined),
      ResultItem('Lucky Month', pick(months), Icons.calendar_month_outlined),
      ResultItem('Lucky Color', pick(colors), Icons.format_paint_outlined),
      ResultItem('Lucky Emoji', pick(emojis), Icons.emoji_emotions_outlined),
      ResultItem('Success Quote', pick(quotes), Icons.format_quote),
      ResultItem('Daily Advice', pick(advice), Icons.tips_and_updates_outlined),
      ResultItem('Life Prediction', pick(predictions), Icons.auto_graph),
      ResultItem('Career Prediction', pick(predictions), Icons.timeline),
      ResultItem('Secret Power', pick(superpowers), Icons.flash_on_outlined),
      ResultItem('Aura Color', pick(colors), Icons.blur_circular),
      ResultItem('Superpower', pick(superpowers), Icons.bolt),
      ResultItem('Animal Match', pick(animals), Icons.cruelty_free_outlined),
      ResultItem('Historical Character Match', pick(historicalFigures), Icons.account_balance_outlined),
      ResultItem('Movie Character Match', pick(heroMatches), Icons.movie_outlined),
      ResultItem('Hero Score', score10(), Icons.shield),
      ResultItem('Villain Score', score10(), Icons.dangerous_outlined),
      ResultItem('Legend Score', score10(), Icons.military_tech_outlined),
    ];

    return results;
  }

  @override
  Widget build(BuildContext context) {
    final results = _generateResults();

    return AppBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.popUntil(
                      context,
                      (route) => route.isFirst,
                    ),
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      'Your AI Report',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GlassCard(
                borderRadius: 20,
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        File(imagePath),
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Analysis complete! Here is what our AI '
                        'imagined about you — just for fun.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final item = results[index];
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 250 + (index % 10) * 40),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, (1 - value) * 16),
                          child: child,
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        borderRadius: 16,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF7B61FF), Color(0xFF3B82F6)],
                                ),
                              ),
                              child: Icon(item.icon, color: Colors.white, size: 18),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                item.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.white.withValues(alpha: 0.08),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.15),
                                ),
                              ),
                              child: Text(
                                item.value,
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    showRewardedAdPlaceholder();
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ).copyWith(
                    backgroundColor: WidgetStateProperty.all(Colors.transparent),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7B61FF), Color(0xFF3B82F6)],
                      ),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: const Text(
                        'Scan Again',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Placeholder for a banner ad at the bottom of the result page.
            const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
