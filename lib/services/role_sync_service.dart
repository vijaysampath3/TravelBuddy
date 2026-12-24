import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../supabase/supabase_config.dart';

/// Tells the backend which portal (Traveller or Buddy) the user signed in to,
/// so the admin panel can list them correctly.
///
/// The backend keeps the first choice, so sending it again is harmless. This
/// never throws: a failure must not get in the way of signing in, and the role
/// is sent again the next time the app starts.
class RoleSyncService {
  RoleSyncService._();

  static Future<void> report(User user, String role) async {
    if (!SupabaseEnvConfig.isConfigured) return;
    try {
      final token = await user.getIdToken();
      if (token == null) return;
      final response = await http
          .post(
            Uri.parse('${SupabaseEnvConfig.url}/functions/v1/app-role'),
            headers: {
              'apikey': SupabaseEnvConfig.anonKey,
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'role': role}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        debugPrint('Role sync failed (${response.statusCode}).');
      }
    } catch (error) {
      debugPrint('Role sync error: $error');
    }
  }
}
