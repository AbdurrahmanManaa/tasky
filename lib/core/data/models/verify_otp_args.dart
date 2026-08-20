import 'package:supabase_flutter/supabase_flutter.dart';

class VerifyOtpArgs {
  final String email;
  final OtpType type;

  VerifyOtpArgs({required this.email, required this.type});
}
