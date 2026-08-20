import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/core/services/notification_service.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/widgets/custom_button.dart';
import 'package:tasky/features/auth/presentation/views/signin_view.dart';
import 'package:tasky/features/on_boarding/data/models/on_boarding_item_model.dart';

class OnBoardingViewBody extends StatefulWidget {
  const OnBoardingViewBody({super.key});

  @override
  State<OnBoardingViewBody> createState() => _OnBoardingViewBodyState();
}

class _OnBoardingViewBodyState extends State<OnBoardingViewBody> {
  late final PageController _pageController;
  int _currentIndex = 0;

  late final List<OnBoardingItemModel> _onBoardingItems;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _onBoardingItems = getOnBoardingItems();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToSignIn(BuildContext context) async {
    final bool isGranted = await getIt<NotificationService>()
        .requestNotificationPermissions();

    if (context.mounted) {
      context.read<SettingsCubit>().setNotificationsEnabled(isGranted);

      context.read<SettingsCubit>().completeOnBoarding();
      Navigator.pushReplacementNamed(context, SignInView.routeName);
    }
  }

  void _toggleLanguage(BuildContext context, String currentLang) {
    final newLang = currentLang == 'ar' ? 'en' : 'ar';
    context.read<SettingsCubit>().updateLanguage(context, newLang);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final primaryColor = colors.primary;
    final secondaryTextColor = colors.textSecondary;

    final screenHeight = MediaQuery.sizeOf(context).height;
    final currentLang =
        EasyLocalization.of(context)?.currentLocale?.languageCode ?? 'en';

    final isLastPage = _currentIndex == _onBoardingItems.length - 1;

    return SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => _toggleLanguage(context, currentLang),
                    icon: Icon(
                      Icons.language_outlined,
                      size: 18,
                      color: primaryColor,
                    ),
                    label: Text(
                      currentLang == 'ar' ? 'English' : 'العربية',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                  ),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: isLastPage ? 0.0 : 1.0,
                    child: IgnorePointer(
                      ignoring: isLastPage,
                      child: TextButton(
                        onPressed: () => _navigateToSignIn(context),
                        child: Text(
                          'onboarding.skip'.tr(),
                          style: TextStyle(
                            fontSize: 16,
                            color: secondaryTextColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _onBoardingItems.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final item = _onBoardingItems[index];

                final String localizedHeader = item.header.tr();
                final bool hasBody = item.body?.isNotEmpty ?? false;
                final String localizedBody = hasBody ? item.body!.tr() : '';

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: screenHeight * 0.35,
                        child: SvgPicture.asset(
                          item.image,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        localizedHeader,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: screenHeight * 0.12,
                        child: localizedBody.isNotEmpty
                            ? Text(
                                localizedBody,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: secondaryTextColor,
                                  height: 1.5,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          DotsIndicator(
            animate: true,
            dotsCount: _onBoardingItems.length,
            position: _currentIndex.toDouble(),
            decorator: DotsDecorator(
              size: const Size.square(9.0),
              activeSize: const Size(18.0, 9.0),
              activeShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5.0),
              ),
              activeColor: primaryColor,
              color: secondaryTextColor.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: CustomButton(
              title: isLastPage
                  ? 'onboarding.lets_start'.tr()
                  : 'onboarding.next'.tr(),
              onPressed: () {
                if (!isLastPage) {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                } else {
                  _navigateToSignIn(context);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
