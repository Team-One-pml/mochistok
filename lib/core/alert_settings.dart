import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Pengaturan peringatan, dipakai oleh halaman Pengaturan dan lonceng notifikasi.
class AlertSettings extends ChangeNotifier {
  AlertSettings._();
  static final AlertSettings instance = AlertSettings._();

  bool lowStock = true;
  bool expiry = true;
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    lowStock = prefs.getBool('set_low_stock') ?? true;
    expiry = prefs.getBool('set_expiry') ?? true;
    notifyListeners();
  }

  Future<void> setLowStock(bool value) async {
    lowStock = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('set_low_stock', value);
  }

  Future<void> setExpiry(bool value) async {
    expiry = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('set_expiry', value);
  }
}
