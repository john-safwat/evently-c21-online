import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:evently_c21_online/data/models/category_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;
  bool _leaving = false;

  void _goTo(int page) {
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _finish() {
    if (_leaving) return;
    _leaving = true;
    context.read<AppConfigProvider>().completeTour();
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.localizations;
    final dark = context.watch<AppConfigProvider>().isDark;
    final slides = [
      ('sport', t.discoverTitle, t.discoverBody),
      ('meeting', t.organizeTitle, t.organizeBody),
      ('book_club', t.connectTitle, t.connectBody),
    ];
    final last = _index == slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        key: const Key('tourBack'),
                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        onPressed: () => _index == 0
                            ? Navigator.of(context).pop()
                            : _goTo(_index - 1),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      Expanded(
                        child: Center(
                          child: Image.asset(
                            'assets/images/logo_${dark ? 'dark' : 'light'}.png',
                            height: 27,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      TextButton(
                        key: const Key('skipTour'),
                        onPressed: _finish,
                        child: Text(t.skip),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: slides.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) {
                      final (category, title, description) = slides[i];
                      final image = CategoryModel.getById(category)
                          .getImage(dark);
                      return LayoutBuilder(
                        builder: (context, box) {
                          return SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: box.maxHeight,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Image.asset(
                                      image,
                                      width: double.infinity,
                                      fit: BoxFit.fitWidth,
                                      excludeFromSemantics: true,
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  Text(
                                    title,
                                    style: context.titleLarge?.copyWith(
                                      color: context.colors.primary,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    description,
                                    style: context.bodyLarge?.copyWith(
                                      height: 1.55,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < slides.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _index ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: i == _index
                              ? context.colors.primary
                              : context.colors.onSurface.withAlpha(65),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  child: FilledButton(
                    key: const Key('tourNext'),
                    onPressed: last ? _finish : () => _goTo(_index + 1),
                    child: Text(last ? t.getStarted : t.next),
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
