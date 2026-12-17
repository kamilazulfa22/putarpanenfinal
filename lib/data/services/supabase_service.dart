
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static SupabaseClient get client =>
      Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://klqtrmlqiyiwghhutmvc.supabase.co',
      anonKey: 'sb_publishable_zrpp8jaxhotkAvacgw-uVA_7FNJIDYZ',
    );
  }

  static User? get currentUser =>
      client.auth.currentUser;

  static String? get currentUserId =>
      currentUser?.id;

  static bool get isLoggedIn =>
      currentUser != null;

  static Future<void> signOut() async {
    await client.auth.signOut();
  }
}
