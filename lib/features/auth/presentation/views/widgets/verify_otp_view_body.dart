import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:tasky/constants.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_pin_field.dart';
import 'package:tasky/core/data/models/verify_otp_args.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_state.dart';
import 'package:tasky/features/auth/presentation/views/widgets/copy_from_clipboard.dart';
import 'package:tasky/features/auth/presentation/views/widgets/did_not_receive_code.dart';
import 'package:tasky/features/auth/presentation/views/widgets/we_have_sent_code_to.dart';

class VerifyOtpViewBody extends StatefulWidget {
  const VerifyOtpViewBody({super.key, required this.args});
  final VerifyOtpArgs args;

  @override
  State<VerifyOtpViewBody> createState() => _VerifyOtpViewBodyState();
}

class _VerifyOtpViewBodyState extends State<VerifyOtpViewBody>
    with WidgetsBindingObserver {
  late final TextEditingController pinController;
  late final FocusNode focusNode;
  Timer? _timer;
  int _resendCount = 0;
  int _start = 60;
  bool _canResend = false;

  String? _detectedOtpCode;
  final int _otpLength = 6;

  void _startTimer() {
    if (_timer?.isActive ?? false) {
      _timer!.cancel();
    }

    setState(() {
      _canResend = false;
      _start = 60 + (60 * _resendCount);
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_start == 0) {
        setState(() {
          timer.cancel();
          _canResend = true;
        });
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  Future<void> _handleOtpVerification(String value) async {
    FocusScope.of(context).unfocus();

    await context.read<AuthCubit>().verifyOtp(
      email: widget.args.email,
      type: widget.args.type,
      token: value,
    );
  }

  void _onResendClicked() {
    if (_canResend) {
      setState(() {
        _resendCount++;
      });

      if (widget.args.type == OtpType.signup) {
        context.read<AuthCubit>().resendOtp(
          email: widget.args.email,
          type: OtpType.signup,
        );
      } else if (widget.args.type == OtpType.emailChange) {
        context.read<AuthCubit>().resendOtp(
          email: widget.args.email,
          type: OtpType.emailChange,
        );
      } else {
        context.read<AuthCubit>().resetPassword(email: widget.args.email);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    pinController = TextEditingController();
    focusNode = FocusNode();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkClipboard();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    pinController.dispose();
    focusNode.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkClipboard();
    }
  }

  Future<void> _checkClipboard() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      final text = clipboardData?.text?.trim();

      if (text != null &&
          text.length == _otpLength &&
          RegExp(r'^\d+$').hasMatch(text)) {
        if (pinController.text != text) {
          setState(() {
            _detectedOtpCode = text;
          });
          return;
        }
      }
    } catch (_) {}

    if (_detectedOtpCode != null) {
      setState(() {
        _detectedOtpCode = null;
      });
    }
  }

  void _pasteFromClipboard() {
    if (_detectedOtpCode != null) {
      pinController.text = _detectedOtpCode!;
      _handleOtpVerification(_detectedOtpCode!);
      setState(() {
        _detectedOtpCode = null;
      });
    }
  }

  String get timerText {
    final minutes = (_start ~/ 60).toString().padLeft(2, '0');
    final seconds = (_start % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthFormState>(
      listenWhen: (previous, current) => current is AuthNeedsVerification,
      listener: (context, state) {
        _startTimer();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 16),
              WeHaveSentCodeTo(email: widget.args.email),
              const SizedBox(height: 16),
              CopyFromClipboard(
                detectedOtpCode: _detectedOtpCode,
                onPaste: _pasteFromClipboard,
              ),
              const SizedBox(height: 16),
              CustomPinTextField(
                controller: pinController,
                focusNode: focusNode,
                length: _otpLength,
                onCompleted: _handleOtpVerification,
              ),
              const SizedBox(height: 24),
              if (!_canResend) DidNotReceiveCode(timerText: timerText),
              TextButton(
                onPressed: _canResend ? _onResendClicked : null,
                child: Text(
                  'auth.resend_code'.tr(),
                  style: TextStyle(
                    color: _canResend
                        ? context.color.textAction
                        : context.color.textHint.withValues(alpha: 0.5),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
