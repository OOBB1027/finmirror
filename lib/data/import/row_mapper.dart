import '../../core/datetime_parse.dart';
import '../../core/money.dart';
import '../../core/text_norm.dart';
import '../models/import_models.dart';

/// 原始行 → 业务交易：金额/时间/方向归一，逐行校验。
/// 依据 data-model.md §6 映射表与 layout-import.md §3.4 异常码。
class RowMapper {
  const RowMapper();

  ParsedTransaction? map(
    RawRow row,
    FieldMapping mapping, {
    required List<ImportRowError> errorsOut,
  }) {
    String cell(SystemField f) {
      final idx = mapping.indexOf(f);
      if (idx == null || idx < 0 || idx >= row.cells.length) return '';
      return row.cells[idx].trim();
    }

    final rawTime = cell(SystemField.occurredAt);
    if (rawTime.isEmpty) {
      errorsOut.add(
        ImportRowError(
          lineNo: row.lineNo,
          code: ImportErrorCode.missingDate,
        ),
      );
      return null;
    }
    final occurredAtMs = parseOccurredAtMs(rawTime);
    if (occurredAtMs == null) {
      errorsOut.add(
        ImportRowError(
          lineNo: row.lineNo,
          code: ImportErrorCode.badTime,
          detail: redactDetail('交易时间无法识别：$rawTime'),
        ),
      );
      return null;
    }

    final rawAmount = cell(SystemField.amount);
    final parsedAmount = parseAmountToMinor(rawAmount);
    if (rawAmount.isEmpty || parsedAmount == null) {
      errorsOut.add(
        ImportRowError(
          lineNo: row.lineNo,
          code: ImportErrorCode.badAmount,
          detail: rawAmount.isEmpty
              ? '金额为空'
              : redactDetail('金额格式无法识别：$rawAmount'),
        ),
      );
      return null;
    }

    final direction = parseDirection(
          cell(SystemField.direction),
          amountMinor: parsedAmount,
        ) ??
        inferDirection(parsedAmount);
    final signedAmount = applyDirectionSign(parsedAmount, direction);

    final rawAccountNumber = cell(SystemField.accountNumber);
    final accountName = cell(SystemField.accountName);
    final currency = cell(SystemField.currency).isEmpty
        ? 'CNY'
        : cell(SystemField.currency).toUpperCase();

    final balanceRaw = cell(SystemField.balanceAfter);
    final balanceAfter = balanceRaw.isEmpty
        ? null
        : parseAmountToMinor(balanceRaw);

    return ParsedTransaction(
      lineNo: row.lineNo,
      occurredAtMs: occurredAtMs,
      rawTime: rawTime,
      amountMinor: signedAmount,
      direction: direction,
      type: cell(SystemField.type),
      counterparty: cell(SystemField.counterparty),
      counterpartyAccount: maskCardNumber(cell(SystemField.counterpartyAccount)),
      note: truncateNote(cell(SystemField.note)),
      categoryName: cell(SystemField.category),
      currency: currency,
      accountName: accountName,
      accountNumberMasked: maskCardNumber(rawAccountNumber),
      accountNumberRaw: rawAccountNumber,
      balanceAfterMinor: balanceAfter,
    );
  }

  /// 批量映射 + 文件内去重（同指纹只保留首条，其余记 DUP_IN_FILE）。
  MappedResult mapAll(
    List<RawRow> rows,
    FieldMapping mapping, {
    required String Function(ParsedTransaction) fingerprintOf,
    void Function(int read, int ok, int failed, int skipped)? onProgress,
  }) {
    final errors = <ImportRowError>[];
    final transactions = <ParsedTransaction>[];
    final seen = <String>{};
    final duplicates = <int>[];

    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      final txn = map(row, mapping, errorsOut: errors);
      if (txn == null) {
        if (onProgress != null && (i + 1) % 500 == 0) {
          onProgress(i + 1, transactions.length, errors.length, duplicates.length);
        }
        continue;
      }
      final fp = fingerprintOf(txn);
      if (!seen.add(fp)) {
        duplicates.add(row.lineNo);
      } else {
        transactions.add(txn);
      }
      if (onProgress != null && (i + 1) % 500 == 0) {
        onProgress(i + 1, transactions.length, errors.length, duplicates.length);
      }
    }
    return MappedResult(
      transactions: transactions,
      errors: errors,
      duplicatesInFile: duplicates,
    );
  }
}
