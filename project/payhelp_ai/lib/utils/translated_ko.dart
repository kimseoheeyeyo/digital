import 'package:payhelp_ai/utils/translatedKoPart1.dart';
import 'package:payhelp_ai/utils/translatedKoPart2.dart';

/// 전체 한국어 번역을 하나의 Map으로 합칩니다.
/// `flattenedKoPart1`, `flattenedKoPart2`는 이미 flattenJson() 함수로 처리된 결과입니다.

final Map<String, String> flattenedKo = {
  ...flattenedKoPart1,
  ...flattenedKoPart2,
};
