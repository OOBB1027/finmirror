import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/sha256.dart';
import '../../data/providers.dart';
import '../../shared/widgets/fm_button.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// 当前会话是否已通过冷启动验证（重启后不保留）。
class SecurityUnlockedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void unlock() => state = true;
}

final securityUnlockedProvider =
    NotifierProvider<SecurityUnlockedNotifier, bool>(
  SecurityUnlockedNotifier.new,
);

/// 手势验证策略（纯函数，供门禁与单元测试复用）。
abstract final class SecurityAttempts {
  static const int maxFailures = 5;
  static const Duration lockDuration = Duration(seconds: 60);

  /// 校验加盐哈希：sha256("salt:code")。
  static bool verify({
    required String code,
    required String salt,
    required String hash,
  }) {
    if (salt.isEmpty || hash.isEmpty) return false;
    return sha256Hex('$salt:$code') == hash;
  }

  /// 是否处于锁定期。
  static bool isLocked({required int lockUntilMs, required int nowMs}) =>
      lockUntilMs > nowMs;

  /// 下一次失败后的计数；达到 5 次时同时返回锁定截止时间。
  /// [lockDuration] 可传入该调用方的锁定时长；缺省仍用冷启动手势密码的
  /// 60 秒（fm10 回归冻结的共享口径）。「金额编辑口令」传自己的 5 分钟
  /// （契约 §六·补.1），不改共享常量。
  static SecurityFailureOutcome nextFailure({
    required int failCount,
    required int nowMs,
    Duration? lockDuration,
  }) {
    final next = failCount + 1;
    if (next >= maxFailures) {
      return SecurityFailureOutcome(
        failCount: 0,
        lockUntilMs:
            nowMs + (lockDuration ?? SecurityAttempts.lockDuration).inMilliseconds,
        locked: true,
      );
    }
    return SecurityFailureOutcome(
      failCount: next,
      lockUntilMs: 0,
      locked: false,
    );
  }
}

class SecurityFailureOutcome {
  const SecurityFailureOutcome({
    required this.failCount,
    required this.lockUntilMs,
    required this.locked,
  });

  final int failCount;
  final int lockUntilMs;
  final bool locked;
}

/// 冷启动门禁宿主：启动验证开启且已设置手势密码时，未解锁前拦截全部页面。
class SecurityGateHost extends ConsumerWidget {
  const SecurityGateHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final values = settings.value;
    // 设置尚未读出时沿用原有页面；读取完成后若启动验证开启会立即盖上
    // 门禁（本地 SQLite 读取为毫秒级）。
    if (values == null) return child;
    final required = values['launch_verify'] == '1' &&
        (values['security.gesture_hash'] ?? '').isNotEmpty;
    final unlocked = ref.watch(securityUnlockedProvider);
    if (!required || unlocked) return child;
    return SecurityGate(settings: values);
  }
}

/// 手势密码冷启动验证页（BUG-13）：失败 5 次锁定 60 秒，无绕过入口。
class SecurityGate extends ConsumerStatefulWidget {
  const SecurityGate({super.key, required this.settings});

  final Map<String, String> settings;

  @override
  ConsumerState<SecurityGate> createState() => _SecurityGateState();
}

class _SecurityGateState extends ConsumerState<SecurityGate> {
  final TextEditingController _controller = TextEditingController();
  Timer? _ticker;
  String _error = '';
  bool _verifying = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller.dispose();
    super.dispose();
  }

  int get _lockUntil =>
      int.tryParse(widget.settings['security.lock_until'] ?? '0') ?? 0;

  int get _failCount =>
      int.tryParse(widget.settings['security.fail_count'] ?? '0') ?? 0;

  Future<void> _verify() async {
    if (_verifying) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (SecurityAttempts.isLocked(lockUntilMs: _lockUntil, nowMs: now)) {
      setState(() => _error = '密码已锁定，请稍后重试');
      return;
    }
    final code = _controller.text.trim();
    if (code.isEmpty) {
      setState(() => _error = '请输入手势密码');
      return;
    }
    setState(() => _verifying = true);
    final repository = ref.read(repositoryProvider);
    final fresh = await repository.settings();
    final ok = SecurityAttempts.verify(
      code: code,
      salt: fresh['security.gesture_salt'] ?? '',
      hash: fresh['security.gesture_hash'] ?? '',
    );
    if (ok) {
      await repository.setSetting('security.fail_count', '0');
      await repository.setSetting('security.lock_until', '0');
      ref.invalidate(settingsProvider);
      ref.read(securityUnlockedProvider.notifier).unlock();
      if (mounted) setState(() => _verifying = false);
      return;
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final currentCount =
        int.tryParse(fresh['security.fail_count'] ?? '0') ?? _failCount;
    final outcome = SecurityAttempts.nextFailure(
      failCount: currentCount,
      nowMs: nowMs,
    );
    await repository.setSetting(
      'security.fail_count',
      outcome.failCount.toString(),
    );
    await repository.setSetting(
      'security.lock_until',
      outcome.lockUntilMs.toString(),
    );
    ref.invalidate(settingsProvider);
    if (!mounted) return;
    setState(() {
      _verifying = false;
      _controller.clear();
      _error = outcome.locked
          ? '连续失败 ${SecurityAttempts.maxFailures} 次，已锁定 60 秒'
          : '手势密码错误，还可尝试 '
              '${SecurityAttempts.maxFailures - outcome.failCount} 次';
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final now = DateTime.now().millisecondsSinceEpoch;
    final locked = SecurityAttempts.isLocked(lockUntilMs: _lockUntil, nowMs: now);
    final remain =
        locked ? ((_lockUntil - now) / 1000).ceil() : 0;

    return ColoredBox(
      color: palette.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(FmSpace.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                CupertinoIcons.lock_shield_fill,
                size: 56,
                color: palette.primary,
              ),
              const SizedBox(height: FmSpace.s16),
              Text(
                '验证手势密码',
                textAlign: TextAlign.center,
                style: FmText.title.copyWith(color: palette.textPrimary),
              ),
              const SizedBox(height: FmSpace.s4),
              Text(
                locked ? '已锁定，请 $remain 秒后重试' : '请输入 4–6 位数字密码',
                textAlign: TextAlign.center,
                style: FmText.caption.copyWith(color: palette.textSecondary),
              ),
              const SizedBox(height: FmSpace.s16),
              CupertinoTextField(
                controller: _controller,
                enabled: !locked && !_verifying,
                keyboardType: TextInputType.number,
                maxLength: 6,
                obscureText: true,
                placeholder: '••••',
                padding: const EdgeInsets.symmetric(
                  horizontal: FmSpace.s12,
                  vertical: 12,
                ),
                onSubmitted: (_) => _verify(),
              ),
              if (_error.isNotEmpty) ...[
                const SizedBox(height: FmSpace.s8),
                Text(
                  _error,
                  textAlign: TextAlign.center,
                  style: FmText.caption.copyWith(color: palette.loss),
                ),
              ],
              const SizedBox(height: FmSpace.s16),
              FmButton(
                label: locked ? '已锁定' : '验证',
                expanded: true,
                loading: _verifying,
                onPressed: locked ? null : _verify,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
