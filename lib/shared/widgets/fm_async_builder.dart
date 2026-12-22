import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import 'fm_button.dart';
import 'fm_skeleton.dart';

/// 统一异步加载骨架 / 错误重试（页面层复用）。
class FmAsyncBuilder<T> extends StatelessWidget {
  const FmAsyncBuilder({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.loading,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: false,
      loading: () => loading ?? const FmPageSkeleton(),
      error: (error, _) => FmErrorView(onRetry: onRetry),
      data: builder,
    );
  }
}

/// 本地读取错误态（不使用「网络」文案）。
class FmErrorView extends StatelessWidget {
  const FmErrorView({super.key, this.onRetry, this.message});

  final VoidCallback? onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.all(FmSpace.s32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle,
            size: 32,
            color: palette.textTertiary,
          ),
          const SizedBox(height: FmSpace.s16),
          Text(
            message ?? '本地数据读取失败',
            textAlign: TextAlign.center,
            style: FmText.bodyL.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: FmSpace.s8),
          Text(
            '请重试；若持续失败请重启应用。',
            textAlign: TextAlign.center,
            style: FmText.bodyS.copyWith(color: palette.textSecondary),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: FmSpace.s24),
            FmButton(label: '重新加载', onPressed: onRetry),
          ],
        ],
      ),
    );
  }
}
