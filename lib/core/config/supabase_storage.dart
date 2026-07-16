import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class SupabaseStorage {
  static const echoPostsBucket = 'echo-posts';

  static String publicUrl(SupabaseClient client, String storagePath) {
    return client.storage.from(echoPostsBucket).getPublicUrl(storagePath);
  }
}
