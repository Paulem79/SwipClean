import 'package:flutter/material.dart';

const cream = Color(0xFFFFF4EA);
const ink = Color(0xFF231B3A);
const night = Color(0xFF14101F);
const keepColor = Color(0xFF2ED3A0);
const dropColor = Color(0xFFFF5C7A);
const violet = Color(0xFF7B5CFF);
const coral = Color(0xFFFF7A59);

const monthColors = [
  Color(0xFF7B5CFF), Color(0xFFFF7A59), Color(0xFF12A594), Color(0xFFE5489B), //
  Color(0xFF3B82F6), Color(0xFFF59E0B),
];

ThemeData appTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: violet, surface: cream),
  scaffoldBackgroundColor: cream,
  appBarTheme: const AppBarTheme(
    backgroundColor: cream,
    foregroundColor: ink,
    scrolledUnderElevation: 0,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
    ),
  ),
);
