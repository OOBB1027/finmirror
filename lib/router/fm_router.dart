import 'package:flutter/cupertino.dart';

import '../core/periods.dart';
import '../features/accounts/account_detail_page.dart';
import '../features/accounts/account_edit_page.dart';
import '../features/accounts/accounts_page.dart';
import '../features/accounts/pix_assets_page.dart';
import '../features/accounts/pix_overview_page.dart';
import '../features/edit/edit_pin_setup_page.dart';
import '../features/edit/edit_pin_verify_page.dart';
import '../features/edit/edit_txn_page.dart';
import '../features/import_center/import_center_page.dart';
import '../features/ledger/pix_ledger_page.dart';
import '../features/profile/credit_card_page.dart';
import '../features/profile/pix_orders_page.dart';
import '../features/profile/profile_page.dart';
import '../features/settings/about_page.dart';
import '../features/transactions/pix_transfer_detail_page.dart';
import '../features/transactions/pix_transfers_page.dart';
import '../features/transactions/pix_txn_detail_page.dart';
import '../features/settings/security_page.dart';
import '../features/settings/settings_page.dart';
import '../features/statistics/statistics_page.dart';
import '../features/transactions/transactions_page.dart';
import 'pix_app_shell.dart';
import 'app_shell.dart';


/// 路由表（pages.md 导航树，六大模块入口）。
/// 过渡统一 CupertinoPageRoute（iOS 风格 + 侧滑返回）。
abstract final class FmRoutes {
  static const home = '/';
  static const creditCard = '/credit-card';
  static const profile = '/profile';
  static const accounts = '/accounts';
  static const accountDetail = '/accounts/detail';
  static const accountEdit = '/accounts/edit';
  static const transactions = '/transactions';
  static const statistics = '/statistics';
  static const importCenter = '/import';
  static const settings = '/settings';
  static const security = '/settings/security';
  static const about = '/settings/about';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final builder = _builders[settings.name];
    if (builder == null) return null;
    return CupertinoPageRoute<void>(
      settings: settings,
      builder: (context) => builder(settings.arguments),
    );
  }

  /// 启动时只压 initialRoute 这一条（2026-12-31 李赛报「点我的再返回进另一个界面」）。
  /// MaterialApp 默认会把 '/' 和 '/pix-start' 一起压栈，一返回就露出旧版三 Tab 首页
  /// （FmAppShell），看起来像进了另一个界面。这里只生成 initialRoute 自己；
  /// 名字没登记时退回首页。
  static List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) {
    final route =
        onGenerateRoute(RouteSettings(name: initialRoute)) ??
        onGenerateRoute(const RouteSettings(name: home));
    return [?route];
  }

  static final Map<String, Widget Function(Object? args)> _builders = {
    home: (_) => const FmAppShell(),
    '/pix': (_) => const PixAppShell(),
    // 像素壳直启：--dart-define=pixStart=ledger/assets/home/mine 指定起始 tab/页。
    '/pix-start': (args) => PixAppShell(
        startTab: _pixStartIndex(const String.fromEnvironment('pixStart'))),
    '/pix-ledger': (_) => const PixLedgerPage(),
    '/pix-assets': (_) => const PixAssetsPage(),
    '/pix-overview': (_) => const PixOverviewPage(),
    '/pix-transfers': (_) => const PixTransfersPage(),
    '/pix-transfer-detail': (args) =>
        PixTransferDetailPage(txnId: args as String),
    '/pix-txn-detail': (args) => PixTxnDetailPage(txnId: args as String),
    '/pix-orders': (_) => const PixOrdersPage(),
    '/edit-pin-setup': (_) => const EditPinSetupPage(),
    // 口令验证页：6 位数字键盘（契约 §三.1，§六·补.4 偏差修复）。
    '/edit-pin-verify': (_) => const EditPinVerifyPage(),
    // 金额编辑（口令门禁后进入）：args=txnId；新建记账 args=new:<accountId>。
    '/edit-txn': (args) => EditTxnPage(txnId: args as String),
    creditCard: (_) => const CreditCardPage(),
    profile: (_) => const ProfilePage(),
    accounts: (_) => const AccountsPage(),
    accountDetail: (args) => AccountDetailPage(accountId: args as String),
    accountEdit: (args) =>
        AccountEditPage(accountId: args as String?),
    transactions: (args) => TransactionsPage(query: parseTxnQuery(args)),
    statistics: (_) => const StatisticsPage(),
    importCenter: (_) => const ImportCenterPage(),
    settings: (_) => const SettingsPage(),
    security: (_) => const SecurityPage(),
    about: (_) => const AboutPage(),
  };

  /// 二级页压栈。
  static Future<void> push(BuildContext context, String route) {
    return Navigator.of(context).pushNamed(route);
  }

  static Future<void> pushAccountDetail(BuildContext context, String id) {
    return Navigator.of(context).pushNamed(accountDetail, arguments: id);
  }

  static Future<void> pushAccountEdit(BuildContext context, {String? accountId}) {
    return Navigator.of(context).pushNamed(accountEdit, arguments: accountId);
  }

  static Future<void> pushTransactions(
    BuildContext context, {
    String? accountId,
    String? keyword,
    String? categoryId,
    MonthRange? month,
    bool onlyUncategorized = false,
  }) {
    return Navigator.of(context).pushNamed(
      transactions,
      arguments: TxnQuery(
        accountId: accountId,
        keyword: keyword,
        categoryId: categoryId,
        month: month,
        onlyUncategorized: onlyUncategorized,
      ),
    );
  }
}

/// 流水页初始筛选参数。
class TxnQuery {
  const TxnQuery({
    this.accountId,
    this.keyword,
    this.categoryId,
    this.month,
    this.onlyUncategorized = false,
  });

  final String? accountId;
  final String? keyword;
  final String? categoryId;
  final MonthRange? month;
  final bool onlyUncategorized;
}

TxnQuery parseTxnQuery(Object? args) =>
    args is TxnQuery ? args : const TxnQuery();

/// pixStart 值 → PixAppShell 起始 tab 序号（0首页/4我的；ledger/assets 走 4 再推页）。
int _pixStartIndex(String start) => switch (start) {
      'mine' => 4,
      _ => 0,
    };
