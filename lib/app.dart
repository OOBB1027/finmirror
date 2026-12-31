import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/providers.dart';
import 'features/settings/security_gate.dart';
import 'router/fm_router.dart';
import 'shared/widgets/fm_amount_text.dart';
import 'theme/fm_appearance.dart';
import 'theme/fm_theme.dart';

/// 应用根：ProviderScope + 主题 + 中文本地化 + 路由表。
/// ProviderScope 放在应用内部，测试直接 pumpWidget(FmApp()) 也能获得同一容器。
class FmApp extends StatelessWidget {
  const FmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(child: _FmAppView(key: key));
  }
}

class _FmAppView extends ConsumerWidget {
  const _FmAppView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 冷启动恢复隐私/外观偏好（settings.md §5.2 跨重启保持）。
    ref.listen<AsyncValue<Map<String, String>>>(settingsProvider, (
      previous,
      next,
    ) {
      final settings = next.value;
      if (settings == null) return;
      // 眼睛状态与隐私模式一起恢复，冷启动后金额显隐与上次一致（BUG-02）。
      FmAmountVisibility.restorePreferences(settings);
      FmAppearance.setDark(settings['dark_mode'] == 'dark');
      FmAppearance.setLargeFont(settings['large_font'] == '1');
    });
    return ListenableBuilder(
      listenable: Listenable.merge([
        FmAppearance.darkMode,
        FmAppearance.largeFont,
      ]),
      builder: (context, _) {
        return MaterialApp(
          title: 'FinMirror',
          debugShowCheckedModeBanner: false,
          theme: FmTheme.light(),
          darkTheme: FmTheme.dark(),
          // v1 默认浅色（tokens.md §2）；设置页「深色模式」即时切换。
          themeMode:
              FmAppearance.isDark ? ThemeMode.dark : ThemeMode.light,
          locale: const Locale('zh', 'CN'),
          supportedLocales: const [Locale('zh', 'CN'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            if (child == null) return const SizedBox.shrink();
            // 冷启动手势密码门禁（BUG-13）。
            final gated = SecurityGateHost(child: child);
            if (!FmAppearance.isLargeFont) return gated;
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.2),
              ),
              child: gated,
            );
          },
          onGenerateRoute: FmRoutes.onGenerateRoute,
          // 像素壳开关：--dart-define=pixShell=true 时以五 Tab 截图壳启动（像素级校准验收）。
          // pixStart 可选 home/mine/ledger/assets，支持直接以对应页启动（演示/截图用）。
          initialRoute: const bool.fromEnvironment('pixShell')
              ? '/pix-start'
              : FmRoutes.home,
          // 初始路由只压一条（2026-12-31 李赛报「点我的再返回进另一个界面」）：
          // 框架默认会把 '/' 和 '/pix-start' 一起压栈，'/' 是旧版三 Tab 主页，
          // 返回一弹就露出旧界面。这里只生成 initialRoute 自己。
          onGenerateInitialRoutes: FmRoutes.onGenerateInitialRoutes,
        );
      },
    );
  }
}
