import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'fm_tokens.dart';

/// 主题装配：Material ThemeData + Cupertino 覆盖 + FmPalette 扩展。
abstract final class FmTheme {
  static ThemeData light() => _build(Brightness.light, FmPalette.light);

  static ThemeData dark() => _build(Brightness.dark, FmPalette.dark);

  static ThemeData _build(Brightness brightness, FmPalette palette) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: FmFontFamily.primary,
      fontFamilyFallback: FmFontFamily.fallback,
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: palette.primary,
        onPrimary: Colors.white,
        secondary: palette.primary,
        onSecondary: Colors.white,
        error: FmColors.error,
        onError: Colors.white,
        surface: palette.surface,
        onSurface: palette.textPrimary,
      ),
      dividerColor: palette.divider,
      splashFactory: NoSplash.splashFactory,
      visualDensity: VisualDensity.standard,
      extensions: [palette],
    );

    return base.copyWith(
      textTheme: _textTheme(palette),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: palette.primary,
        scaffoldBackgroundColor: palette.background,
        barBackgroundColor: palette.surface,
        textTheme: CupertinoTextThemeData(
          navTitleTextStyle: FmText.title.copyWith(color: palette.textPrimary),
          navLargeTitleTextStyle:
              FmText.h1.copyWith(color: palette.textPrimary),
          textStyle: FmText.body.copyWith(color: palette.textPrimary),
          tabLabelTextStyle: FmText.micro.copyWith(color: palette.textSecondary),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.surface,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: FmText.title.copyWith(color: palette.textPrimary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: palette.surface,
        selectedItemColor: palette.primary,
        unselectedItemColor: palette.textSecondary,
        type: BottomNavigationBarType.fixed,
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: FmRadius.card,
          side: BorderSide(
            color: isDark ? palette.divider : Colors.transparent,
            width: FmBorder.hairline,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        shape: const RoundedRectangleBorder(borderRadius: FmRadius.card),
        titleTextStyle: FmText.title.copyWith(color: palette.textPrimary),
        contentTextStyle: FmText.bodyS.copyWith(color: palette.textSecondary),
      ),
      dividerTheme: DividerThemeData(
        color: palette.divider,
        thickness: FmBorder.hairline,
        space: FmBorder.hairline,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.primary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : (isDark ? const Color(0xFF8E8E93) : Colors.white),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.primary
              : (isDark ? const Color(0xFF39393D) : const Color(0xFFE9E9EA)),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          // Windows 桌面同样使用 iOS 风格过渡（本项目要求）
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _textTheme(FmPalette palette) {
    TextStyle c(TextStyle s) => s.copyWith(color: palette.textPrimary);
    return TextTheme(
      displayLarge: c(FmText.display),
      headlineLarge: c(FmText.h1),
      headlineMedium: c(FmText.h2),
      headlineSmall: c(FmText.h3),
      titleLarge: c(FmText.title),
      titleMedium: c(FmText.bodyL),
      bodyLarge: c(FmText.body),
      bodyMedium: c(FmText.bodyS),
      bodySmall: c(FmText.caption),
      labelLarge: c(FmText.button),
      labelSmall: c(FmText.micro),
    );
  }

  /// 便捷读取当前主题扩展色板。
  static FmPalette paletteOf(BuildContext context) =>
      Theme.of(context).extension<FmPalette>() ?? FmPalette.light;
}
