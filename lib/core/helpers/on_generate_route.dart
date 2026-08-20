import 'package:flutter/material.dart';
import 'package:tasky/core/presentation/views/change_email_view.dart';
import 'package:tasky/features/auth/presentation/views/forgot_password_view.dart';
import 'package:tasky/features/auth/presentation/views/signin_view.dart';
import 'package:tasky/features/auth/presentation/views/signup_view.dart';
import 'package:tasky/features/auth/presentation/views/verify_otp_view.dart';
import 'package:tasky/core/presentation/views/change_password_view.dart';
import 'package:tasky/features/on_boarding/presentation/views/on_boarding_view.dart';
import 'package:tasky/core/presentation/views/secure_account_view.dart';
import 'package:tasky/features/tasks/presentation/views/task_form_view.dart';
import 'package:tasky/core/presentation/views/main_view.dart';
import 'package:tasky/core/presentation/views/user_details_view.dart';

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case OnBoardingView.routeName:
      return MaterialPageRoute(builder: (_) => const OnBoardingView());
    case SignInView.routeName:
      return MaterialPageRoute(builder: (_) => const SignInView());
    case SignUpView.routeName:
      return MaterialPageRoute(builder: (_) => const SignUpView());
    case SecureAccountView.routeName:
      return MaterialPageRoute(builder: (_) => const SecureAccountView());
    case ForgotPasswordView.routeName:
      return MaterialPageRoute(builder: (_) => const ForgotPasswordView());
    case VerifyOtpView.routeName:
      return MaterialPageRoute(
        builder: (_) => const VerifyOtpView(),
        settings: settings,
      );
    case ChangeEmailView.routeName:
      return MaterialPageRoute(
        builder: (_) => const ChangeEmailView(),
        settings: settings,
      );
    case ChangePasswordView.routeName:
      return MaterialPageRoute(
        builder: (_) => const ChangePasswordView(),
        settings: settings,
      );
    case MainView.routeName:
      return MaterialPageRoute(builder: (_) => const MainView());
    case TaskFormView.routeName:
      return MaterialPageRoute(
        builder: (_) => const TaskFormView(),
        settings: settings,
      );
    case UserDetailsView.routeName:
      return MaterialPageRoute(builder: (_) => const UserDetailsView());
    default:
      return MaterialPageRoute(builder: (_) => const Scaffold());
  }
}
