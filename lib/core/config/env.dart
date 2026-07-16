import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class Env {
  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ??
      dotenv.env['EXPO_PUBLIC_SUPABASE_URL'] ??
      dotenv.env['NEXT_PUBLIC_SUPABASE_URL'] ??
      '';

  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ??
      dotenv.env['EXPO_PUBLIC_SUPABASE_PUBLISHABLE_KEY'] ??
      dotenv.env['NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY'] ??
      '';

  static bool get isConfigured => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static String get googleWebClientId =>
      dotenv.env['GOOGLE_WEB_CLIENT_ID'] ??
      dotenv.env['EXPO_PUBLIC_GOOGLE_WEB_CLIENT_ID'] ??
      dotenv.env['NEXT_PUBLIC_GOOGLE_WEB_CLIENT_ID'] ??
      '';
}
