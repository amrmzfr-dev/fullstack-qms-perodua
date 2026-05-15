import "package:flutter/material.dart";

/// Visual tokens aligned with `perodua_qms_v4.html` prototype (dark-first).
abstract final class ProtoTokens {
  static const Color bg0 = Color(0xFF0A0A0A);
  static const Color bg1 = Color(0xFF111111);
  static const Color bg2 = Color(0xFF181818);
  static const Color bg3 = Color(0xFF202020);
  static const Color bg4 = Color(0xFF2A2A2A);

  static const Color text1 = Color(0xFFF2F2F2);
  static const Color text2 = Color(0xFF9A9A9A);
  static const Color text3 = Color(0xFF555555);

  static const Color border = Color(0x0FFFFFFF);
  static const Color border2 = Color(0x1CFFFFFF);

  static const Color green = Color(0xFF3DDB82);
  static const Color greenBg = Color(0x143DDB82);
  static const Color greenBorder = Color(0x333DDB82);

  static const Color amber = Color(0xFFF5A623);
  static const Color amberBg = Color(0x14F5A623);
  static const Color amberBorder = Color(0x33F5A623);

  static const Color blue = Color(0xFF5B9CF6);
  static const Color blueBg = Color(0x145B9CF6);
  static const Color blueBorder = Color(0x335B9CF6);

  static const Color red = Color(0xFFF87171);
  static const Color redBg = Color(0x14F87171);
  static const Color redBorder = Color(0x33F87171);

  static const Color purple = Color(0xFFA78BFA);
  static const Color purpleBg = Color(0x14A78BFA);

  static const Color onGreenButton = Color(0xFF071812);

  static const double r8 = 8;
  static const double r12 = 12;
  static const double r16 = 16;
  static const double r20 = 20;

  static Color scaffoldBg(Brightness b) =>
      b == Brightness.dark ? const Color(0xFF0D0D0D) : const Color(0xFFF2F2F7);

  static Color surface(Brightness b) => b == Brightness.dark ? bg2 : Colors.white;

  /// Hairlines / card edges in dark (~6% white), matching HTML `--bdr`.
  static Color borderFor(Brightness b) =>
      b == Brightness.dark ? const Color(0x0FFFFFFF) : const Color(0xFFE5E5EA);

  /// Text fields & controls in dark (~10% white). Do not use `border.withValues(alpha: …)` — that *replaces* alpha and blows out to 50% white.
  static Color fieldOutline(Brightness b) =>
      b == Brightness.dark ? const Color(0x1AFFFFFF) : const Color(0xFFC8C8CC);

  /// Row separators / interior rules (~8% white in dark).
  static Color divider(Brightness b) =>
      b == Brightness.dark ? const Color(0x14FFFFFF) : const Color(0xFFE5E5EA);

  static Color textPrimary(Brightness b) => b == Brightness.dark ? text1 : const Color(0xFF0F0F0F);

  static Color textSecondary(Brightness b) => b == Brightness.dark ? text2 : const Color(0xFF6C6C70);

  static Color textMuted(Brightness b) => b == Brightness.dark ? text3 : const Color(0xFF8E8E93);
}
