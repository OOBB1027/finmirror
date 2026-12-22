import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Scaffold;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/sha256.dart';
import '../../data/providers.dart';
import '../../shared/widgets/fm_bottom_sheet.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_dialog.dart';
import '../../shared/widgets/fm_grouped_list.dart';
import '../../shared/widgets/fm_nav_bar.dart';
import '../../shared/widgets/fm_toast.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// 二级页：手势/生物识别（settings.md §1.4 / §6.3）。
/// 本项目仅上手势密码；Windows 生物识别可用性未知，入口裁剪（D）。
class SecurityPage extends ConsumerWidget {
  const SecurityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = FmTheme.paletteOf(context);
    final settings = ref.watch(settingsProvider).value ?? const {};
    final launchVerify = settings['launch_verify'] == '1';
    final gestureSet = (settings['security.gesture_hash'] ?? '').isNotEmpty;

    return Scaffold(
      appBar: const FmNavBar(title: '手势/生物识别'),
      backgroundColor: palette.background,
      body: ListView(
        padding: const EdgeInsets.only(top: FmSpace.s16),
        children: [
          FmGroupedSection(
            rows: [
              FmRowConfig(
                title: '启动验证',
                type: FmRowType.toggle,
                subtitle: '冷启动时验证手势密码',
                switchValue: launchVerify,
                onSwitchChanged: (value) async {
                  if (value) {
                    if (!gestureSet) {
                      FmToast.show(context, '请先设置手势密码');
                      await _showSetGesture(context, ref);
                      return;
                    }
                    await _save(ref, 'launch_verify', '1');
                    if (context.mounted) FmToast.show(context, '启动验证已开启');
                    return;
                  }
                  final confirmed = await showFmConfirmDialog(
                    context,
                    title: '关闭启动验证',
                    message: '关闭后冷启动将不再验证手势密码。',
                    confirmText: '关闭',
                    destructive: true,
                  );
                  if (!confirmed) return;
                  await _save(ref, 'launch_verify', '0');
                  if (context.mounted) FmToast.show(context, '启动验证已关闭');
                },
              ),
              FmRowConfig(
                title: '手势密码',
                trailingText: gestureSet ? '已设置' : '未设置',
                onTap: () => _showSetGesture(context, ref),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              FmSpace.s8,
              FmSpace.s16,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '连续验证失败 5 次后锁定 60 秒，锁定期间不提供绕过入口。',
                  style: FmText.caption.copyWith(color: palette.textSecondary),
                ),
                const SizedBox(height: FmSpace.s8),
                Text(
                  '当前设备未提供生物识别能力，仅使用手势密码。',
                  style: FmText.caption.copyWith(color: palette.textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save(WidgetRef ref, String key, String value) async {
    await ref.read(repositoryProvider).setSetting(key, value);
    ref.invalidate(settingsProvider);
  }
}

/// 两次输入一致后写入加盐哈希；密码本身不落盘。
Future<void> _showSetGesture(BuildContext context, WidgetRef ref) async {
  var first = '';
  var second = '';
  var error = '';
  StateSetter? refreshSheet;
  final firstController = TextEditingController();
  final secondController = TextEditingController();

  await showFmBottomSheet(
    context,
    title: '设置手势密码',
    child: StatefulBuilder(
      builder: (context, setSheetState) {
        refreshSheet = setSheetState;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _GestureField(
              label: '输入 4–6 位数字密码',
              controller: firstController,
              onChanged: (value) => first = value,
            ),
            const SizedBox(height: FmSpace.s12),
            _GestureField(
              label: '再次输入确认',
              controller: secondController,
              onChanged: (value) => second = value,
            ),
            if (error.isNotEmpty) ...[
              const SizedBox(height: FmSpace.s8),
              Text(
                error,
                style: FmText.caption.copyWith(
                  color: FmTheme.paletteOf(context).income,
                ),
              ),
            ],
            const SizedBox(height: FmSpace.s16),
            Text(
              '密码仅以加盐哈希保存在本机，不用于任何网络校验。',
              style: FmText.caption.copyWith(
                color: FmTheme.paletteOf(context).textTertiary,
              ),
            ),
          ],
        );
      },
    ),
    actions: [
      FmButton(
        label: '取消',
        variant: FmButtonVariant.secondary,
        expanded: true,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      FmButton(
        label: '保存',
        expanded: true,
        onPressed: () async {
          final code = first.trim();
          final valid = RegExp(r'^\d{4,6}$').hasMatch(code);
          if (!valid) {
            error = '请输入 4–6 位数字密码';
            refreshSheet?.call(() {});
            return;
          }
          if (code != second.trim()) {
            error = '两次输入不一致';
            refreshSheet?.call(() {});
            return;
          }
          final salt = DateTime.now().microsecondsSinceEpoch.toString();
          final repository = ref.read(repositoryProvider);
          await repository.setSetting('security.gesture_salt', salt);
          await repository.setSetting(
            'security.gesture_hash',
            sha256Hex('$salt:$code'),
          );
          await repository.setSetting('security.fail_count', '0');
          await repository.setSetting('security.lock_until', '0');
          await repository.setSetting('launch_verify', '1');
          ref.invalidate(settingsProvider);
          if (!context.mounted) return;
          FmToast.show(context, '手势密码已设置');
          Navigator.of(context).maybePop();
        },
      ),
    ],
  );
  firstController.dispose();
  secondController.dispose();
}

class _GestureField extends StatelessWidget {
  const _GestureField({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: FmText.caption),
        const SizedBox(height: FmSpace.s4),
        CupertinoTextField(
          controller: controller,
          keyboardType: TextInputType.number,
          maxLength: 6,
          obscureText: true,
          placeholder: '••••',
          padding: const EdgeInsets.symmetric(
            horizontal: FmSpace.s12,
            vertical: 10,
          ),
          decoration: const BoxDecoration(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
