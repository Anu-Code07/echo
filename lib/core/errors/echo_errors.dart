import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String friendlySupabaseError(Object error) {
  if (error is AuthException) {
    final message = error.message.trim();
    if (message == 'Not authenticated' || message.contains('JWT')) {
      return 'Your session expired. Please sign in again.';
    }
    if (message.contains('Invalid login credentials')) {
      return 'This account uses Google sign-in. Tap Continue with Google below.';
    }
    if (message.toLowerCase().contains('rate limit')) {
      return 'Too many emails sent. Wait about an hour, or tap Continue with Google.';
    }
    return message.isNotEmpty ? message : 'Sign in failed. Please try again.';
  }

  if (error is PostgrestException) {
    if (error.code == 'PGRST202') {
      return 'The server is still syncing. Pull to refresh in a moment.';
    }
    if (error.code == '42501' || error.message.toLowerCase().contains('row-level security')) {
      return 'You do not have permission to share this. Try signing out and back in.';
    }
    if (error.code == '23503') {
      return 'Your profile is not ready yet. Sign out, sign in again, then try sharing.';
    }
    if (error.code == '23505' || error.message.toLowerCase().contains('duplicate key')) {
      return 'You already reacted with that emoji.';
    }
    return error.message.isNotEmpty ? error.message : 'Could not save to Echo. Please try again.';
  }

  if (error is StorageException) {
    final message = error.message.trim();
    if (message.toLowerCase().contains('bucket') && message.toLowerCase().contains('not found')) {
      return 'Storage is not set up yet. Run migration 008 in Supabase SQL Editor, then try again.';
    }
    if (message.toLowerCase().contains('mime') || message.toLowerCase().contains('not allowed')) {
      return 'This file type is not supported. Try a photo or MP4 video.';
    }
    if (message.toLowerCase().contains('size') || message.toLowerCase().contains('maximum')) {
      return 'That file is too large. Try a smaller photo or shorter video.';
    }
    if (message.toLowerCase().contains('row-level security') || message.toLowerCase().contains('policy')) {
      return 'Upload blocked. Sign out and sign in again, then retry.';
    }
    return message.isNotEmpty ? message : 'Could not upload media. Please try again.';
  }

  if (error is PlatformException) {
    return friendlyPlatformError(error);
  }

  final text = error.toString();
  if (text.contains('Not authenticated')) {
    return 'Your session expired. Please sign in again.';
  }
  if (text.contains('StorageException')) {
    return 'Could not upload media. Check your connection and try again.';
  }
  if (text.contains('PostgrestException')) {
    return 'Could not reach Echo right now. Pull to refresh.';
  }
  if (text.contains('camera') || text.contains('Camera')) {
    return 'Camera is not available. Try again or use a real device.';
  }
  if (text.contains('permission') || text.contains('Permission')) {
    return 'Permission denied. Allow camera or mic in Settings.';
  }

  // Prefer real message over a vague fallback when available.
  if (error is Exception) {
    final message = error.toString().replaceFirst(RegExp(r'^Exception:?\s*'), '').trim();
    if (message.isNotEmpty && message != 'null') return message;
  }

  return 'Something went wrong. Please try again.';
}

String friendlyPlatformError(PlatformException error) {
  final code = error.code.toLowerCase();
  final message = (error.message ?? '').toLowerCase();

  if (code.contains('camera') || message.contains('camera') || code == 'no_available_camera') {
    return 'Camera not available on this device. Use a phone or enable the emulator camera.';
  }
  if (code.contains('permission') || message.contains('permission') || code.contains('denied')) {
    return 'Permission needed. Allow camera or microphone in Settings.';
  }
  if (code.contains('microphone') || message.contains('audio') || message.contains('record')) {
    return 'Microphone permission is required for voice notes.';
  }
  if (error.message != null && error.message!.trim().isNotEmpty) {
    return error.message!.trim();
  }
  return 'Could not open camera. Try again on a real device.';
}

bool isAuthError(Object error) {
  if (error is AuthException) return true;
  return error.toString().contains('Not authenticated');
}

String friendlyCaptureError(Object error) => friendlySupabaseError(error);
