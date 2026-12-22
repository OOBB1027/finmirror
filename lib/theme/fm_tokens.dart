import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Design Tokens 唯一真源（docs/design/tokens.md）。
/// 页面禁止出现裸色值/裸字号，一切经本文件取用。
/// 标注：I = 设计推断待校准；D = 本项目新增。

abstract final class FmColors {
  // 主色（I: tokens.md 校准项 #1，候选 #FF5900）
  static const primary = Color(0xFFFF5900);
  static const primaryPressed = Color(0xFFE04F00); // D
  static const primaryDisabled = Color(0xFFFFB38F); // D
  static const primaryContainer = Color(0xFFFFF1E8); // D

  // 背景与表面
  static const background = Color(0xFFF5F5F5); // E4 候选 / I
  static const surface = Color(0xFFFFFFFF); // E4 候选 / I
  static const surfaceAlt = Color(0xFFFAFAFA); // D

  // 文字
  static const textPrimary = Color(0xFF333333); // E4 候选 / I
  static const textSecondary = Color(0xFF999999); // E4 候选 / I
  static const textTertiary = Color(0xFFBBBBBB); // D

  // 分隔
  static const divider = Color(0xFFEEEEEE); // E4 候选 / I
  static const dividerStrong = Color(0xFFDCDCDC); // D

  // 语义色（I: 校准项 #2 红涨绿跌）
  static const income = Color(0xFFE64545);
  static const expense = Color(0xFF333333);
  static const loss = Color(0xFF2FA36B);
  static const warning = Color(0xFFFF8F1F); // D
  static const error = Color(0xFFE64545); // D
  static const success = Color(0xFF34A853); // D
  static const overlayScrim = Color(0x66000000); // D

  // 导入语义色（D）
  static const importSuccess = Color(0xFF34A853);
  static const importPartial = Color(0xFFFF8F1F);
  static const importFail = Color(0xFFE64545);
  static const autoTagBg = Color(0xFFF0F0F0);
  static const autoTagText = Color(0xFF999999);
  static const chartGrid = Color(0xFFE8E8E8);
  static const amountHidden = Color(0xFF999999);

  // 页面实现补充（D，均为 components.md 中给出的具体色）
  static const skeletonBase = Color(0xFFEFEFEF);
  static const skeletonHighlight = Color(0xFFE3E3E3);
  static const errorRowBg = Color(0xFFFFF4EC); // 导入异常行底
  static const pressedOverlay = Color(0x14000000); // 行按下 8% 灰
  static const chipBg = Color(0xFFF5F5F5); // chip 未选中底（= background）
  static const toastBg = Color(0xE6333333); // toast 90% 深灰
  static const chartSeriesIncome = Color(0xFFE64545);
  static const chartSeriesExpense = Color(0xFF7A8FA6); // 支出柱中性蓝灰
  static const chartSeriesNet = Color(0xFFFF8F1F);

  // 分类 12 色（D，tokens.md §5）
  static const catFood = Color(0xFFFF7043);
  static const catTransport = Color(0xFF42A5F5);
  static const catShopping = Color(0xFFAB47BC);
  static const catHousing = Color(0xFF26A69A);
  static const catEntertainment = Color(0xFFFFCA28);
  static const catMedical = Color(0xFFEF5350);
  static const catEducation = Color(0xFF5C6BC0);
  static const catCommunication = Color(0xFF29B6F6);
  static const catSalary = Color(0xFF66BB6A);
  static const catInvestment = Color(0xFF8D6E63);
  static const catTransfer = Color(0xFF78909C);
  static const catOther = Color(0xFFBDBDBD);

  /// 分类色序号（1–12）→ 颜色；越界回落 catOther。
  static Color category(int colorIndex) {
    const palette = [
      catFood,
      catTransport,
      catShopping,
      catHousing,
      catEntertainment,
      catMedical,
      catEducation,
      catCommunication,
      catSalary,
      catInvestment,
      catTransfer,
      catOther,
    ];
    if (colorIndex < 1 || colorIndex > palette.length) return catOther;
    return palette[colorIndex - 1];
  }
}

/// 字体栈（tokens.md §3 / visual-spec §4）：
/// iOS: PingFang SC + SF Pro Text；Windows: Microsoft YaHei UI + Segoe UI。
abstract final class FmFontFamily {
  static const List<String> fallback = [
    'PingFang SC',
    'Microsoft YaHei UI',
    'Segoe UI',
    'Hiragino Sans GB',
    'Noto Sans CJK SC',
    'sans-serif',
  ];

  static String? get primary {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return 'PingFang SC';
    }
    return 'Microsoft YaHei UI';
  }
}

abstract final class FmText {
  static TextStyle _style({
    required double size,
    required FontWeight weight,
    required double height,
    bool tabular = false,
  }) =>
      TextStyle(
        fontSize: size,
        fontWeight: weight,
        height: height / size,
        fontFamily: FmFontFamily.primary,
        fontFamilyFallback: FmFontFamily.fallback,
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      );

  // 字号/字重/行高（tokens.md §3，全部 I 待校准）
  static final display = _style(size: 32, weight: FontWeight.w600, height: 40);
  static final h1 = _style(size: 28, weight: FontWeight.w600, height: 36, tabular: true);
  static final h2 = _style(size: 24, weight: FontWeight.w600, height: 32, tabular: true);
  static final h3 = _style(size: 20, weight: FontWeight.w600, height: 28, tabular: true);
  static final title = _style(size: 17, weight: FontWeight.w600, height: 24);
  static final bodyL = _style(size: 16, weight: FontWeight.w400, height: 24);
  static final body = _style(size: 15, weight: FontWeight.w400, height: 22);
  static final bodyS = _style(size: 13, weight: FontWeight.w400, height: 18);
  static final caption = _style(size: 12, weight: FontWeight.w400, height: 16, tabular: true);
  static final micro = _style(size: 11, weight: FontWeight.w400, height: 14);
  static final nano = _style(size: 9, weight: FontWeight.w500, height: 12);

  /// 主按钮文字（bodyL + 500）
  static final button = _style(size: 16, weight: FontWeight.w500, height: 24);

  /// 金额数字（title + tabular）
  static final amount = _style(size: 17, weight: FontWeight.w600, height: 24, tabular: true);
}

abstract final class FmSpace {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16; // 页面横向安全边距
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;
}

abstract final class FmRadius {
  static const double s = 4;
  static const double m = 8;
  static const double l = 12; // I: 校准项 #6
  static const double xl = 16;
  static const double pill = 999;

  static const BorderRadius card = BorderRadius.all(Radius.circular(l));
  static const BorderRadius bm = BorderRadius.all(Radius.circular(m));
}

abstract final class FmBorder {
  static const double hairline = 0.5; // I
}

abstract final class FmShadow {
  /// D（校准项 #11）：普通卡片不用阴影，仅浮层。
  static const card = BoxShadow(
    color: Color(0x0F000000),
    blurRadius: 8,
    offset: Offset(0, 2),
  );

  static const sheet = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 12,
    offset: Offset(0, -2),
  );
}

abstract final class FmGrid {
  static const double pageMargin = 16; // I
  static const double pageMarginWide = 24; // 大屏 ≥ 600
  static const double maxContentWidth = 720; // I
  static const double bannerMaxWidth = 688;

  // 行高（I: 校准项 #9）
  static const double rowHeightSingle = 56;
  static const double rowHeightDouble = 64;
  static const double rowHeightAvatar = 72;
  static const double rowHeightSettingWithSub = 68;

  static const double cardGapSameGroup = 8;
  static const double cardGapCrossGroup = 16;

  /// 双卡左右比例（I: 校准项 #8）
  static const double dualCardLeftRatio = 0.54;
  static const double dualCardRightRatio = 0.46;

  // 导航与 Tab（I: 校准项 #7）
  static const double navBarHeight = 44;
  static const double tabBarHeight = 49;

  /// 安全区/底部（tokens.md §4.2）
  static const double listBottomPadding = FmSpace.s16;
}

/// 深色表（D，二期）。通过 ThemeExtension 注入。
@immutable
class FmPalette extends ThemeExtension<FmPalette> {
  const FmPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.divider,
    required this.dividerStrong,
    required this.primary,
    required this.primaryContainer,
    required this.income,
    required this.loss,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color divider;
  final Color dividerStrong;
  final Color primary;
  final Color primaryContainer;
  final Color income;
  final Color loss;

  static const light = FmPalette(
    background: FmColors.background,
    surface: FmColors.surface,
    surfaceAlt: FmColors.surfaceAlt,
    textPrimary: FmColors.textPrimary,
    textSecondary: FmColors.textSecondary,
    textTertiary: FmColors.textTertiary,
    divider: FmColors.divider,
    dividerStrong: FmColors.dividerStrong,
    primary: FmColors.primary,
    primaryContainer: FmColors.primaryContainer,
    income: FmColors.income,
    loss: FmColors.loss,
  );

  static const dark = FmPalette(
    background: Color(0xFF121212),
    surface: Color(0xFF1E1E1E),
    surfaceAlt: Color(0xFF252525),
    textPrimary: Color(0xFFE6E6E6),
    textSecondary: Color(0xFF9E9E9E),
    textTertiary: Color(0xFF6E6E6E),
    divider: Color(0xFF2C2C2C),
    dividerStrong: Color(0xFF3A3A3A),
    primary: Color(0xFFFF7A33),
    primaryContainer: Color(0xFF3A2214),
    income: Color(0xFFFF6B6B),
    loss: Color(0xFF4CC98A),
  );

  @override
  FmPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? divider,
    Color? dividerStrong,
    Color? primary,
    Color? primaryContainer,
    Color? income,
    Color? loss,
  }) =>
      FmPalette(
        background: background ?? this.background,
        surface: surface ?? this.surface,
        surfaceAlt: surfaceAlt ?? this.surfaceAlt,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        textTertiary: textTertiary ?? this.textTertiary,
        divider: divider ?? this.divider,
        dividerStrong: dividerStrong ?? this.dividerStrong,
        primary: primary ?? this.primary,
        primaryContainer: primaryContainer ?? this.primaryContainer,
        income: income ?? this.income,
        loss: loss ?? this.loss,
      );

  @override
  FmPalette lerp(ThemeExtension<FmPalette>? other, double t) {
    if (other is! FmPalette) return this;
    return FmPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      dividerStrong: Color.lerp(dividerStrong, other.dividerStrong, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryContainer: Color.lerp(primaryContainer, other.primaryContainer, t)!,
      income: Color.lerp(income, other.income, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
    );
  }
}

/// tokens.md §11 落地约束 3：扫描页面源码中的裸色值/裸字号。
abstract final class FmTokens {
  /// 像素级校准层为截图直采特例，豁免通用 token 审计（走 pix_tokens 体系）。
  /// 规则集中在这里：文件名以 `pix_` 开头（像素壳页面/组件）或以 `edit_`
  /// 开头（口令门禁/金额编辑壳，从像素页进入、须与像素壳同色板）一律豁免，
  /// 无需每加一页就往白名单里手工追加。
  static const Set<String> allowedFiles = {
    'lib/theme/fm_tokens.dart',
    'lib/theme/pix_tokens.dart',
  };

  /// 是否豁免 token 审计：白名单命中，或属像素壳/编辑壳族（按文件名前缀）。
  static bool _isExemptFamily(String path) {
    final name = path.split('/').last;
    return name.startsWith('pix_') || name.startsWith('edit_');
  }

  /// 返回违规行（"行号: 内容"）。CI 可扩展为 lint。
  static List<String> auditSource(String source) {
    final violations = <String>[];
    final colorReg = RegExp(r'Color\(0x[0-9A-Fa-f]{8}\)');
    final fontSizeReg = RegExp(r'fontSize:\s*[0-9.]+');
    final lines = source.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (colorReg.hasMatch(line) || fontSizeReg.hasMatch(line)) {
        violations.add('${i + 1}: ${line.trim()}');
      }
    }
    return violations;
  }

  /// 本任务不提供运行时扫描入口；仅供测试/CI 调用。
  /// path 需为正斜杠分隔的仓库相对路径（如 lib/features/…/pix_x.dart）。
  static bool isAllowedFile(String path) {
    final normalized = path.replaceAll('\\', '/');
    return allowedFiles.contains(normalized) || _isExemptFamily(normalized);
  }
}
