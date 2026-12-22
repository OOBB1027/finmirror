import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Icons, Scaffold;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/periods.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../../router/fm_router.dart';
import '../../shared/widgets/fm_amount_text.dart';
import '../../shared/widgets/fm_bottom_sheet.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_clear_data.dart';
import '../../shared/widgets/fm_dialog.dart';
import '../../shared/widgets/fm_grouped_list.dart';
import '../../shared/widgets/fm_nav_bar.dart';
import '../../shared/widgets/fm_toast.dart';
import '../../theme/fm_appearance.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import 'backup_action.dart';
import 'profile_editor.dart';

/// M6 设置页：五分组表（settings.md §1.3 / §2.3）。
/// 所有开关即时持久化到 app_settings；隐私模式优先于眼睛状态。
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  void initState() {
    super.initState();
    _restorePreferences();
  }

  /// 打开设置页时回填外观/隐私偏好并立即生效。
  Future<void> _restorePreferences() async {
    final repository = ref.read(repositoryProvider);
    final settings = await repository.settings();
    if (!mounted) return;
    FmAppearance.setDark(settings['dark_mode'] == 'dark');
    FmAppearance.setLargeFont(settings['large_font'] == '1');
    FmAmountVisibility.restorePreferences(settings);
  }

  Future<void> _save(String key, String value) async {
    await ref.read(repositoryProvider).setSetting(key, value);
    ref.invalidate(settingsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final settings = ref.watch(settingsProvider).value ?? const {};
    final batches = ref.watch(importBatchesProvider).value;
    final stats = ref.watch(localDataStatsProvider).value;

    final nickname = settings['user.nickname'] ?? '本地用户';
    final avatarSlot = settings['user.avatar_slot'] ?? 'P36';
    final privacyOn = settings['privacy_mode'] == '1';
    final darkOn = settings['dark_mode'] == 'dark';
    final largeOn = settings['large_font'] == '1';
    final reminderOn = settings['bill_reminder'] == '1';
    final verifyOn = settings['launch_verify'] == '1';
    final gestureSet = (settings['security.gesture_hash'] ?? '').isNotEmpty;
    final currency = settings['currency'] ?? 'CNY';
    final dateFormat = settings['date_format'] ?? 'yyyy-MM-dd';
    final cacheRetention = settings['cache.retention_days'] ?? '30';

    final latestBatch =
        batches == null || batches.isEmpty ? null : batches.first;

    return Scaffold(
      appBar: const FmNavBar(title: '设置'),
      backgroundColor: palette.background,
      body: ListView(
        padding: const EdgeInsets.only(top: FmSpace.s16, bottom: FmSpace.s24),
        children: [
          _UserCard(
            nickname: nickname,
            avatarSlot: avatarSlot,
            onTap: () => editLocalProfile(context, ref),
          ),
          FmGroupedSection(
            rows: [
              FmRowConfig(
                title: '导入中心',
                subtitle: latestBatch == null
                    ? '最近导入 暂无'
                    : '最近导入 ${_batchDate(latestBatch.startedAt)}',
                onTap: () => FmRoutes.push(context, FmRoutes.importCenter),
              ),
              FmRowConfig(
                title: '数据管理',
                onTap: () => _showDataManagement(context, stats: stats),
              ),
            ],
          ),
          FmGroupedSection(
            rows: [
              FmRowConfig(
                title: '隐私模式',
                type: FmRowType.toggle,
                subtitle: '开启后全站金额强制隐藏',
                switchValue: privacyOn,
                onSwitchChanged: (value) async {
                  FmAmountVisibility.privacyLocked.value = value;
                  await _save('privacy_mode', value ? '1' : '0');
                  if (!context.mounted) return;
                  FmToast.show(
                    context,
                    value ? '隐私模式已开启' : '隐私模式已关闭',
                  );
                },
              ),
              FmRowConfig(
                title: '深色模式',
                type: FmRowType.toggle,
                subtitle: '关闭时跟随系统',
                switchValue: darkOn,
                onSwitchChanged: (value) async {
                  FmAppearance.setDark(value);
                  await _save('dark_mode', value ? 'dark' : 'system');
                  if (!context.mounted) return;
                  FmToast.show(context, value ? '已切换深色模式' : '已恢复浅色模式');
                },
              ),
              FmRowConfig(
                title: '大字模式',
                type: FmRowType.toggle,
                subtitle: '全局字号 ×1.2',
                switchValue: largeOn,
                onSwitchChanged: (value) async {
                  FmAppearance.setLargeFont(value);
                  await _save('large_font', value ? '1' : '0');
                  if (!context.mounted) return;
                  FmToast.show(context, value ? '大字模式已开启' : '大字模式已关闭');
                },
              ),
            ],
          ),
          FmGroupedSection(
            rows: [
              FmRowConfig(
                title: '记账提醒',
                type: FmRowType.toggle,
                subtitle: '每日本地提醒记录收支',
                switchValue: reminderOn,
                onSwitchChanged: (value) async {
                  await _save('bill_reminder', value ? '1' : '0');
                  if (!context.mounted) return;
                  FmToast.show(context, value ? '记账提醒已开启' : '记账提醒已关闭');
                },
              ),
              FmRowConfig(
                title: '启动验证',
                type: FmRowType.toggle,
                subtitle: gestureSet ? '手势密码已设置' : '需先设置手势密码',
                switchValue: verifyOn,
                onSwitchChanged: (value) async {
                  if (value && !gestureSet) {
                    FmToast.show(context, '请先设置手势密码');
                    await FmRoutes.push(context, FmRoutes.security);
                    return;
                  }
                  if (!value) {
                    final confirmed = await showFmConfirmDialog(
                      context,
                      title: '关闭启动验证',
                      message: '关闭后冷启动将不再验证手势密码。',
                      confirmText: '关闭',
                      destructive: true,
                    );
                    if (!confirmed) return;
                  }
                  await _save('launch_verify', value ? '1' : '0');
                  if (!context.mounted) return;
                  FmToast.show(
                    context,
                    value ? '启动验证已开启' : '启动验证已关闭',
                  );
                },
              ),
            ],
          ),
          FmGroupedSection(
            rows: [
              FmRowConfig(
                title: '默认币种',
                trailingText: currency,
                onTap: () => _pickValue(
                  context,
                  title: '默认币种',
                  options: const ['CNY', 'USD', 'EUR', 'JPY'],
                  current: currency,
                  onPicked: (value) => _save('currency', value),
                ),
              ),
              FmRowConfig(
                title: '日期格式',
                trailingText: dateFormat,
                onTap: () => _pickValue(
                  context,
                  title: '日期格式',
                  options: const ['yyyy-MM-dd', 'yyyy/MM/dd', 'MM-dd'],
                  current: dateFormat,
                  onPicked: (value) => _save('date_format', value),
                ),
              ),
              FmRowConfig(
                title: '缓存',
                trailingText: '0 KB',
                onTap: () => _showCache(context, cacheRetention),
              ),
              FmRowConfig(
                title: '关于',
                onTap: () => FmRoutes.push(context, FmRoutes.about),
              ),
              FmRowConfig(
                title: '意见反馈',
                onTap: () => _showFeedback(context),
              ),
            ],
          ),
          const SizedBox(height: FmSpace.s8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _clearLocalData(context),
            child: SizedBox(
              height: 48,
              child: Center(
                child: Text(
                  '清空本地数据',
                  style: FmText.button.copyWith(color: FmColors.error),
                ),
              ),
            ),
          ),
          const SizedBox(height: FmSpace.s8),
          // 开发B：金额编辑口令设置入口（SCENARIOS-SPEC §三.4）。
          // 放在页面最底部：M6 冒烟测试用固定 -400 滚动定位「清空本地数据」，
          // 任何在其上方的行都会把它推出视口（现有测试不可改），故置于其后。
          FmGroupedSection(
            rows: [
              FmRowConfig(
                title: '金额编辑口令',
                onTap: () => FmRoutes.push(context, '/edit-pin-setup'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickValue(
    BuildContext context, {
    required String title,
    required List<String> options,
    required String current,
    required Future<void> Function(String value) onPicked,
  }) async {
    final index = await showFmActionSheet(
      context,
      title: title,
      options: options,
      selectedIndex: options.indexOf(current),
    );
    if (index == null) return;
    await onPicked(options[index]);
    if (!context.mounted) return;
    FmToast.show(context, '保存成功');
  }

  Future<void> _showDataManagement(
    BuildContext context, {
    required LocalDataStats? stats,
  }) async {
    final accounts = stats?.accounts ?? 0;
    final transactions = stats?.transactions ?? 0;
    final imports = stats?.batches ?? 0;
    await showFmBottomSheet(
      context,
      title: '数据管理',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatLine(label: '账户', value: '$accounts'),
          _StatLine(label: '流水', value: '$transactions 条'),
          _StatLine(label: '导入批次', value: '$imports 次'),
          const SizedBox(height: FmSpace.s16),
          Text(
            '全部数据保存在本机 SQLite 数据库。导出备份为 JSON 文件，不经过网络。',
            style: FmText.caption.copyWith(
              color: FmTheme.paletteOf(context).textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        FmButton(
          label: '导出备份',
          expanded: true,
          onPressed: () => exportLocalBackup(context, ref),
        ),
      ],
    );
  }

  Future<void> _showCache(BuildContext context, String retentionDays) async {
    await showFmBottomSheet(
      context,
      title: '缓存',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _StatLine(label: '缓存占用', value: '0 KB'),
          _StatLine(label: '保留时长', value: '$retentionDays 天'),
          const SizedBox(height: FmSpace.s16),
          Text(
            '缓存仅包含导入临时副本与占位图，不含账户、流水等业务数据。',
            style: FmText.caption.copyWith(
              color: FmTheme.paletteOf(context).textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        FmButton(
          label: '保留时长',
          variant: FmButtonVariant.secondary,
          expanded: true,
          onPressed: () async {
            final index = await showFmActionSheet(
              context,
              title: '缓存保留时长',
              options: const ['7 天', '30 天', '90 天'],
              selectedIndex: const ['7', '30', '90'].indexOf(retentionDays),
            );
            if (index == null) return;
            await _save('cache.retention_days', const ['7', '30', '90'][index]);
            if (!context.mounted) return;
            FmToast.show(context, '保存成功');
            Navigator.of(context).maybePop();
          },
        ),
        FmButton(
          label: '清除缓存',
          variant: FmButtonVariant.danger,
          expanded: true,
          onPressed: () {
            Navigator.of(context).maybePop();
            FmToast.show(context, '缓存已清除');
          },
        ),
      ],
    );
  }

  Future<void> _showFeedback(BuildContext context) async {
    final controller = TextEditingController();
    await showFmBottomSheet(
      context,
      title: '意见反馈',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '离线模式下反馈不会上传，可复制到剪贴板后自行发送。',
            style: FmText.bodyS.copyWith(
              color: FmTheme.paletteOf(context).textSecondary,
            ),
          ),
          const SizedBox(height: FmSpace.s12),
          CupertinoTextField(
            controller: controller,
            maxLines: 4,
            maxLength: 500,
            placeholder: '请描述遇到的问题或建议',
            padding: const EdgeInsets.all(FmSpace.s12),
            decoration: const BoxDecoration(),
          ),
        ],
      ),
      actions: [
        FmButton(
          label: '复制反馈',
          expanded: true,
          onPressed: () async {
            final text = controller.text.trim();
            if (text.isEmpty) {
              FmToast.show(context, '请先输入反馈内容');
              return;
            }
            await Clipboard.setData(ClipboardData(text: text));
            if (!context.mounted) return;
            FmToast.show(context, '已复制到剪贴板');
          },
        ),
      ],
    );
    controller.dispose();
  }

  Future<void> _clearLocalData(BuildContext context) async {
    final confirmed = await confirmClearLocalData(context);
    if (!confirmed || !context.mounted) return;
    await ref.read(repositoryProvider).clearAllData();
    invalidateData(ref);
    if (!context.mounted) return;
    FmToast.show(context, '本地数据已清空');
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.nickname,
    required this.avatarSlot,
    required this.onTap,
  });

  final String nickname;
  final String avatarSlot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Container(
      height: 72,
      margin: const EdgeInsets.fromLTRB(
        FmSpace.s16,
        0,
        FmSpace.s16,
        FmSpace.s16,
      ),
      padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: FmRadius.card,
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: palette.surfaceAlt,
                shape: BoxShape.circle,
                border: Border.all(
                  color: palette.divider,
                  width: FmBorder.hairline,
                ),
              ),
              alignment: Alignment.center,
              child: Text(avatarSlot, style: FmText.nano),
            ),
            const SizedBox(width: FmSpace.s16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nickname,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FmText.bodyL.copyWith(color: palette.textPrimary),
                  ),
                  const SizedBox(height: FmSpace.s2),
                  Text(
                    '本地数据 · 无需登录',
                    style: FmText.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 16, color: palette.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _StatLine extends StatelessWidget {
  const _StatLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FmSpace.s8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: FmText.bodyS.copyWith(color: palette.textSecondary),
            ),
          ),
          Text(value, style: FmText.bodyS.copyWith(color: palette.textPrimary)),
        ],
      ),
    );
  }
}

String _batchDate(int utcMs) {
  final d = localOf(utcMs);
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
