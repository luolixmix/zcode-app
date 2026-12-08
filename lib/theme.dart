import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'state/session_status.dart';

final class ZTPalette extends ThemeExtension<ZTPalette> {
  const ZTPalette({
    required this.bg,
    required this.surface,
    required this.surfaceHi,
    required this.surfaceHover,
    required this.field,
    required this.hairline,
    required this.hairlineBright,
    required this.accent,
    required this.onAccent,
    required this.accentSubtle,
    required this.accentBorder,
    required this.live,
    required this.danger,
    required this.warn,
    required this.textHi,
    required this.textLo,
    required this.textTertiary,
  });

  final Color bg;
  final Color surface;
  final Color surfaceHi;
  final Color surfaceHover;
  final Color field;
  final Color hairline;
  final Color hairlineBright;
  final Color accent;
  final Color onAccent;
  final Color accentSubtle;
  final Color accentBorder;
  final Color live;
  final Color danger;
  final Color warn;
  final Color textHi;
  final Color textLo;
  final Color textTertiary;

  Color statusColor(SessionStatus? status) => switch (status) {
    SessionStatus.live => live,
    SessionStatus.error => danger,
    SessionStatus.loading || null => warn,
  };

  @override
  ZTPalette copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceHi,
    Color? surfaceHover,
    Color? field,
    Color? hairline,
    Color? hairlineBright,
    Color? accent,
    Color? onAccent,
    Color? accentSubtle,
    Color? accentBorder,
    Color? live,
    Color? danger,
    Color? warn,
    Color? textHi,
    Color? textLo,
    Color? textTertiary,
  }) => ZTPalette(
    bg: bg ?? this.bg,
    surface: surface ?? this.surface,
    surfaceHi: surfaceHi ?? this.surfaceHi,
    surfaceHover: surfaceHover ?? this.surfaceHover,
    field: field ?? this.field,
    hairline: hairline ?? this.hairline,
    hairlineBright: hairlineBright ?? this.hairlineBright,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    accentSubtle: accentSubtle ?? this.accentSubtle,
    accentBorder: accentBorder ?? this.accentBorder,
    live: live ?? this.live,
    danger: danger ?? this.danger,
    warn: warn ?? this.warn,
    textHi: textHi ?? this.textHi,
    textLo: textLo ?? this.textLo,
    textTertiary: textTertiary ?? this.textTertiary,
  );

  @override
  ZTPalette lerp(ZTPalette? other, double t) {
    if (other == null) return this;
    return ZTPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHi: Color.lerp(surfaceHi, other.surfaceHi, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      field: Color.lerp(field, other.field, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      hairlineBright: Color.lerp(hairlineBright, other.hairlineBright, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSubtle: Color.lerp(accentSubtle, other.accentSubtle, t)!,
      accentBorder: Color.lerp(accentBorder, other.accentBorder, t)!,
      live: Color.lerp(live, other.live, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      textHi: Color.lerp(textHi, other.textHi, t)!,
      textLo: Color.lerp(textLo, other.textLo, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
    );
  }
}

/// Apple HIG-inspired semantic light & dark palettes.
abstract final class ZT {
  static const dark = ZTPalette(
    bg: Color(0xFF000000),
    surface: Color(0xFF1C1C1E),
    surfaceHi: Color(0xFF2C2C2E),
    surfaceHover: Color(0xFF3A3A3C),
    field: Color(0xFF2C2C2E),
    hairline: Color(0x3D545458),
    hairlineBright: Color(0x66545458),
    accent: Color(0xFF0A84FF),
    onAccent: Color(0xFFFFFFFF),
    accentSubtle: Color(0x260A84FF),
    accentBorder: Color(0x4D0A84FF),
    live: Color(0xFF30D158),
    danger: Color(0xFFFF453A),
    warn: Color(0xFFFF9F0A),
    textHi: Color(0xFFFFFFFF),
    textLo: Color(0x99EBEBF5),
    textTertiary: Color(0x66EBEBF5),
  );

  static const light = ZTPalette(
    bg: Color(0xFFF2F2F7),
    surface: Color(0xFFFFFFFF),
    surfaceHi: Color(0xFFFFFFFF),
    surfaceHover: Color(0xFFE5E5EA),
    field: Color(0xFFEEEEF3),
    hairline: Color(0x1F3C3C43),
    hairlineBright: Color(0x333C3C43),
    accent: Color(0xFF007AFF),
    onAccent: Color(0xFFFFFFFF),
    accentSubtle: Color(0x14007AFF),
    accentBorder: Color(0x38007AFF),
    live: Color(0xFF34C759),
    danger: Color(0xFFFF3B30),
    warn: Color(0xFFFF9500),
    textHi: Color(0xFF000000),
    textLo: Color(0x993C3C43),
    textTertiary: Color(0x663C3C43),
  );

  static ZTPalette paletteOf(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static ThemeData theme(Brightness brightness) {
    final p = paletteOf(brightness);
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: p.accent,
          brightness: brightness,
        ).copyWith(
          primary: p.accent,
          onPrimary: p.onAccent,
          secondary: p.accent,
          surface: p.surface,
          onSurface: p.textHi,
          onSurfaceVariant: p.textLo,
          error: p.danger,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: p.textHi.withValues(alpha: 0.04),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: p.accent,
        scaffoldBackgroundColor: p.bg,
        barBackgroundColor: p.surface,
      ),
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.textHi,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 48,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.35,
          color: p.textHi,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.hairline,
        thickness: 0.5,
        space: 0.5,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surfaceHi,
        elevation: isDark ? 0 : 8,
        shadowColor: Colors.black.withValues(alpha: 0.14),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isDark
              ? BorderSide(color: p.hairline, width: 0.5)
              : BorderSide.none,
        ),
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: p.textHi,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surfaceHi,
        elevation: 10,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.45 : 0.16),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: p.hairline, width: 0.5),
        ),
        textStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: p.textHi,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: p.field,
        hintStyle: TextStyle(color: p.textTertiary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.surfaceHi,
        contentTextStyle: TextStyle(
          fontSize: 13.5,
          color: p.textHi,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.hairline, width: 0.5),
        ),
        elevation: 4,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        elevation: 0,
        extendedTextStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.live
              : (isDark
                  ? const Color(0xFF39393D)
                  : const Color(0xFFE9E9EA)),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.accent,
        unselectedLabelColor: p.textLo,
        indicator: ShapeDecoration(
          color: p.accentSubtle,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        indicatorSize: TabBarIndicatorSize.label,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
      listTileTheme: ListTileThemeData(
        iconColor: p.textLo,
        textColor: p.textHi,
        subtitleTextStyle: TextStyle(color: p.textLo),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: p.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}

extension ZTContext on BuildContext {
  ZTPalette get zt =>
      Theme.of(this).extension<ZTPalette>() ??
      ZT.paletteOf(Theme.of(this).brightness);
}

const String kMonoFamily = 'JetBrainsMono';

TextStyle zrMono({
  double fontSize = 11,
  FontWeight weight = FontWeight.w600,
  Color? color,
  double letterSpacing = 0.2,
}) => TextStyle(
  fontFamily: kMonoFamily,
  fontSize: fontSize,
  fontWeight: weight,
  letterSpacing: letterSpacing,
  color: color,
  fontFeatures: const [FontFeature.tabularFigures()],
);

TextStyle zrTabular({
  double fontSize = 13,
  FontWeight weight = FontWeight.w600,
  Color? color,
  double letterSpacing = -0.2,
}) => TextStyle(
  fontSize: fontSize,
  fontWeight: weight,
  letterSpacing: letterSpacing,
  color: color,
  fontFeatures: const [FontFeature.tabularFigures()],
);
