import 'package:flutter/material.dart';

// ── Couleurs AgorAI ──────────────────────────────
const kBg = Color(0xFF0D0F14); // fond principal noir
const kSurface = Color(0xFF0F1923); // cartes / inputs
const kBorder = Color(0xFF1E293B); // bordures
const kGold = Color(0xFFD4A953); // accent principal or
const kGreen = Color(0xFF34D399); // civisme / succès
const kRed = Color(0xFFEF4444); // erreur
const kPink = Color(0xFFEC4899); // professeur
const kTextMain = Color(0xFFFFFFFF); // texte principal blanc
const kTextSub = Color(0xFF64748B); // texte secondaire gris
const kTextMuted = Color(0xFF334155); // texte désactivé

// ── Thème global ─────────────────────────────────
final appTheme = ThemeData(
  scaffoldBackgroundColor: kBg,
  colorScheme: const ColorScheme.dark(
    primary: kGold,
    secondary: kGreen,
    surface: kBg,
  ),
);
