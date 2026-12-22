import 'package:flutter/foundation.dart';

/// 外观偏好全局状态：设置页写入后立即作用于应用根。
/// 深色模式默认关闭（v1 默认浅色，tokens.md §2）；开启即深色。
abstract final class FmAppearance {
  static final ValueNotifier<bool> darkMode = ValueNotifier<bool>(false);
  static final ValueNotifier<bool> largeFont = ValueNotifier<bool>(false);

  static bool get isDark => darkMode.value;
  static bool get isLargeFont => largeFont.value;

  static void setDark(bool value) => darkMode.value = value;
  static void setLargeFont(bool value) => largeFont.value = value;
}
