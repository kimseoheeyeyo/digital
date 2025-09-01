import 'package:flutter/material.dart';

const MaterialColor payhelpSkyBlue = MaterialColor(
  0xFF96AED0, // 기본 색상
  <int, Color>{
    50: Color(0xFFF2F6FB),
    100: Color(0xFFDEE7F4),
    200: Color(0xFFC9D9ED),
    300: Color(0xFFB4CAE6),
    400: Color(0xFF96AED0), // 기준색 (중간톤)
    500: Color(0xFF7B96C2),
    600: Color(0xFF5F7DB4),
    700: Color(0xFF4D6BA5),
    800: Color(0xFF3B5997),
    900: Color(0xFF223F84),
  },
);

// ✅ 여기에 새로 추가해야 함
class CustomColors {
  static const userMessageColor = Color(0xFFF0F0F0); // 사용자 말풍선
  static const botMessageColor = Color(0xFFE3E3E3);  // 봇 말풍선
}