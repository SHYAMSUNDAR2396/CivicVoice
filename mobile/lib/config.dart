import 'package:flutter/foundation.dart';

// Web is served by the backend itself, so it uses a relative path. 10.0.2.2 is the Android emulator.
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: kIsWeb ? '/api' : 'http://10.0.2.2:8000/api',
);
