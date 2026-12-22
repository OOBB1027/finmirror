import 'dart:ui';

/// 像素级校准令牌 —— 全部实测自 01_PingAn/_img 截图（1080×2348 @3x → 逻辑 360×782.7）。
/// 命名后缀 P = pixel-calibrated，来源标注为截图测量值。
abstract final class PixColors {
  /// 品牌主橙 #EC652B（截图直采：状态栏/导航/主按钮/tab 激活）
  static const brand = Color(0xFFEC652B);

  /// 首页 hero 橙（顶部纯色段）
  static const heroOrange = Color(0xFFEC652B);

  /// 金黄渐变中段（hero 下半宣传带）
  static const heroGold = Color(0xFFF7C46B);

  /// 页面浅灰背景（#F5F5F5 实测）
  static const pageBg = Color(0xFFF5F5F5);

  /// 我的页淡紫灰背景（#F2F3F7 实测）
  static const mineBg = Color(0xFFF2F3F7);

  /// 卡片白
  static const card = Color(0xFFFFFFFF);

  /// 主文字（近黑，截图 02 列表标题）
  static const textMain = Color(0xFF1A1A1A);

  /// 次要文字（余额/时间灰 #8E8E93 近似实测 154,152,153）
  static const textSub = Color(0xFF999999);

  /// 金额黑（支出与余额）
  static const amount = Color(0xFF000000);

  /// 收入筛选激活 chip 背景（截图 03 #FBE9DC 实测 251,233,220）
  static const chipActiveBg = Color(0xFFFBE9DC);

  /// 激活 chip 文字橙
  static const chipActiveText = Color(0xFFE2622B);

  /// 未激活 chip 背景（#F5F5F5 实测）
  static const chipBg = Color(0xFFF5F5F5);

  /// 隔离线（列表 hairline）
  static const divider = Color(0xFFEEEEEE);

  /// 促销区浅橙卡背景（截图 00 #FCE7DB 系）
  static const promoBg = Color(0xFFFCEDDF);

  /// 我的页金融卡内嵌卡背景（浅橙渐变起点）
  static const innerCardTop = Color(0xFFFFF3E9);

  /// 红点角标
  static const badge = Color(0xFFE64545);
}

/// 实测尺寸（物理 px ÷ 3 = 逻辑 pt）。
abstract final class PixGrid {
  /// 屏幕逻辑宽（1080/3）
  static const double screenWidth = 360;

  /// 屏幕逻辑高（2348/3，iPhone 12/13 mini 类）
  static const double screenHeight = 782.7;

  /// 卡片左右边距：截图卡片 x 24..1054 → 8/360 …实测首页通知卡 x≈24 → 8pt
  static const double cardMarginH = 8;

  /// 页面通用水平内边距（内容距卡边 24px→8pt；截图 02 行左起 48px→16pt）
  static const double rowPadL = 16;

  /// 首页搜索条 y 191..280 → 高 30pt，圆角全圆
  static const double searchH = 30;

  /// 首页大图标行（4 tiles）：y 770..868 → icon 32pt
  static const double bigTileIcon = 32;

  /// 底部 TabBar 高（2160..2312 → 50.7pt + home indicator 区）
  static const double tabBarH = 52;

  /// 列表行高（截图 02：行块 460..760 → ~100pt/行）
  static const double ledgerRowH = 100;
}
