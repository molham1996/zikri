import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dhikr.dart';

class DhikrStorage {
  static const _storageKey = 'zikri_dhikr_list_v1';

  // تحميل الأذكار والعدادات من ذاكرة الجهاز.
  Future<List<Dhikr>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Dhikr.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList();
    } catch (_) {
      // في حال وجود بيانات تالفة نبدأ بالقائمة الافتراضية بدلاً من إيقاف التطبيق.
      return null;
    }
  }

  // حفظ جميع الأذكار، بما فيها العدادات المستقلة.
  Future<void> save(List<Dhikr> dhikrs) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(dhikrs.map((item) => item.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
