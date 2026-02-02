import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_strings.dart';
import '../l10n/locale_provider.dart';
import '../routes/app_router.dart';
import '../utils/theme.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  List<_OnboardingPageData> _pages(BuildContext context) {
    final s = AppStrings.of(context);
    return [
      _OnboardingPageData(
        emoji: '🧹',
        secondaryEmoji: '⚔️',
        title: s.onboardingTitle1,
        subtitle: s.onboardingSubtitle1,
        bgGradientColors: const [Color(0xFF6C63FF), Color(0xFF9D97FF)],
        iconBgColor: const Color(0xFFEDE9FF),
      ),
      _OnboardingPageData(
        emoji: '⭐',
        secondaryEmoji: '🏆',
        title: s.onboardingTitle2,
        subtitle: s.onboardingSubtitle2,
        bgGradientColors: const [Color(0xFFFF6B6B), Color(0xFFFF9B9B)],
        iconBgColor: const Color(0xFFFFE5E5),
      ),
      _OnboardingPageData(
        emoji: '👨‍👩‍👧‍👦',
        secondaryEmoji: '💪',
        title: s.onboardingTitle3,
        subtitle: s.onboardingSubtitle3,
        bgGradientColors: const [Color(0xFF4ECDC4), Color(0xFF6BCB77)],
        iconBgColor: const Color(0xFFE0FFF5),
      ),
    ];
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _onGetStarted() {
    context.go(AppRoutes.signIn);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages(context);
    final isLastPage = _currentPage == pages.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          // Page view
          PageView.builder(
            controller: _pageController,
            itemCount: pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, index) {
              final page = pages[index];
              return _OnboardingPage(data: page);
            },
          ),

          // Top-start: Language toggle
          PositionedDirectional(
            top: MediaQuery.of(context).padding.top + 12,
            start: 16,
            child: GestureDetector(
              onTap: () => ref.read(localeProvider.notifier).toggleLanguage(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
                ),
                child: Text(
                  ref.watch(localeProvider).languageCode == 'he' ? '🇬🇧 EN' : '🇮🇱 עב',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: KibblyTheme.textPrimary,
                  ),
                ),
              ),
            ),
          ),

          // Top: Skip button
          PositionedDirectional(
            top: MediaQuery.of(context).padding.top + 12,
            end: 16,
            child: AnimatedOpacity(
              opacity: isLastPage ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: TextButton(
                onPressed: isLastPage ? null : _onGetStarted,
                child: Text(
                  AppStrings.of(context).skip,
                  style: TextStyle(
                    color: KibblyTheme.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),

          // Bottom: Dot indicators + buttons
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  32, 24, 32, MediaQuery.of(context).padding.bottom + 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(pages.length, (i) {
                      final isActive = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 28 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: isActive
                              ? pages[_currentPage].bgGradientColors[0]
                              : KibblyTheme.textLight.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(5),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 28),

                  // Buttons
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: isLastPage
                        ? SizedBox(
                            key: const ValueKey('getStarted'),
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _onGetStarted,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    pages[_currentPage].bgGradientColors[0],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      KibblyTheme.radiusFull),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppStrings.of(context).getStarted,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('🚀',
                                      style: TextStyle(fontSize: 20)),
                                ],
                              ),
                            ),
                          )
                        : SizedBox(
                            key: const ValueKey('next'),
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () =>
                                  _goToPage(_currentPage + 1),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    pages[_currentPage].bgGradientColors[0],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      KibblyTheme.radiusFull),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppStrings.of(context).next,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_rounded),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Page Data ──────────────────────────────────────────────────

class _OnboardingPageData {
  final String emoji;
  final String secondaryEmoji;
  final String title;
  final String subtitle;
  final List<Color> bgGradientColors;
  final Color iconBgColor;

  _OnboardingPageData({
    required this.emoji,
    required this.secondaryEmoji,
    required this.title,
    required this.subtitle,
    required this.bgGradientColors,
    required this.iconBgColor,
  });
}

// ─── Individual Onboarding Page ─────────────────────────────────

class _OnboardingPage extends StatelessWidget {
  final _OnboardingPageData data;

  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: KibblyTheme.background,
      child: Column(
        children: [
          // Top illustration area
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    data.bgGradientColors[0],
                    data.bgGradientColors[1].withOpacity(0.6),
                    KibblyTheme.background,
                  ],
                  stops: const [0.0, 0.7, 1.0],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 1),
                    // Main illustration container
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Glow circle behind
                        Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.15),
                          ),
                        ),
                        Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                        // Main emoji
                        Text(
                          data.emoji,
                          style: const TextStyle(fontSize: 80),
                        ),
                        // Secondary emoji floating
                        Positioned(
                          top: 10,
                          right: 30,
                          child: Transform.rotate(
                            angle: 0.3,
                            child: Text(
                              data.secondaryEmoji,
                              style: const TextStyle(fontSize: 36),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(flex: 1),
                    // Floating decorative elements
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _FloatingDot(
                            color: Colors.white.withOpacity(0.3),
                            size: 12,
                          ),
                          _FloatingDot(
                            color: Colors.white.withOpacity(0.2),
                            size: 8,
                          ),
                          _FloatingDot(
                            color: Colors.white.withOpacity(0.25),
                            size: 16,
                          ),
                          _FloatingDot(
                            color: Colors.white.withOpacity(0.15),
                            size: 10,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),

          // Bottom text area
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Text(
                    data.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    data.subtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: KibblyTheme.textSecondary,
                          fontSize: 16,
                          height: 1.5,
                        ),
                  ),
                ],
              ),
            ),
          ),

          // Space for bottom bar
          const SizedBox(height: 140),
        ],
      ),
    );
  }
}

class _FloatingDot extends StatelessWidget {
  final Color color;
  final double size;

  const _FloatingDot({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
