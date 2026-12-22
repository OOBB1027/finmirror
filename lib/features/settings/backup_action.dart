import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../shared/widgets/fm_toast.dart';

/// 导出本地备份（JSON：账户 + 流水 + 设置），零网络。
Future<void> exportLocalBackup(BuildContext context, WidgetRef ref) async {
  final repository = ref.read(repositoryProvider);
  final accounts = await repository.accounts(includeArchived: true);
  final txns = await repository.allActiveTxns();
  final settings = await repository.settings();
  final now = DateTime.now();

  final payload = buildBackupPayload(
    accounts: accounts,
    txns: txns,
    settings: settings,
    exportedAt: now.millisecondsSinceEpoch,
  );

  final fileName =
      'finmirror-backup-${now.year}${_two(now.month)}${_two(now.day)}.json';
  final bytes = Uint8List.fromList(
    utf8.encode(const JsonEncoder.withIndent('  ').convert(payload)),
  );
  final saved = await FilePicker.saveFile(
    dialogTitle: '导出备份',
    fileName: fileName,
    bytes: bytes,
    mimeType: 'application/json',
  );
  if (saved == null || !context.mounted) return;
  FmToast.show(context, '备份已导出');
}

/// 备份载荷（纯函数，供端到端回读测试）。
Map<String, Object?> buildBackupPayload({
  required List<Account> accounts,
  required List<Txn> txns,
  required Map<String, String> settings,
  required int exportedAt,
}) {
  return <String, Object?>{
    'schema': 'finmirror.backup.v1',
    'exportedAt': exportedAt,
    'accounts': [
      for (final a in accounts)
        {
          'id': a.id,
          'name': a.name,
          'numberMasked': a.numberMasked,
          'numberHash': a.numberHash,
          'institution': a.institution,
          'type': a.type,
          'currency': a.currency,
          'balanceMinor': a.balanceMinor,
          'creditLimitMinor': a.creditLimitMinor,
          'availableMinor': a.availableMinor,
          'billDay': a.billDay,
          'repayDay': a.repayDay,
          'colorIndex': a.colorIndex,
          'sortOrder': a.sortOrder,
          'isArchived': a.isArchived,
          'createdAt': a.createdAt,
          'updatedAt': a.updatedAt,
        },
    ],
    'transactions': [
      for (final t in txns)
        {
          'id': t.id,
          'accountId': t.accountId,
          'occurredAt': t.occurredAt,
          'amountMinor': t.amountMinor,
          'currency': t.currency,
          'direction': t.direction,
          'type': t.type,
          'counterparty': t.counterparty,
          'counterpartyAcct': t.counterpartyAcct,
          'note': t.note,
          'categoryId': t.categoryId,
          'balanceAfterMinor': t.balanceAfterMinor,
          'source': t.source,
          'importBatchId': t.importBatchId,
          'fingerprint': t.fingerprint,
          'rawTime': t.rawTime,
          'createdAt': t.createdAt,
          'updatedAt': t.updatedAt,
        },
    ],
    'settings': settings,
  };
}

String _two(int value) => value.toString().padLeft(2, '0');
