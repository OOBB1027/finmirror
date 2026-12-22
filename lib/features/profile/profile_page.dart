import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/periods.dart';
import '../../data/providers.dart';
import '../../router/fm_router.dart';
import '../../shared/widgets/fm_bottom_sheet.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_section_header.dart';
import '../../shared/widgets/fm_toast.dart';
import '../../theme/fm_appearance.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import '../settings/profile_editor.dart';

/// 模块宫格项（我的应用）。
class _MineApp {
  const _MineApp({
    required this.key,
    required this.label,
    required this.icon,
    required this.tint,
    this.route,
  });

  final String key;
  final String label;
  final IconData icon;
  final Color tint;
  final String? route;
}

const List<_MineApp> _apps = [
  _MineApp(
    key: 'import',
    label: '导入中心',
    icon: CupertinoIcons.tray_arrow_down,
    tint: FmColors.catTransport,
    route: FmRoutes.importCenter,
  ),
  _MineApp(
    key: 'accounts',
    label: '账户卡片',
    icon: CupertinoIcons.creditcard,
    tint: FmColors.catShopping,
    route: FmRoutes.accounts,
  ),
  _MineApp(
    key: 'transactions',
    label: '流水明细',
    icon: CupertinoIcons.list_bullet,
    tint: FmColors.catHousing,
    route: FmRoutes.transactions,
  ),
  _MineApp(
    key: 'statistics',
    label: '收支统计',
    icon: CupertinoIcons.chart_pie,
    tint: FmColors.catEntertainment,
    route: FmRoutes.statistics,
  ),
  _MineApp(
    key: 'data',
    label: '数据管理',
    icon: CupertinoIcons.archivebox,
    tint: FmColors.catEducation,
    route: FmRoutes.settings,
  ),
  _MineApp(
    key: 'privacy',
    label: '隐私设置',
    icon: CupertinoIcons.lock_shield,
    tint: FmColors.catMedical,
    route: FmRoutes.settings,
  ),
  _MineApp(
    key: 'about',
    label: '关于',
    icon: CupertinoIcons.info_circle,
    tint: FmColors.catCommunication,
    route: FmRoutes.about,
  ),
  _MineApp(
    key: 'more',
    label: '更多',
    icon: CupertinoIcons.ellipsis_circle,
    tint: FmColors.catTransfer,
  ),
];

const List<String> _defaultOrder = [
  'import',
  'accounts',
  'transactions',
  'statistics',
  'data',
  'privacy',
  'about',
  'more',
];

/// M6 我的 Tab（MineView）：用户区 + 分区条 + 4×2 宫格 + 最近使用 + 推荐应用。
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  List<String> _visibleKeys = List<String>.of(_defaultOrder);
  int _selectedSection = 0;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    final settings = await ref.read(repositoryProvider).settings();
    final raw = settings['mine.app_order'];
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final keys = decoded.whereType<String>().where(_isKnownKey).toList();
      if (keys.isEmpty) return;
      if (!keys.contains('more')) keys.add('more');
      if (!mounted) return;
      setState(() => _visibleKeys = keys);
    } on FormatException {
      // 配置损坏时回落内置 8 项（settings.md §5.4）。
    }
  }

  bool _isKnownKey(String key) => _apps.any((app) => app.key == key);

  Future<void> _saveOrder() async {
    await ref
        .read(repositoryProvider)
        .setSetting('mine.app_order', jsonEncode(_visibleKeys));
    ref.invalidate(settingsProvider);
  }

  void _toggleEdit() {
    setState(() => _editing = !_editing);
    if (_editing) FmToast.show(context, '长按编辑，点减号移除');
  }

  void _openApp(_MineApp app) {
    if (_editing) return;
    if (app.key == 'more') {
      _showMore();
      return;
    }
    final route = app.route;
    if (route != null) FmRoutes.push(context, route);
  }

  Future<void> _removeApp(_MineApp app) async {
    if (app.key == 'more') return;
    setState(() => _visibleKeys = _visibleKeys.where((k) => k != app.key).toList());
    await _saveOrder();
    if (!mounted) return;
    FmToast.show(context, '已移除 ${app.label}');
  }

  Future<void> _restoreApp(String key) async {
    if (_visibleKeys.contains(key)) return;
    setState(() {
      // 「更多」保持在末尾。
      final more = _visibleKeys.remove('more');
      _visibleKeys.add(key);
      if (more) _visibleKeys.add('more');
    });
    await _saveOrder();
    if (!mounted) return;
    FmToast.show(context, '已添加');
  }

  Future<void> _showMore() async {
    await showFmBottomSheet(
      context,
      title: '全部模块',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final app in _apps)
            _MoreRow(
              app: app,
              added: _visibleKeys.contains(app.key),
              onTap: () {
                if (_visibleKeys.contains(app.key)) {
                  Navigator.of(context).maybePop();
                  _openApp(app);
                } else {
                  Navigator.of(context).maybePop();
                  _restoreApp(app.key);
                }
              },
            ),
        ],
      ),
      actions: [
        FmButton(
          label: '恢复默认布局',
          variant: FmButtonVariant.secondary,
          expanded: true,
          onPressed: () async {
            setState(() => _visibleKeys = List<String>.of(_defaultOrder));
            await _saveOrder();
            if (!mounted) return;
            Navigator.of(context).maybePop();
            FmToast.show(context, '已恢复默认布局');
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final settings = ref.watch(settingsProvider).value ?? const {};
    final batches = ref.watch(importBatchesProvider).value;
    final nickname = settings['user.nickname'] ?? '本地用户';
    final avatarSlot = settings['user.avatar_slot'] ?? 'P36';
    final latestBatch =
        batches == null || batches.isEmpty ? null : batches.first;

    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: FmSpace.s32),
          children: [
            _TopBar(editing: _editing, onEdit: _toggleEdit),
            _UserRow(
              nickname: nickname,
              avatarSlot: avatarSlot,
              onTap: () => editLocalProfile(context, ref),
            ),
            _SectionBar(
              selected: _selectedSection,
              onSelect: (index) => setState(() => _selectedSection = index),
            ),
            FmSectionHeader(
              title: '我的应用',
              trailing: _editing ? null : '长按编辑',
              onMore: _editing ? null : _showMore,
            ),
            _AppGrid(
              visibleKeys: _visibleKeys,
              editing: _editing,
              onTap: _openApp,
              onRemove: _removeApp,
              onLongPress: () {
                if (!_editing) setState(() => _editing = true);
              },
            ),
            if (_editing)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  FmSpace.s16,
                  FmSpace.s8,
                  FmSpace.s16,
                  0,
                ),
                child: Text(
                  '我的应用将重置到初始状态前，请确认布局；点「完成」退出编辑。',
                  style: FmText.caption.copyWith(color: palette.textSecondary),
                ),
              ),
            if (latestBatch != null) ...[
              FmSectionHeader(
                title: '最近使用',
                onMore: () => FmRoutes.push(context, FmRoutes.importCenter),
              ),
              _RecentRow(
                text: '导入中心 · ${formatListTime(latestBatch.startedAt)}',
                onTap: () => FmRoutes.push(context, FmRoutes.importCenter),
              ),
            ],
            const FmSectionHeader(title: '推荐应用'),
            _RecommendRow(
              icon: CupertinoIcons.archivebox,
              tint: FmColors.catEducation,
              label: '数据管理',
              onTap: () => FmRoutes.push(context, FmRoutes.settings),
            ),
            _RecommendRow(
              icon: CupertinoIcons.lock_shield,
              tint: FmColors.catMedical,
              label: '隐私设置',
              onTap: () => FmRoutes.push(context, FmRoutes.settings),
            ),
            _RecommendRow(
              icon: CupertinoIcons.textformat_size,
              tint: FmColors.catSalary,
              label: '大字模式',
              onTap: () async {
                final settingsMap =
                    await ref.read(repositoryProvider).settings();
                final next = settingsMap['large_font'] != '1';
                await ref
                    .read(repositoryProvider)
                    .setSetting('large_font', next ? '1' : '0');
                FmAppearance.setLargeFont(next);
                ref.invalidate(settingsProvider);
                if (!context.mounted) return;
                FmToast.show(context, next ? '大字模式已开启' : '大字模式已关闭');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.editing, required this.onEdit});

  final bool editing;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    Widget action(IconData icon, String label, VoidCallback onTap) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 44,
          child: Center(
            child: Icon(icon, size: 24, color: palette.textPrimary),
          ),
        ),
      );
    }

    void placeholder() =>
        FmToast.show(context, '存储空间不够，请释放手机空间');
    return SizedBox(
      height: FmGrid.navBarHeight,
      child: Row(
        children: [
          const SizedBox(width: FmSpace.s16),
          Expanded(
            child: Text(
              '我的',
              style: FmText.h3.copyWith(color: palette.textPrimary),
            ),
          ),
          action(CupertinoIcons.search, '搜索', placeholder),
          const SizedBox(width: FmSpace.s8),
          action(CupertinoIcons.mic, '语音搜索', placeholder),
          const SizedBox(width: FmSpace.s8),
          action(CupertinoIcons.chat_bubble_2, '客服', placeholder),
          const SizedBox(width: FmSpace.s8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onEdit,
            child: SizedBox(
              width: 48,
              height: 44,
              child: Center(
                child: Text(
                  editing ? '完成' : '编辑',
                  style: FmText.bodyS.copyWith(color: palette.primary),
                ),
              ),
            ),
          ),
          const SizedBox(width: FmSpace.s8),
        ],
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          FmSpace.s16,
          FmSpace.s8,
          FmSpace.s16,
          FmSpace.s16,
        ),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          nickname,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FmText.title.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: FmSpace.s8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: FmSpace.s4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: palette.primaryContainer,
                          borderRadius: BorderRadius.circular(FmRadius.s),
                        ),
                        child: Text(
                          '本地账户',
                          style: FmText.nano.copyWith(color: palette.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: FmSpace.s4),
                  Text(
                    '本地数据 · 无需登录',
                    style: FmText.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Text(
                  '编辑资料',
                  style: FmText.caption.copyWith(color: palette.textSecondary),
                ),
                Icon(
                  CupertinoIcons.chevron_forward,
                  size: 16,
                  color: palette.textTertiary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionBar extends StatelessWidget {
  const _SectionBar({required this.selected, required this.onSelect});

  static const _titles = ['我的应用', '最近使用', '推荐应用'];

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
        itemCount: _titles.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: FmSpace.s24),
        itemBuilder: (context, index) {
          final active = index == selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(index),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _titles[index],
                  style: (active ? FmText.bodyL : FmText.bodyS).copyWith(
                    color: active ? palette.textPrimary : palette.textSecondary,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: FmSpace.s4),
                Container(
                  height: 2,
                  width: 24,
                  color: active ? palette.primary : CupertinoColors.transparent,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AppGrid extends StatelessWidget {
  const _AppGrid({
    required this.visibleKeys,
    required this.editing,
    required this.onTap,
    required this.onRemove,
    required this.onLongPress,
  });

  final List<String> visibleKeys;
  final bool editing;
  final ValueChanged<_MineApp> onTap;
  final ValueChanged<_MineApp> onRemove;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final visible = _apps
        .where((app) => visibleKeys.contains(app.key))
        .toList();
    if (visible.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(FmSpace.s16),
        child: Text(
          '暂未添加应用，点右上角「更多」添加。',
          style: FmText.bodyS.copyWith(
            color: FmTheme.paletteOf(context).textTertiary,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FmSpace.s16,
        0,
        FmSpace.s16,
        FmSpace.s8,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = (constraints.maxWidth - 3 * FmSpace.s8) / 4;
          return Wrap(
            spacing: FmSpace.s8,
            runSpacing: FmSpace.s8,
            children: [
              for (final app in visible)
                SizedBox(
                  width: cellWidth,
                  height: 76,
                  child: _AppCell(
                    app: app,
                    editing: editing,
                    onTap: () => onTap(app),
                    onRemove: () => onRemove(app),
                    onLongPress: onLongPress,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AppCell extends StatelessWidget {
  const _AppCell({
    required this.app,
    required this.editing,
    required this.onTap,
    required this.onRemove,
    required this.onLongPress,
  });

  final _MineApp app;
  final bool editing;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: app.tint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(FmRadius.m),
                ),
                child: Icon(app.icon, size: 22, color: app.tint),
              ),
              const SizedBox(height: FmSpace.s8),
              Text(
                app.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FmText.caption.copyWith(color: palette.textPrimary),
              ),
            ],
          ),
          if (editing && app.key != 'more')
            Positioned(
              top: 6,
              right: 8,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: FmColors.error,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    CupertinoIcons.minus,
                    size: 12,
                    color: CupertinoColors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _IconRow(
      icon: CupertinoIcons.tray_arrow_down,
      tint: FmColors.catTransport,
      slot: 'P37',
      title: text,
      onTap: onTap,
    );
  }
}

class _RecommendRow extends StatelessWidget {
  const _RecommendRow({
    required this.icon,
    required this.tint,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _IconRow(
      icon: icon,
      tint: tint,
      slot: 'P37',
      title: label,
      onTap: onTap,
    );
  }
}

class _IconRow extends StatelessWidget {
  const _IconRow({
    required this.icon,
    required this.tint,
    required this.slot,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final String slot;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: palette.divider,
              width: FmBorder.hairline,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(FmRadius.m),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(icon, size: 20, color: tint),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Text(
                      slot,
                      style: FmText.nano.copyWith(color: palette.textTertiary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: FmSpace.s12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FmText.body.copyWith(color: palette.textPrimary),
              ),
            ),
            Icon(
              CupertinoIcons.chevron_forward,
              size: 16,
              color: palette.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.app,
    required this.added,
    required this.onTap,
  });

  final _MineApp app;
  final bool added;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: FmGrid.rowHeightSingle,
        child: Row(
          children: [
            Icon(app.icon, size: 20, color: app.tint),
            const SizedBox(width: FmSpace.s12),
            Expanded(
              child: Text(
                app.label,
                style: FmText.body.copyWith(color: palette.textPrimary),
              ),
            ),
            Text(
              added ? '已添加' : '添加',
              style: FmText.caption.copyWith(
                color: added ? palette.textTertiary : palette.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
