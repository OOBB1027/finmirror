import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// C-09/C-10 分组表 + 设置行（表驱动）。
enum FmRowType { navigate, toggle, value, action, footer }

class FmRowConfig {
  const FmRowConfig({
    required this.title,
    this.type = FmRowType.navigate,
    this.subtitle,
    this.icon,
    this.trailingText,
    this.trailing,
    this.switchValue,
    this.onTap,
    this.onSwitchChanged,
    this.showDivider = true,
    this.redDot = false,
    this.titleColor,
  });

  final String title;
  final FmRowType type;
  final String? subtitle;
  final Widget? icon;
  final String? trailingText;
  final Widget? trailing;
  final bool? switchValue;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onSwitchChanged;
  final bool showDivider;
  final bool redDot;
  final Color? titleColor;
}

class FmGroupedSection extends StatelessWidget {
  const FmGroupedSection({
    super.key,
    this.header,
    this.footer,
    required this.rows,
    this.emptyText,
    this.margin = const EdgeInsets.fromLTRB(
      FmSpace.s16,
      0,
      FmSpace.s16,
      FmSpace.s16,
    ),
  });

  final String? header;
  final String? footer;
  final List<FmRowConfig> rows;

  /// 非空且 rows 为空时显示紧凑空态。
  final String? emptyText;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              FmSpace.s16,
              FmSpace.s16,
              FmSpace.s8,
            ),
            child: Text(
              header!,
              style: FmText.caption.copyWith(color: palette.textSecondary),
            ),
          ),
        Container(
          margin: margin,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: FmRadius.card,
            border: Border.all(
              color: palette.divider,
              width: FmBorder.hairline,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: rows.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: FmSpace.s24),
                  child: Center(
                    child: Text(
                      emptyText ?? '暂无数据',
                      style: FmText.bodyS.copyWith(color: palette.textTertiary),
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < rows.length; i++)
                      _RowView(
                        config: rows[i],
                        showDivider: rows[i].showDivider && i != rows.length - 1,
                      ),
                  ],
                ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              FmSpace.s16,
              0,
              FmSpace.s16,
              FmSpace.s16,
            ),
            child: Text(
              footer!,
              style: FmText.caption.copyWith(color: palette.textTertiary),
            ),
          ),
      ],
    );
  }
}

class _RowView extends StatelessWidget {
  const _RowView({required this.config, required this.showDivider});

  final FmRowConfig config;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final hasSubtitle = config.subtitle != null;
    final height = hasSubtitle
        ? FmGrid.rowHeightSettingWithSub
        : FmGrid.rowHeightSingle;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (config.type == FmRowType.toggle) {
          config.onSwitchChanged?.call(!(config.switchValue ?? false));
          config.onTap?.call();
        } else {
          config.onTap?.call();
        }
      },
      child: Container(
        constraints: BoxConstraints(minHeight: height),
        padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
                  bottom: BorderSide(
                    color: palette.divider,
                    width: FmBorder.hairline,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            if (config.icon != null) ...[
              config.icon!,
              const SizedBox(width: FmSpace.s12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          config.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FmText.bodyL.copyWith(
                            color: config.titleColor ?? palette.textPrimary,
                          ),
                        ),
                      ),
                      if (config.redDot) ...[
                        const SizedBox(width: FmSpace.s8),
                        const FmRedDot(),
                      ],
                    ],
                  ),
                  if (hasSubtitle)
                    Padding(
                      padding: const EdgeInsets.only(top: FmSpace.s2),
                      child: Text(
                        config.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FmText.bodyS.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (config.trailingText != null)
              Text(
                config.trailingText!,
                style: FmText.bodyS.copyWith(color: palette.textSecondary),
              ),
            if (config.type == FmRowType.toggle)
              Padding(
                padding: const EdgeInsets.only(left: FmSpace.s8),
                child: CupertinoSwitch(
                  value: config.switchValue ?? false,
                  activeTrackColor: palette.primary,
                  onChanged: config.onSwitchChanged,
                ),
              ),
            if (config.trailing != null) ...[
              const SizedBox(width: FmSpace.s8),
              config.trailing!,
            ],
            if (config.type == FmRowType.navigate)
              Padding(
                padding: const EdgeInsets.only(left: FmSpace.s4),
                child: Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: palette.textTertiary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// C-05 红点。
class FmRedDot extends StatelessWidget {
  const FmRedDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: FmColors.error,
        shape: BoxShape.circle,
      ),
    );
  }
}
