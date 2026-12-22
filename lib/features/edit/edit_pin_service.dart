import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/sha256.dart';
import '../../data/providers.dart';
import '../settings/security_gate.dart';

/// 「编辑金额口令」独立于冷启动手势密码：凡改动账单金额（详情编辑、记账、
/// 导入改金额）都要先过这里。口令存 app_settings 的加盐哈希，本机零网络。
///
/// 契约签名固定，页面侧（A）与设置页（B）都只依赖本文件，不各写一份。
abstract final class EditPinKeys {
  static const salt = 'editpin.salt';
  static const hash = 'editpin.hash';
  static const failCount = 'editpin.fail_count';
  static const lockUntil = 'editpin.lock_until';
}

/// 金额编辑口令的锁定时长（契约 §六·补.1 / 规格 §三.2：连续 5 次失败锁 5 分钟）。
/// 仅限本链路；冷启动手势密码仍是 SecurityAttempts.lockDuration（60 秒，
/// fm10 回归冻结），两条链不得共用。
const Duration editPinLockDuration = Duration(minutes: 5);

final editPinServiceProvider = Provider<EditPinService>((ref) {
  return EditPinService(ref.watch(repositoryProvider));
});

class EditPinService {
  EditPinService(this._repo);
  final dynamic _repo; // FmRepository；动态避免本文件强耦合导入环。

  Future<Map<String, String>> _settings() async =>
      (await _repo.settings()) as Map<String, String>;

  /// 是否已设置编辑口令。false 时任何金额编辑都要引导去设置。
  Future<bool> hasPin() async {
    final s = await _settings();
    return (s[EditPinKeys.hash] ?? '').isNotEmpty;
  }

  /// 校验口令（带 5 次锁定，复用 SecurityAttempts 纯函数）。
  Future<bool> verify(String pin) async {
    final s = await _settings();
    final now = DateTime.now().millisecondsSinceEpoch;
    if (SecurityAttempts.isLocked(
        lockUntilMs: int.tryParse(s[EditPinKeys.lockUntil] ?? '0') ?? 0,
        nowMs: now)) {
      return false;
    }
    final ok = SecurityAttempts.verify(
      code: pin,
      salt: s[EditPinKeys.salt] ?? '',
      hash: s[EditPinKeys.hash] ?? '',
    );
    if (ok) {
      await _repo.setSetting(EditPinKeys.failCount, '0');
      await _repo.setSetting(EditPinKeys.lockUntil, '0');
      return true;
    }
    final current = int.tryParse(s[EditPinKeys.failCount] ?? '0') ?? 0;
    final outcome = SecurityAttempts.nextFailure(
        failCount: current, nowMs: now, lockDuration: editPinLockDuration);
    await _repo.setSetting(EditPinKeys.failCount, outcome.failCount.toString());
    await _repo.setSetting(EditPinKeys.lockUntil, outcome.lockUntilMs.toString());
    return false;
  }

  /// 设置/覆盖口令（生成新盐）。
  Future<void> setPin(String pin) async {
    final salt = _newSalt();
    await _repo.setSetting(EditPinKeys.salt, salt);
    await _repo.setSetting(EditPinKeys.hash, sha256Hex('$salt:$pin'));
    await _repo.setSetting(EditPinKeys.failCount, '0');
    await _repo.setSetting(EditPinKeys.lockUntil, '0');
  }

  String _newSalt() {
    final rnd = DateTime.now().microsecondsSinceEpoch;
    return sha256Hex('salt-$rnd').substring(0, 16);
  }
}

/// 金额编辑门禁：任何「改金额」动作前先调用。
/// - 未设置口令 → 跳设置页（edit-pin-setup 路由），返回 false
/// - 已设置 → 跳 6 位数字口令键盘页（edit-pin-verify 路由，契约 §三.1），
///   校验通过返回 true
/// 页面侧统一用 `await requestAmountEditUnlock(context, ref)`，不要自行拼对话框。
Future<bool> requestAmountEditUnlock(
    BuildContext context, WidgetRef ref) async {
  final svc = ref.read(editPinServiceProvider);
  if (!await svc.hasPin()) {
    if (!context.mounted) return false;
    await Navigator.of(context).pushNamed('/edit-pin-setup');
    return false;
  }
  if (!context.mounted) return false;
  final ok =
      await Navigator.of(context).pushNamed<bool>('/edit-pin-verify');
  return ok ?? false;
}
