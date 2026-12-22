import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/import/import_worker.dart';
import '../../shared/widgets/fm_button.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';

/// 解析中遮罩（layout-import.md §3.3，BUG-12）：
/// 三计数器 + 解析超过 3 秒后才显示百分比 + 可取消。
class ImportParsingView extends StatefulWidget {
  const ImportParsingView({
    super.key,
    required this.startedAt,
    required this.progress,
    required this.onCancel,
  });

  final DateTime startedAt;
  final ImportProgress? progress;
  final VoidCallback onCancel;

  @override
  State<ImportParsingView> createState() => _ImportParsingViewState();
}

class _ImportParsingViewState extends State<ImportParsingView> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final elapsed = DateTime.now().difference(widget.startedAt);
    final progress = widget.progress;
    final total = progress?.total ?? 0;
    final read = progress?.read ?? 0;
    // 少于 3 秒不显示百分比，避免进度条闪烁（§3.3）。
    final showPercent = elapsed >= const Duration(seconds: 3) && total > 0;
    final value = showPercent ? (read / total).clamp(0.0, 1.0) : null;

    return ColoredBox(
      color: palette.background.withValues(alpha: 0.92),
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(FmSpace.s24),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: FmRadius.card,
            border: Border.all(
              color: palette.divider,
              width: FmBorder.hairline,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '正在解析文件...',
                style: FmText.title.copyWith(color: palette.textPrimary),
              ),
              const SizedBox(height: FmSpace.s16),
              SizedBox(
                width: 180,
                child: Column(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: CircularProgressIndicator(
                        value: value,
                        strokeWidth: 3,
                        color: palette.primary,
                        backgroundColor: palette.divider,
                      ),
                    ),
                    if (showPercent) ...[
                      const SizedBox(height: FmSpace.s8),
                      Text(
                        '${(value! * 100).round()}%',
                        style: FmText.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: FmSpace.s16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _counter(palette, '已读取行', read),
                  _counter(palette, '有效行', progress?.ok ?? 0),
                  _counter(palette, '异常行', progress?.failed ?? 0),
                ],
              ),
              const SizedBox(height: FmSpace.s16),
              SizedBox(
                width: double.infinity,
                child: FmButton(
                  label: '取消',
                  variant: FmButtonVariant.secondary,
                  expanded: true,
                  onPressed: widget.onCancel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _counter(FmPalette palette, String label, int value) {
    return Column(
      children: [
        Text(
          '$value',
          style: FmText.body.copyWith(
            color: palette.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: FmText.nano.copyWith(color: palette.textTertiary),
        ),
      ],
    );
  }
}
