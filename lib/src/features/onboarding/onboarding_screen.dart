import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  var _index = 0;

  static const _pages = [
    (
      'Curated reads',
      'Find trending, new, and best-rated books from Google Books.',
      Icons.explore_rounded,
    ),
    (
      'Your offline shelf',
      'Save favorites and library books locally for later.',
      Icons.library_books_rounded,
    ),
    (
      'Made for focus',
      'Search, preview, and read with a calm premium interface.',
      Icons.chrome_reader_mode_rounded,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => context.go('/auth'),
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (value) => setState(() => _index = value),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return AnimatedPadding(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Icon(
                            page.$3,
                            size: 104,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 34),
                        Text(
                          page.$1,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          page.$2,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (dot) => AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: dot == _index ? 28 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dot == _index
                        ? scheme.primary
                        : scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: FilledButton.icon(
                onPressed: () {
                  if (_index == _pages.length - 1) {
                    context.go('/auth');
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                    );
                  }
                },
                icon: Icon(
                  _index == _pages.length - 1
                      ? Icons.arrow_forward_rounded
                      : Icons.keyboard_arrow_right_rounded,
                ),
                label: Text(
                  _index == _pages.length - 1 ? 'Get Started' : 'Continue',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
