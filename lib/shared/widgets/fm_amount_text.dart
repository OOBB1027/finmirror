import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// 金额显隐全局状态（interaction-flows.md §12.1：一处切换，全站同步）。
abstract final class FmAmountVisibility {
  /// 眼睛状态（用户主动切换，独立持久化）。
  static final ValueNotifier<bool> hidden = ValueNotifier<bool>(false);

  /// 隐私模式：开启后压制眼睛状态，全站金额强制隐藏（settings.md §5.2）。
  static final ValueNotifier<bool> privacyLocked = ValueNotifier<bool>(false);

  /// 设置键：眼睛状态（BUG-02 统一为 amount_hidden）。
  static const String settingKey = 'amount_hidden';

  static bool get effectiveHidden => hidden.value || privacyLocked.value;

  static void toggle() {
    if (privacyLocked.value) return;
    hidden.value = !hidden.value;
  }

  static void setHidden(bool value) {
    hidden.value = value;
  }

  /// 冷启动恢复：眼睛状态与隐私模式都从设置读取（BUG-02）。
  static void restorePreferences(Map<String, String> settings) {
    hidden.value = settings[settingKey] == '1';
    privacyLocked.value = settings['privacy_mode'] == '1';
  }
}

enum FmAmountSign { never, positive, always }

enum FmAmountTone { neutral, income, expense, loss }

/// C-04 FmAmountText：等宽数字 + 千分位 + 币种前缀 + 正负色 + 显隐。
class FmAmountText extends StatelessWidget {
  const FmAmountText({
    super.key,
    required this.valueMinor,
    this.style,
    this.sign = FmAmountSign.never,
    this.tone = FmAmountTone.neutral,
    this.symbol = '¥',
    this.withSymbol = true,
  });

  final int valueMinor;
  final TextStyle? style;
  final FmAmountSign sign;
  final FmAmountTone tone;
  final String symbol;
  final bool withSymbol;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return AnimatedBuilder(
      animation: Listenable.merge([
        FmAmountVisibility.hidden,
        FmAmountVisibility.privacyLocked,
      ]),
      builder: (context, _) {
        if (FmAmountVisibility.effectiveHidden) {
          return Text(
            amountHiddenPlaceholder,
            style: _base(palette).copyWith(color: palette.textSecondary),
          );
        }
        final text = _format();
        return Text(text, style: _base(palette).copyWith(color: _toneColor(palette)));
      },
    );
  }

  TextStyle _base(FmPalette palette) =>
      (style ?? FmText.amount).copyWith(
        color: palette.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  Color _toneColor(FmPalette palette) {
    switch (tone) {
      case FmAmountTone.income:
        return palette.income;
      case FmAmountTone.expense:
        return FmColors.expense;
      case FmAmountTone.loss:
        return palette.loss;
      case FmAmountTone.neutral:
        return palette.textPrimary;
    }
  }

  String _format() {
    final body = formatMinor(
      valueMinor.abs(),
      symbol: symbol,
      withSymbol: withSymbol,
    );
    final negative = valueMinor < 0;
    if (negative) return '-$body';
    switch (sign) {
      case FmAmountSign.never:
        return body;
      case FmAmountSign.positive:
        return valueMinor > 0 ? '+$body' : body;
      case FmAmountSign.always:
        return '+$body';
    }
  }
}
