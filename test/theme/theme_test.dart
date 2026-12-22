import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finmirror/theme/fm_theme.dart';
import 'package:finmirror/theme/fm_tokens.dart';

void main() {
  group('tokens → ThemeData', () {
    test('浅色主题装配关键 token', () {
      final theme = FmTheme.light();
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, FmColors.background);
      expect(theme.colorScheme.primary, FmColors.primary);
      expect(theme.dividerColor, FmColors.divider);
      final palette = theme.extension<FmPalette>();
      expect(palette, isNotNull);
      expect(palette!.primary, FmColors.primary);
      expect(theme.textTheme.headlineLarge?.fontSize, FmText.h1.fontSize);
      expect(theme.textTheme.bodyLarge?.fontFamily, FmFontFamily.primary);
    });

    test('深色主题与浅色使用同一 token 结构', () {
      final dark = FmTheme.dark();
      expect(dark.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, FmPalette.dark.background);
      expect(dark.extension<FmPalette>()!.textPrimary, FmPalette.dark.textPrimary);
    });

    test('所有平台使用 Cupertino 过渡（含 Windows）', () {
      final theme = FmTheme.light();
      for (final platform in [
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.android,
      ]) {
        expect(
          theme.pageTransitionsTheme.builders[platform],
          isA<CupertinoPageTransitionsBuilder>(),
          reason: '$platform 应使用 iOS 风格过渡',
        );
      }
    });

    test('金额字体启用等宽数字', () {
      expect(
        FmText.amount.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(FmText.amount.fontSize, isNotNull);
    });
  });

  group('Token 约束', () {
    test('auditSource 检出裸色值与裸字号', () {
      expect(
        FmTokens.auditSource('color: Color(0xFFFF5900),'),
        hasLength(1),
      );
      expect(
        FmTokens.auditSource('style: TextStyle(fontSize: 17),'),
        hasLength(1),
      );
      expect(
        FmTokens.auditSource('style: FmText.title, color: FmColors.primary,'),
        isEmpty,
      );
    });

    test('页面与共享组件不出现裸色值/裸字号', () {
      final dirs = [
        'lib/features',
        'lib/shared',
        'lib/router',
      ];
      for (final dir in dirs) {
        for (final file in Directory(dir).listSync(recursive: true)) {
          if (file is! File || !file.path.endsWith('.dart')) continue;
          // 像素级校准层（pix_*）与编辑壳（edit_*）为截图直采特例，
          // 走 pix_tokens 自查体系，豁免通用 token 审计（规则见 FmTokens）。
          if (FmTokens.isAllowedFile(file.path)) continue;
          final source = file.readAsStringSync();
          expect(
            FmTokens.auditSource(source),
            isEmpty,
            reason: '${file.path} 含裸色值或裸字号，应改用 FmColors/FmText',
          );
        }
      }
    });

    test('主题 token 完备', () {
      expect(FmColors.category(0), isA<Color>());
      expect(FmRadius.card, isA<BorderRadius>());
      expect(FmSpace.s16, 16);
      expect(FmGrid.tabBarHeight, 49);
      expect(FmGrid.navBarHeight, 44);
    });
  });
}
