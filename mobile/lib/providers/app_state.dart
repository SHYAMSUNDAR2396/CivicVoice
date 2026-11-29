import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  String responseLanguage = 'ta';

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    responseLanguage = p.getString('responseLanguage') ?? 'ta';
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    responseLanguage = lang;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString('responseLanguage', lang);
  }
}
