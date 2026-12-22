import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Scaffold;

import '../../shared/widgets/fm_bottom_sheet.dart';
import '../../shared/widgets/fm_grouped_list.dart';
import '../../shared/widgets/fm_nav_bar.dart';
import '../../shared/widgets/fm_placeholder.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// 二级页：关于（settings.md §1.4）。版本与数据版本为本地常量，无网络检查。
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const appVersion = '1.0.0';
  static const dataVersion = 'v1';

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Scaffold(
      appBar: const FmNavBar(title: '关于'),
      backgroundColor: palette.background,
      body: ListView(
        padding: const EdgeInsets.only(top: FmSpace.s24),
        children: [
          const Center(
            child: FmPlaceholder(
              slot: 'P43',
              width: 96,
              height: 96,
              radius: 20,
            ),
          ),
          const SizedBox(height: FmSpace.s16),
          Text(
            'FinMirror',
            textAlign: TextAlign.center,
            style: FmText.bodyL.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: FmSpace.s8),
          Text(
            '版本 $appVersion',
            textAlign: TextAlign.center,
            style: FmText.bodyS.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s2),
          Text(
            '数据版本 $dataVersion',
            textAlign: TextAlign.center,
            style: FmText.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s24),
          FmGroupedSection(
            rows: [
              FmRowConfig(
                title: '开源许可',
                onTap: () => _showTextSheet(
                  context,
                  title: '开源许可',
                  body: '本应用基于 Flutter 构建，遵循 BSD 3-Clause 许可。'
                      '本地数据库使用 drift，图表由 Flutter 自绘，文件选择使用 file_picker。'
                      '各依赖的完整许可文本随应用安装包一同分发。',
                ),
              ),
              FmRowConfig(
                title: '隐私说明',
                onTap: () => _showTextSheet(
                  context,
                  title: '隐私说明',
                  body: 'FinMirror 为纯本地离线应用，不联网、不上传、不埋点。'
                      '账户、流水、导入文件与设置全部保存在本机 SQLite 数据库；'
                      '导出备份由你自行选择保存位置。删除数据请使用设置页「清空本地数据」。',
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              FmSpace.s16,
              FmSpace.s16,
              FmSpace.s32,
            ),
            child: Text(
              '版权说明：界面为个人财务管理的原创实现，品牌素材使用占位槽位；'
              '本应用与任何银行机构无隶属关系。',
              textAlign: TextAlign.center,
              style: FmText.caption.copyWith(color: palette.textTertiary),
            ),
          ),
        ],
      ),
    );
  }

  static void _showTextSheet(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showFmBottomSheet(
      context,
      title: title,
      child: Text(
        body,
        style: FmText.bodyS.copyWith(
          color: FmTheme.paletteOf(context).textSecondary,
        ),
      ),
    );
  }
}
