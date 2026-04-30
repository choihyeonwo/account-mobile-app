import 'package:flutter/material.dart';

/// 앱 전역 테마 상태. main.dart에서 구독해 MaterialApp.themeMode를 갱신한다.
final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);
