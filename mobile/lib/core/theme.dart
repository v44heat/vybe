import 'package:flutter/material.dart';

const ink = Color(0xFF17143A);
const marigold = Color(0xFFFFB627);

final vybeTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: ink)
      .copyWith(primary: ink, secondary: marigold),
  scaffoldBackgroundColor: const Color(0xFFF7F7FB),
  filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52))),
);
