class LangUtils {
  // 언어 코드 → 언어 이름 매핑
  static const Map<String, String> langCodeToName = {
    'ko': 'Korean',
    'en': 'English',
    'vi': 'Vietnamese',
    'ru': 'Russian',
    'zh': 'Chinese',
    'ja': 'Japanese',
    'es': 'Spanish',
    'uz': 'Uzbek',
    'th': 'Thai',
    'fr': 'French',
    'de': 'German',
    'hi': 'Hindi',
    // 필요한 경우 여기 추가
  };

  // 언어 코드로 언어 이름 가져오기
  static String getLanguageName(String code) {
    return langCodeToName[code] ?? 'Korean'; // 기본값은 English
  }
}
