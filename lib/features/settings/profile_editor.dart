import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../shared/widgets/fm_bottom_sheet.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_dialog.dart';
import '../../shared/widgets/fm_toast.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// 编辑本地用户资料：昵称（≤12 字）+ 头像占位槽位（P36/P37/P39）。
/// 无账号体系，仅写本地 app_settings（settings.md §5.1）。
Future<void> editLocalProfile(BuildContext context, WidgetRef ref) async {
  final repository = ref.read(repositoryProvider);
  final settings = await repository.settings();
  if (!context.mounted) return;
  final initialNickname = settings['user.nickname'] ?? '本地用户';
  var avatarSlot = settings['user.avatar_slot'] ?? 'P36';
  var nickname = initialNickname;
  final controller = TextEditingController(text: initialNickname);

  await showFmBottomSheet(
    context,
    title: '编辑资料',
    child: StatefulBuilder(
      builder: (context, setSheetState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    final index = await showFmActionSheet(
                      context,
                      title: '选择头像槽位',
                      options: const ['P36', 'P37', 'P39'],
                      selectedIndex: const ['P36', 'P37', 'P39']
                          .indexOf(avatarSlot),
                    );
                    if (index == null) return;
                    setSheetState(() {
                      avatarSlot = const ['P36', 'P37', 'P39'][index];
                    });
                  },
                  child: _AvatarSlot(slot: avatarSlot),
                ),
                const SizedBox(width: FmSpace.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('昵称', style: FmText.caption),
                      const SizedBox(height: FmSpace.s4),
                      CupertinoTextField(
                        controller: controller,
                        maxLength: 12,
                        placeholder: '本地用户',
                        padding: const EdgeInsets.symmetric(
                          horizontal: FmSpace.s12,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(),
                        onChanged: (value) => nickname = value,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: FmSpace.s16),
            Text(
              '昵称与头像只保存在本机，不涉及账号登录。',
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
          final name = nickname.trim();
          if (name.isEmpty) {
            FmToast.show(context, '昵称不能为空');
            return;
          }
          await repository.setSetting('user.nickname', name);
          await repository.setSetting('user.avatar_slot', avatarSlot);
          ref.invalidate(settingsProvider);
          if (!context.mounted) return;
          FmToast.show(context, '保存成功');
          Navigator.of(context).maybePop();
        },
      ),
    ],
  );
  controller.dispose();
}

class _AvatarSlot extends StatelessWidget {
  const _AvatarSlot({required this.slot});

  final String slot;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: FmTheme.paletteOf(context).surfaceAlt,
        shape: BoxShape.circle,
        border: Border.all(
          color: FmTheme.paletteOf(context).divider,
          width: FmBorder.hairline,
        ),
      ),
      alignment: Alignment.center,
      child: Text(slot, style: FmText.nano),
    );
  }
}
