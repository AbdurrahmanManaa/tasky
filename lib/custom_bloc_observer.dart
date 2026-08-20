import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

class CustomBlocObserver extends BlocObserver {
  static const String _green = '\x1B[32m';
  static const String _blue = '\x1B[34m';
  static const String _yellow = '\x1B[33m';
  static const String _red = '\x1B[31m';
  static const String _reset = '\x1B[0m';

  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    log('$_green[CREATE]$_reset ${bloc.runtimeType}');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);

    if (change.currentState == change.nextState) return;

    log(
      '$_blue[CHANGE]$_reset ${bloc.runtimeType}\n'
      '  ├─ From: ${change.currentState}\n'
      '  └─ To:   ${change.nextState}',
    );
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    log(
      '$_red[ERROR]$_reset ${bloc.runtimeType}',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    log('$_yellow[CLOSE]$_reset ${bloc.runtimeType}');
  }
}
