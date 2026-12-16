import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const int _pagesCount = 3;

  bool get _isFirstPage => _currentPage == 0;
  bool get _isLastPage => _currentPage == _pagesCount - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  void _onNextPressed() {
    if (_isLastPage) {
      _goToLogin();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onBackPressed() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppConfigProvider provider = Provider.of<AppConfigProvider>(context);

    final List<_OnboardingData> pages = [
      _OnboardingData(
        image: "onboarding_1",
        title: context.localizations.onboarding1Title,
        description: context.localizations.onboarding1Description,
      ),
      _OnboardingData(
        image: "onboarding_2",
        title: context.localizations.onboarding2Title,
        description: context.localizations.onboarding2Description,
      ),
      _OnboardingData(
        image: "onboarding_3",
        title: context.localizations.onboarding3Title,
        description: context.localizations.onboarding3Description,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Top bar (back - logo - skip) ----------
              SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      "assets/images/logo_${provider.isDark ? "dark" : "light"}.png",
                      width: context.width * 0.4,
                    ),
                    if (!_isFirstPage)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _backButton(),
                      ),
                    if (!_isLastPage)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: _skipButton(),
                      ),
                  ],
                ),
              ),
              16.verticalSpacing,
              // ---------- Pages ----------
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) =>
                      _pageContent(pages[index], provider.isDark),
                ),
              ),
              16.verticalSpacing,
              FilledButton(
                onPressed: _onNextPressed,
                child: Text(
                  _isLastPage
                      ? context.localizations.getStarted
                      : context.localizations.next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pageContent(_OnboardingData data, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Center(
            child: Image.asset(
              "assets/images/${data.image}_${isDark ? "dark" : "light"}.png",
              fit: BoxFit.contain,
              // if the dark image doesn't exist, use the light one
              errorBuilder: (context, error, stackTrace) => Image.asset(
                "assets/images/${data.image}_light.png",
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.event_available_outlined,
                  size: 120,
                  color: context.colors.primary,
                ),
              ),
            ),
          ),
        ),
        16.verticalSpacing,
        Center(child: _pageIndicator()),
        24.verticalSpacing,
        Text(
          data.title,
          style: context.titleSmall?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
        16.verticalSpacing,
        Text(data.description, style: context.bodyMedium),
      ],
    );
  }

  Widget _pageIndicator() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_pagesCount, (index) {
        final bool isSelected = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isSelected ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isSelected
                ? context.colors.primary
                : context.colors.onSurfaceVariant.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }

  Widget _backButton() {
    return InkWell(
      onTap: _onBackPressed,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: context.colors.outline),
        ),
        child: Icon(Icons.chevron_left, color: context.colors.primary),
      ),
    );
  }

  Widget _skipButton() {
    return InkWell(
      onTap: _goToLogin,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: context.colors.outline),
        ),
        child: Text(
          context.localizations.skip,
          style: context.bodyMedium?.copyWith(
            color: context.colors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _OnboardingData {
  final String image;
  final String title;
  final String description;

  const _OnboardingData({
    required this.image,
    required this.title,
    required this.description,
  });
}
