import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF9B5DE5); // สีม่วง
  static const secondary = Color(0xFFF15BB5); // สีชมพู
  static const accent = Color(0xFFFE6D73); // สีแดงอมชมพู
  static const background = Color(0xFF1A1A2E); // สีพื้นหลังเข้ม
  static const surface = Color(0xFF2E2E4E); // สีพื้นผิว
  static const cardBg = Color(0xFF3A3A5E); // สีพื้นหลังการ์ด
  static const textPrimary = Color(0xFFFFFFFF); // สีข้อความหลัก
  static const textSecondary = Color(0xFFB4B4C8); // สีข้อความรอง
}

TextStyle headingtextStyle = TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.bold,
  color: AppColors.primary,
);

TextStyle bodyTextStyle = TextStyle(
  fontSize: 16,
  color: AppColors.secondary,
);

