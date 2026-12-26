import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../supabase/supabase_config.dart';

/// Calls one of the project's Supabase Edge Functions as the signed-in user.
/// Throws if it cannot be reached or does not accept the request.
class AppFunctions {
  AppFunctions._();

  static const _limit = Duration(seconds: 15);

  static Future<Map<String, dynamic>> post(
    String function,
    Map<String, Object?> body,
  ) async {
    if (!SupabaseEnvConfig.isConfigured) {
      throw StateError('Supabase is not configured.');
    }
    final token =
        await FirebaseAuth.instance.currentUser?.getIdToken().timeout(_limit);
    if (token == null) throw StateError('Not signed in.');
    final response = await http
        .post(
          Uri.parse('${SupabaseEnvConfig.url}/functions/v1/$function'),
          headers: {
            'apikey': SupabaseEnvConfig.anonKey,
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(_limit);
    if (response.statusCode != 200) {
      throw http.ClientException('$function returned ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }
}
