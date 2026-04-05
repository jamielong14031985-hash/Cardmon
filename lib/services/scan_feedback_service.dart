import 'package:flutter/services.dart';

class ScanFeedbackService {
  static Future<void> success() async {
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 50));
    await HapticFeedback.lightImpact();
  }

  static Future<void> error() async {
    await HapticFeedback.vibrate();
  }

  static Future<void> warning() async {
    await HapticFeedback.heavyImpact();
  }

  static Future<void> scanStarted() async {
    await HapticFeedback.selectionClick();
  }
}