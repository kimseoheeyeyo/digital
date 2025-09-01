import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/translated_ko.dart';

class LangService {
  static String _lang = 'ko';
  static const _key = 'selectedLang';

  static String get lang => _lang;

  // 선택한 언어를 저장, SharedPreferences에 저장
  static Future<void> setLang(String newLang) async {
    _lang = newLang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, newLang);
  }

  // 저장된 언어를 SharedPreferences 불러옴
  static Future<void> loadLang() async {
    final prefs = await SharedPreferences.getInstance();
    _lang = prefs.getString(_key) ?? 'ko';
  }

//------------------------------------------- 번역 ui -------------------------------------------
  static Map<String, String> _translatedJson = {}; // ✅ 선언 추가

  static void setTranslatedTexts(Map<String, String> translated) {
    _translatedJson = translated;
  }

  static String t(String key) {
    try {
      if (_lang == 'ko') {
        return flattenedKo[key] ?? key;
      } else {
        return _translatedJson[key] ?? key;
      }
    } catch (e) {
      return key;
    }
  }

  // 배열형 키에 대해 번역된 텍스트 리스트 반환
  static List<String> tList(String baseKey, int count) {
    return List.generate(count, (i) => t('$baseKey.$i'));
  }

}
