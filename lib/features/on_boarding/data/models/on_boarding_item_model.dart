import 'package:tasky/core/utils/app_assets.dart';

class OnBoardingItemModel {
  final String header;
  final String? body;
  final String image;

  const OnBoardingItemModel({
    required this.header,
    this.body,
    required this.image,
  });
}

List<OnBoardingItemModel> getOnBoardingItems() => [
  const OnBoardingItemModel(
    header: 'onboarding.item1.header',
    body: 'onboarding.item1.body',
    image: AppAssets.imagesTaskList,
  ),
  const OnBoardingItemModel(
    header: 'onboarding.item2.header',
    body: 'onboarding.item2.body',
    image: AppAssets.imagesWorkTogether,
  ),
  const OnBoardingItemModel(
    header: 'onboarding.item3.header',
    body: 'onboarding.item3.body',
    image: AppAssets.imagesCompletedSteps,
  ),
  const OnBoardingItemModel(
    header: 'onboarding.item4.header',
    body: '',
    image: AppAssets.imagesDone,
  ),
];
