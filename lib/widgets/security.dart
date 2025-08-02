import 'package:websutility_unitedac/main.dart';

Map<String, String>? get headers {
  final String? token = globalSettingsProvider?.token;
  if (token != null && token.toString().trim().isNotEmpty) {
    return {
      'Authorization': 'Bearer $token',
    };
  }
  return null;
}
