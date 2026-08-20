import 'package:flutter/material.dart';
import 'package:tasky/core/widgets/root_will_pop_scope.dart';
import 'package:tasky/features/on_boarding/presentation/views/widgets/on_boarding_view_body.dart';

class OnBoardingView extends StatelessWidget {
  const OnBoardingView({super.key});

  static const String routeName = '/onBoarding';

  @override
  Widget build(BuildContext context) {
    return const RootWillPopScope(
      child: Scaffold(body: SafeArea(child: OnBoardingViewBody())),
    );
  }
}
