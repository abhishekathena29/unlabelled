import 'package:flutter/material.dart';

/// Design tokens: warm cream-to-tan surfaces, a deep forest green brand
/// colour, a fresh "highlighter" green, and calm-but-clear status colours.
abstract final class AppColors {
  // Surfaces – the background is a soft vertical gradient.
  static const backgroundTop = Color(0xFFF5F2E3);
  static const backgroundMid = Color(0xFFEFE7CB);
  static const backgroundBottom = Color(0xFFE8D4A6);
  static const background = Color(0xFFF3EEDB);
  static const surface = Color(0xFFFAF7EC);
  static const surfaceMuted = Color(0xFFEDE6CF);
  static const border = Color(0xFFDCD2B4);

  // Brand.
  static const primary = Color(0xFF0F3D22);
  static const primaryLight = Color(0xFFDCE8CC);
  static const marker = Color(0xFF6CC04A);
  static const leaf = Color(0xFF7CC36B);

  // Text.
  static const ink = Color(0xFF14261A);
  static const inkSoft = Color(0xFF4E5B50);
  static const inkFaint = Color(0xFF8A8F7F);

  // Status colours.
  static const danger = Color(0xFFC2412D);
  static const dangerBg = Color(0xFFF6DED3);
  static const warning = Color(0xFFAE7A0A);
  static const warningBg = Color(0xFFF5E7C2);
  static const cross = Color(0xFFC8622A);
  static const crossBg = Color(0xFFF5DFCB);
  static const calm = Color(0xFF2D7480);
  static const calmBg = Color(0xFFDAEAE4);
  static const safe = Color(0xFF2E7D3E);
  static const safeBg = Color(0xFFDDEBCF);

  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundTop, backgroundMid, backgroundBottom],
    stops: [0, 0.55, 1],
  );
}

/// Shared corner shapes. The "leaf" shape (one sharp corner) is the signature
/// motif for primary buttons and selected chips.
abstract final class AppShapes {
  static BorderRadius leaf([double r = 22]) => BorderRadius.only(
        topLeft: Radius.circular(r),
        topRight: Radius.circular(r),
        bottomLeft: Radius.circular(r),
        bottomRight: Radius.circular(r * 0.28),
      );

  static const card = BorderRadius.all(Radius.circular(26));
}
