import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/periods.dart';
import '../../data/db/app_database.dart';
import '../../data/import/amount_edit_import.dart';
import '../../data/import/import_service.dart';
import '../../data/import/import_temp_store.dart';
import '../../data/import/import_worker.dart';
import '../../data/models/import_models.dart';
import '../../data/providers.dart';
import '../../router/fm_router.dart';
import '../edit/edit_pin_service.dart';
import '../../shared/widgets/fm_bottom_sheet.dart';
import '../../shared/widgets/fm_button.dart';
import '../../shared/widgets/fm_clear_data.dart';
import '../../shared/widgets/fm_dialog.dart';
import '../../shared/widgets/fm_empty_state.dart';
import '../../shared/widgets/fm_nav_bar.dart';
import '../../shared/widgets/fm_section_header.dart';
import '../../shared/widgets/fm_skeleton.dart';
import '../../shared/widgets/fm_toast.dart';
import '../../theme/fm_theme.dart';
import '../../theme/fm_tokens.dart';
import '../settings/backup_action.dart';
import 'import_parsing_view.dart';

/// M5 导入中心：选择文件 → 解析 → 预览/映射 → 冲突策略 → 写库 → 结果。
class ImportCenterPage extends ConsumerStatefulWidget {
  const ImportCenterPage({super.key});

  @override
  ConsumerState<ImportCenterPage> createState() => _ImportCenterPageState();
}

class _ImportCenterPageState extends ConsumerState<ImportCenterPage> {
  bool _busy = false;
  bool _parsing = false;
  ImportProgress? _progress;
  DateTime _parseStartedAt = DateTime.now();
  ImportParseJob? _parseJob;

  /// 在后台 isolate 解析 + 映射；返回 null 表示用户取消（BUG-12）。
  Future<ImportStage?> _runParse(
    Uint8List bytes,
    String fileName, {
    FieldMapping? mappingOverride,
  }) async {
    final job = await ImportParseJob.start(
      bytes: bytes,
      fileName: fileName,
      mappingOverride: mappingOverride,
      onProgress: (progress) {
        if (mounted) setState(() => _progress = progress);
      },
    );
    _parseJob = job;
    if (mounted) {
      setState(() {
        _parsing = true;
        _progress = null;
        _parseStartedAt = DateTime.now();
      });
    }
    try {
      return await job.result;
    } finally {
      _parseJob = null;
      if (mounted) setState(() => _parsing = false);
    }
  }

  void _cancelParsing() {
    _parseJob?.cancel();
    if (mounted) setState(() => _parsing = false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final batches = ref.watch(importBatchesProvider);
    return Scaffold(
      backgroundColor: palette.background,
      appBar: FmNavBar(
        title: '导入中心',
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(44, 44),
          onPressed: _showFormats,
          child: Icon(
            CupertinoIcons.question_circle,
            size: 20,
            color: palette.textPrimary,
          ),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding:
                const EdgeInsets.only(top: FmSpace.s12, bottom: FmSpace.s24),
            children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
            padding: const EdgeInsets.all(FmSpace.s16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: FmRadius.card,
              border: Border.all(
                color: palette.divider,
                width: FmBorder.hairline,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '导入本地账单',
                  style: FmText.body.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: FmSpace.s4),
                Text(
                  '从银行导出的 CSV / XLSX / OFX 文件导入账户与流水，数据只保存在本机。',
                  style: FmText.bodyS.copyWith(color: palette.textSecondary),
                ),
                const SizedBox(height: FmSpace.s16),
                FmButton(
                  label: '选择文件',
                  expanded: true,
                  loading: _busy,
                  onPressed: _busy ? null : _pickFile,
                ),
                const SizedBox(height: FmSpace.s8),
                // 开发B：改金额导入（SCENARIOS-SPEC §四）。与「选择文件」
                // 走同一解析链路，但按(日期+对方)匹配既有流水改金额（级联），
                // 未匹配插入；进入前必须过金额编辑口令。
                FmButton(
                  label: '改金额导入（需口令）',
                  variant: FmButtonVariant.secondary,
                  expanded: true,
                  loading: _busy,
                  onPressed: _busy ? null : _pickFileAmountEdit,
                ),
                const SizedBox(height: FmSpace.s8),
                Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _showFormats,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: FmSpace.s16,
                        vertical: FmSpace.s8,
                      ),
                      child: Text(
                        '查看支持的格式',
                        style: FmText.bodyS.copyWith(color: palette.primary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: FmSpace.s16),
          const FmSectionHeader(title: '最近导入'),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: FmRadius.card,
              border: Border.all(
                color: palette.divider,
                width: FmBorder.hairline,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: batches.when(
              skipLoadingOnRefresh: false,
              data: (list) {
                if (list.isEmpty) {
                  return const FmEmptyState(
                    title: '暂无导入记录',
                    description: '选择文件导入后，最近记录会显示在这里。',
                    compact: true,
                  );
                }
                return Column(
                  children: [
                    for (var i = 0; i < list.length; i++)
                      _BatchRow(
                        batch: list[i],
                        showDivider: i != list.length - 1,
                        onTap: () => _showBatchDetail(list[i]),
                      ),
                  ],
                );
              },
              // 静态骨架（不做循环动画，避免测试与低性能设备持续重绘）。
              loading: () => const Padding(
                padding: EdgeInsets.all(FmSpace.s16),
                child: Column(
                  children: [
                    FmSkeleton(height: 56, radius: FmRadius.m),
                    SizedBox(height: FmSpace.s8),
                    FmSkeleton(height: 56, radius: FmRadius.m),
                  ],
                ),
              ),
              error: (error, stack) => FmEmptyState(
                title: '导入记录读取失败',
                description: '请稍后重试。',
                actionLabel: '重新加载',
                onAction: () => ref.invalidate(importBatchesProvider),
                compact: true,
              ),
            ),
          ),
          const SizedBox(height: FmSpace.s24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: FmSpace.s16),
            child: Row(
              children: [
                Expanded(
                  child: FmButton(
                    label: '导出备份',
                    variant: FmButtonVariant.secondary,
                    expanded: true,
                    onPressed: () => exportLocalBackup(context, ref),
                  ),
                ),
                const SizedBox(width: FmSpace.s12),
                Expanded(
                  child: FmButton(
                    label: '清空本地数据',
                    variant: FmButtonVariant.danger,
                    expanded: true,
                    onPressed: _clearData,
                  ),
                ),
              ],
            ),
          ),
          ],
        ),
          if (_parsing)
            Positioned.fill(
              child: ImportParsingView(
                startedAt: _parseStartedAt,
                progress: _progress,
                onCancel: _cancelParsing,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickFile() async {
    PlatformFile? file;
    try {
      file = await FilePicker.pickFile(
        dialogTitle: '选择账单文件',
        type: FileType.custom,
        allowedExtensions: const ['csv', 'txt', 'xlsx', 'ofx'],
      );
    } catch (_) {
      if (!mounted) return;
      FmToast.show(context, '当前环境无法打开文件选择器');
      return;
    }
    if (file == null) return;
    Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (_) {
      if (mounted) FmToast.show(context, '文件读取失败，请重新选择');
      return;
    }
    if (bytes.isEmpty) {
      if (mounted) FmToast.show(context, '文件内容为空，请重新选择');
      return;
    }
    final service = ref.read(importServiceProvider);
    final temp = ImportTempCopy();

    setState(() => _busy = true);
    try {
      // 解析前先落临时副本，取消或流程结束后统一删除（BUG-12）。
      await temp.create(bytes, file.name);
      var stage = await _runParse(bytes, file.name);
      if (stage == null) return;
      var analysis = await service.completeAnalysis(stage);

      // BUG-11：通用 CSV 即使启发式已命中必填项，也进入映射步让用户可改。
      if (ImportService.requiresMappingPrompt(
        analysis.parse.format,
        analysis.mapping,
      )) {
        if (!mounted) return;
        final mapping = await _showMappingSheet(analysis);
        if (mapping == null) return;
        stage = await _runParse(
          bytes,
          file.name,
          mappingOverride: mapping,
        );
        if (stage == null) return;
        analysis = await service.completeAnalysis(stage);
      }

      if (!mounted) return;
      final proceed = await _showPreview(analysis);
      if (!proceed) return;

      var strategy = ImportStrategy.skip;
      if (analysis.conflictCount > 0) {
        if (!mounted) return;
        strategy = await _showConflict(analysis) ?? ImportStrategy.skip;
      }

      if (!analysis.canCommit) {
        if (!mounted) return;
        await _showFailure('没有可导入的有效记录，请检查文件内容。');
        return;
      }

      if (!mounted) return;
      final confirmed = await showFmConfirmDialog(
        context,
        title: '确认导入',
        message: '将写入 ${analysis.mapped.okCount} 条流水记录，是否继续？',
        confirmText: '确认导入',
      );
      if (!confirmed) return;

      final result = await service.commit(analysis, strategy: strategy);
      if (!mounted) return;
      invalidateData(ref);
      await _showResult(result);
    } catch (error) {
      if (!mounted) return;
      await _showFailure('文件解析失败：$error');
    } finally {
      await temp.dispose();
      if (mounted) {
        setState(() {
          _busy = false;
          _parsing = false;
        });
      }
    }
  }

  /// 改金额导入（SCENARIOS-SPEC §四）：先过口令（无口令引导设置页），
  /// 再走同一解析/映射链路，最后由 AmountEditImport 按(日期+对方)匹配
  /// 改金额（余额级联）或插入，结果页给出「新增N/更新N/失败N」。
  Future<void> _pickFileAmountEdit() async {
    // 口令门禁在解析与写库之前（批量改金额同样受门禁）。
    final unlocked =
        await requestAmountEditUnlock(context, ref);
    if (!unlocked || !mounted) return;

    PlatformFile? file;
    try {
      file = await FilePicker.pickFile(
        dialogTitle: '选择改金额账单文件',
        type: FileType.custom,
        allowedExtensions: const ['csv', 'txt', 'xlsx', 'ofx'],
      );
    } catch (_) {
      if (mounted) FmToast.show(context, '当前环境无法打开文件选择器');
      return;
    }
    if (file == null) return;
    Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (_) {
      if (mounted) FmToast.show(context, '文件读取失败，请重新选择');
      return;
    }
    if (bytes.isEmpty) {
      if (mounted) FmToast.show(context, '文件内容为空，请重新选择');
      return;
    }

    final temp = ImportTempCopy();
    setState(() => _busy = true);
    try {
      await temp.create(bytes, file.name);
      var stage = await _runParse(bytes, file.name);
      if (stage == null || !mounted) return;

      if (ImportService.requiresMappingPrompt(
        stage.parse.format,
        stage.mapping,
      )) {
        final analysis =
            await ref.read(importServiceProvider).completeAnalysis(stage);
        if (!mounted) return;
        final mapping = await _showMappingSheet(analysis);
        if (!mounted) return;
        if (mapping == null) return;
        stage = await _runParse(bytes, file.name, mappingOverride: mapping);
        if (stage == null || !mounted) return;
      }

      if (!stage.mapping.isComplete) {
        await _showFailure('必填字段未完成映射，无法改金额导入。');
        return;
      }
      if (stage.mapped.transactions.isEmpty) {
        await _showFailure('没有可导入的有效记录，请检查文件内容。');
        return;
      }

      final confirmed = await showFmConfirmDialog(
        context,
        title: '确认改金额导入',
        message: '匹配的流水将按本次金额修正并重算余额，未匹配的作为新流水'
            '插入。是否继续？',
        confirmText: '确认导入',
      );
      if (!confirmed || !mounted) return;

      final engine = AmountEditImport(ref.read(databaseProvider));
      final result = await engine.commitStage(stage);
      if (!mounted) return;
      invalidateData(ref);
      await _showAmountEditResult(result);
    } catch (error) {
      if (!mounted) return;
      await _showFailure('文件解析失败：$error');
    } finally {
      await temp.dispose();
      if (mounted) {
        setState(() {
          _busy = false;
          _parsing = false;
        });
      }
    }
  }

  Future<void> _showAmountEditResult(AmountEditCommitResult result) async {
    final (color, title) = switch (result.status) {
      ImportBatchStatus.success => (FmColors.importSuccess, '改金额导入完成'),
      ImportBatchStatus.unchanged => (FmColors.textTertiary, '无变化'),
      ImportBatchStatus.partial => (FmColors.importPartial, '部分成功'),
      _ => (FmColors.importFail, '导入失败'),
    };
    await showFmBottomSheet(
      context,
      title: '导入结果',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Icon(
              result.status == ImportBatchStatus.success
                  ? CupertinoIcons.checkmark_circle_fill
                  : CupertinoIcons.exclamationmark_circle_fill,
              size: 64,
              color: color,
            ),
          ),
          const SizedBox(height: FmSpace.s8),
          Center(
            child: Text(title,
                style: FmText.h3.copyWith(color: color)),
          ),
          const SizedBox(height: FmSpace.s16),
          _SummaryLine(label: '新增', value: '${result.inserted} 条'),
          _SummaryLine(label: '更新金额', value: '${result.updated} 条'),
          _SummaryLine(label: '失败', value: '${result.failed} 条'),
          _SummaryLine(
              label: '新增账户', value: '${result.accountsCreated} 个'),
          if (result.errors.isNotEmpty) _ErrorList(errors: result.errors),
          const SizedBox(height: FmSpace.s16),
          FmButton(
            label: '返回导入中心',
            variant: FmButtonVariant.secondary,
            expanded: true,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }

  Future<FieldMapping?> _showMappingSheet(ImportAnalysis analysis) async {
    final headers = analysis.parse.headers;
    if (headers.isEmpty) return null;
    var mapping = analysis.mapping;
    FieldMapping? result;
    await showFmBottomSheet(
      context,
      title: '字段映射',
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          final palette = FmTheme.paletteOf(context);
          final missing = mapping.missingRequired;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '请将文件列名对应到系统字段，必填项标 *',
                style: FmText.bodyS.copyWith(color: palette.textSecondary),
              ),
              const SizedBox(height: FmSpace.s8),
              for (final field in SystemField.values)
                _MappingRow(
                  label: field.required ? '* ${field.label}' : field.label,
                  header: mapping.indexOf(field) == null
                      ? '不导入'
                      : headers[mapping.indexOf(field)!],
                  onTap: () async {
                    final index = await showFmActionSheet(
                      context,
                      title: field.label,
                      options: [...headers, '不导入'],
                      selectedIndex: mapping.indexOf(field),
                    );
                    if (index == null) return;
                    setSheetState(() {
                      mapping = mapping.copyWith(
                        field,
                        index >= headers.length ? null : index,
                      );
                    });
                  },
                ),
              const SizedBox(height: FmSpace.s8),
              if (missing.isNotEmpty)
                Text(
                  '缺少必填映射：${missing.map((f) => f.label).join('、')}',
                  style: FmText.caption.copyWith(color: FmColors.error),
                ),
              const SizedBox(height: FmSpace.s12),
              Row(
                children: [
                  Expanded(
                    child: FmButton(
                      label: '取消',
                      variant: FmButtonVariant.secondary,
                      expanded: true,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  const SizedBox(width: FmSpace.s8),
                  Expanded(
                    child: FmButton(
                      label: '完成',
                      expanded: true,
                      onPressed: missing.isEmpty
                          ? () {
                              result = mapping;
                              Navigator.of(context).maybePop();
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
    return result;
  }

  Future<bool> _showPreview(ImportAnalysis analysis) async {
    var proceed = false;
    final palette = FmTheme.paletteOf(context);
    await showFmBottomSheet(
      context,
      title: '导入预览',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SummaryLine(label: '文件名', value: analysis.fileName),
          _SummaryLine(
            label: '大小',
            value: formatFileSize(analysis.fileSize),
          ),
          _SummaryLine(label: '编码', value: analysis.parse.encoding),
          _SummaryLine(
            label: '格式',
            value: _formatLabel(analysis.parse.format),
          ),
          _SummaryLine(label: '行数', value: '${analysis.parse.rowTotal}'),
          const SizedBox(height: FmSpace.s8),
          Text(
            '识别 账户 ${analysis.accountCount} 个 · 流水 ${analysis.mapped.okCount} 条'
            ' · 分类 ${analysis.distinctCategories.length} 个'
            ' · 跳过 ${analysis.mapped.skipCount} 条',
            style: FmText.bodyS.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: FmSpace.s12),
          if (analysis.conflictCount > 0)
            Text(
              '发现 ${analysis.conflictCount} 条可能与历史记录重复',
              style: FmText.bodyS.copyWith(color: FmColors.warning),
            ),
          const SizedBox(height: FmSpace.s8),
          _PreviewTable(analysis: analysis),
          const SizedBox(height: FmSpace.s8),
          Text(
            '仅预览前 20 行',
            style: FmText.caption.copyWith(color: palette.textTertiary),
          ),
          if (analysis.errors.isNotEmpty) ...[
            const SizedBox(height: FmSpace.s8),
            _ErrorList(errors: analysis.errors),
          ],
          const SizedBox(height: FmSpace.s12),
          Row(
            children: [
              Expanded(
                child: FmButton(
                  label: '返回重选',
                  variant: FmButtonVariant.secondary,
                  expanded: true,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(width: FmSpace.s8),
              Expanded(
                child: FmButton(
                  label: '下一步',
                  expanded: true,
                  onPressed: () {
                    proceed = true;
                    Navigator.of(context).maybePop();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return proceed;
  }

  Future<ImportStrategy?> _showConflict(ImportAnalysis analysis) async {
    var strategy = ImportStrategy.skip;
    ImportStrategy? result;
    await showFmBottomSheet(
      context,
      title: '发现 ${analysis.conflictCount} 条可能重复的记录',
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          final palette = FmTheme.paletteOf(context);
          Widget option(ImportStrategy value, String label, String note) {
            final selected = strategy == value;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setSheetState(() => strategy = value),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Icon(
                      selected
                          ? CupertinoIcons.checkmark_circle_fill
                          : CupertinoIcons.circle,
                      size: 18,
                      color: selected ? palette.primary : palette.textTertiary,
                    ),
                    const SizedBox(width: FmSpace.s8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            label,
                            style: FmText.body.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          if (note.isNotEmpty)
                            Text(
                              note,
                              style: FmText.caption.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '判定依据：账户 + 时间 + 金额 + 对方 + 备注',
                style: FmText.caption.copyWith(color: palette.textSecondary),
              ),
              const SizedBox(height: FmSpace.s8),
              option(ImportStrategy.skip, '跳过重复（推荐）', '与历史记录一致的条目不再写入'),
              option(ImportStrategy.keep, '保留两条（全部导入）', '重复条目也会写入本地账本'),
              option(ImportStrategy.overwrite, '以新记录覆盖旧记录', '历史记录将被本次数据替换'),
              const SizedBox(height: FmSpace.s12),
              Row(
                children: [
                  Expanded(
                    child: FmButton(
                      label: '取消',
                      variant: FmButtonVariant.secondary,
                      expanded: true,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  const SizedBox(width: FmSpace.s8),
                  Expanded(
                    child: FmButton(
                      label: '确认导入',
                      expanded: true,
                      onPressed: () {
                        result = strategy;
                        Navigator.of(context).maybePop();
                      },
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
    return result;
  }

  Future<void> _showResult(ImportCommitResult result) async {
    final palette = FmTheme.paletteOf(context);
    final (color, title) = switch (result.status) {
      ImportBatchStatus.success => (FmColors.importSuccess, '导入完成'),
      ImportBatchStatus.unchanged => (FmColors.textTertiary, '无新增记录'),
      ImportBatchStatus.partial => (FmColors.importPartial, '部分成功'),
      _ => (FmColors.importFail, '导入失败'),
    };
    final isOk = result.status == ImportBatchStatus.success ||
        result.status == ImportBatchStatus.unchanged;
    await showFmBottomSheet(
      context,
      title: '导入结果',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Icon(
              isOk
                  ? CupertinoIcons.checkmark_circle_fill
                  : CupertinoIcons.exclamationmark_circle_fill,
              size: 64,
              color: color,
            ),
          ),
          const SizedBox(height: FmSpace.s8),
          Center(
            child: Text(
              title,
              style: FmText.h3.copyWith(color: color),
            ),
          ),
          const SizedBox(height: FmSpace.s8),
          Center(
            child: Text(
              '成功 ${result.rowOk} 条 · 跳过 ${result.rowSkip} 条 · 失败 ${result.rowFail} 条',
              style: FmText.bodyS.copyWith(color: palette.textSecondary),
            ),
          ),
          const SizedBox(height: FmSpace.s16),
          _SummaryLine(label: '新增账户', value: '${result.accountsCreated} 个'),
          if (result.errors.isNotEmpty) _ErrorList(errors: result.errors),
          const SizedBox(height: FmSpace.s16),
          Row(
            children: [
              Expanded(
                child: FmButton(
                  label: '查看流水',
                  expanded: true,
                  onPressed: () {
                    Navigator.of(context).maybePop();
                    FmRoutes.pushTransactions(context);
                  },
                ),
              ),
              const SizedBox(width: FmSpace.s8),
              Expanded(
                child: FmButton(
                  label: '返回导入中心',
                  variant: FmButtonVariant.secondary,
                  expanded: true,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showFailure(String message) async {
    final palette = FmTheme.paletteOf(context);
    await showFmBottomSheet(
      context,
      title: '导入失败',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            CupertinoIcons.xmark_circle_fill,
            size: 64,
            color: FmColors.importFail,
          ),
          const SizedBox(height: FmSpace.s8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: FmText.bodyS.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s16),
          FmButton(
            label: '返回导入中心',
            variant: FmButtonVariant.secondary,
            expanded: true,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }

  Future<void> _showFormats() async {
    final palette = FmTheme.paletteOf(context);
    await showFmBottomSheet(
      context,
      title: '支持的文件格式',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('标准模板 CSV', style: FmText.bodyL.copyWith(color: palette.textPrimary)),
          const SizedBox(height: FmSpace.s4),
          Text(
            '交易时间,交易类型,收支方向,金额,账户号,账户名称,对方户名,对方账号,备注,分类,币种',
            style: FmText.bodyS.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s4),
          Text(
            '* 交易时间必填，支持 4 种格式；* 金额必填。其余列可选，缺账户列归「未指定账户」。',
            style: FmText.bodyS.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s16),
          Text('Excel（.xlsx）与 OFX', style: FmText.bodyL.copyWith(color: palette.textPrimary)),
          const SizedBox(height: FmSpace.s4),
          Text(
            '首行表头与标准模板一致时按标准列识别；OFX 按账单流水节点解析。',
            style: FmText.bodyS.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: FmSpace.s16),
          Text('限制与编码', style: FmText.bodyL.copyWith(color: palette.textPrimary)),
          const SizedBox(height: FmSpace.s4),
          Text(
            '单文件 20 MB、200,000 行；编码支持 UTF-8 / UTF-8 BOM / GB18030；'
            '分隔符 , ; TAB 按首行择多；支持 "" 转义。',
            style: FmText.bodyS.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }

  Future<void> _showBatchDetail(ImportBatch batch) async {
    final repository = ref.read(repositoryProvider);
    final errors = await repository.importErrors(batch.id);
    if (!mounted) return;
    final palette = FmTheme.paletteOf(context);
    await showFmBottomSheet(
      context,
      title: batch.fileName,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SummaryLine(label: '时间', value: formatBatchTime(batch.startedAt)),
          _SummaryLine(label: '大小', value: formatFileSize(batch.fileSize)),
          _SummaryLine(label: '格式', value: _formatLabel(ImportFormat.fromValue(batch.format))),
          _SummaryLine(label: '行数', value: '${batch.rowTotal}'),
          _SummaryLine(
            label: '结果',
            value: '成功 ${batch.rowOk} · 跳过 ${batch.rowSkip} · 失败 ${batch.rowFail}',
          ),
          const SizedBox(height: FmSpace.s8),
          if (errors.isEmpty)
            Text(
              '没有异常行',
              style: FmText.bodyS.copyWith(color: palette.textSecondary),
            )
          else
            _ErrorList(
              errors: [
                for (final error in errors)
                  ImportRowError(
                    lineNo: error.lineNo,
                    code: error.code,
                    detail: error.detail,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _clearData() async {
    final confirmed = await confirmClearLocalData(context);
    if (!confirmed || !mounted) return;
    await ref.read(repositoryProvider).clearAllData();
    if (!mounted) return;
    invalidateData(ref);
    FmToast.show(context, '本地数据已清空');
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FmSpace.s2),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: FmText.bodyS.copyWith(color: palette.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: FmText.bodyS.copyWith(color: palette.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _MappingRow extends StatelessWidget {
  const _MappingRow({
    required this.label,
    required this.header,
    required this.onTap,
  });

  final String label;
  final String header;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: palette.divider, width: FmBorder.hairline),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 96,
              child: Text(
                label,
                style: FmText.body.copyWith(color: palette.textPrimary),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 120),
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: FmSpace.s8),
                  decoration: BoxDecoration(
                    color: palette.surfaceAlt,
                    borderRadius: BorderRadius.circular(FmRadius.m),
                    border: Border.all(
                      color: palette.divider,
                      width: FmBorder.hairline,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          header,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FmText.bodyS.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      Icon(
                        CupertinoIcons.chevron_down,
                        size: 12,
                        color: palette.textTertiary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewTable extends StatelessWidget {
  const _PreviewTable({required this.analysis});

  final ImportAnalysis analysis;

  static const _widths = [140.0, 96.0, 120.0, 160.0];

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final headers = analysis.parse.headers;
    final rows = analysis.parse.rows.take(20).toList();
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: palette.divider, width: FmBorder.hairline),
        borderRadius: BorderRadius.circular(FmRadius.m),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: palette.surfaceAlt,
              child: Row(
                children: [
                  for (var i = 0; i < headers.length && i < 6; i++)
                    SizedBox(
                      width: i < _widths.length ? _widths[i] : 120,
                      height: 40,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: FmSpace.s8,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            headers[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FmText.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            for (final row in rows)
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: palette.divider,
                      width: FmBorder.hairline,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < row.cells.length && i < 6; i++)
                      SizedBox(
                        width: i < _widths.length ? _widths[i] : 120,
                        height: 40,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: FmSpace.s8,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              row.cells[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FmText.caption.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorList extends StatefulWidget {
  const _ErrorList({required this.errors});

  final List<ImportRowError> errors;

  @override
  State<_ErrorList> createState() => _ErrorListState();
}

class _ErrorListState extends State<_ErrorList> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _expanded = !_expanded),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${widget.errors.length} 行无法解析，查看原因',
                    style: FmText.bodyS.copyWith(color: palette.textSecondary),
                  ),
                ),
                Icon(
                  _expanded
                      ? CupertinoIcons.chevron_up
                      : CupertinoIcons.chevron_down,
                  size: 14,
                  color: palette.textTertiary,
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 180),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final error in widget.errors)
                    SizedBox(
                      height: 40,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 56,
                            child: Text(
                              '第 ${error.lineNo} 行',
                              style: FmText.caption.copyWith(
                                color: palette.textTertiary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              error.message,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FmText.caption.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            error.code,
                            style: FmText.micro.copyWith(
                              color: palette.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _BatchRow extends StatelessWidget {
  const _BatchRow({
    required this.batch,
    required this.showDivider,
    required this.onTap,
  });

  final ImportBatch batch;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = FmTheme.paletteOf(context);
    final (color, label) = _status();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 72,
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
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    batch.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FmText.body.copyWith(color: palette.textPrimary),
                  ),
                  const SizedBox(height: FmSpace.s2),
                  Text(
                    '${formatBatchTime(batch.startedAt)} · 成功 ${batch.rowOk} · 跳过 ${batch.rowSkip} · 失败 ${batch.rowFail}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FmText.caption.copyWith(color: palette.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: FmSpace.s8),
            Container(
              height: 20,
              padding: const EdgeInsets.symmetric(horizontal: FmSpace.s4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(FmRadius.s),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: FmText.micro.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  (Color, String) _status() {
    switch (batch.status) {
      case 'success':
        return (FmColors.importSuccess, '成功');
      case 'unchanged':
        return (FmColors.textTertiary, '无新增');
      case 'partial':
        return (FmColors.importPartial, '部分成功');
      case 'failed':
        return (FmColors.importFail, '失败');
      case 'cancelled':
        return (FmColors.textTertiary, '已取消');
      default:
        return (FmColors.textTertiary, '进行中');
    }
  }
}

String _formatLabel(ImportFormat format) {
  switch (format) {
    case ImportFormat.csvStandard:
      return 'CSV（标准模板）';
    case ImportFormat.csvGeneric:
      return 'CSV（通用）';
    case ImportFormat.xlsx:
      return 'Excel（.xlsx）';
    case ImportFormat.ofx:
      return 'OFX';
    default:
      return '未知格式';
  }
}
