import 'sha256.dart';
import 'text_norm.dart';

/// 交易指纹（data-model.md §4.3）：
/// sha256(account_id | occurred_at_minute | amount_minor | counterparty_norm | note_norm)
String buildFingerprint({
  required String accountKey,
  required int occurredAtMs,
  required int amountMinor,
  String? counterparty,
  String? note,
}) {
  final minute = occurredAtMs ~/ 60000;
  final payload = [
    accountKey,
    minute.toString(),
    amountMinor.toString(),
    normalizeForFingerprint(counterparty),
    normalizeForFingerprint(note),
  ].join('|');
  return sha256Hex(payload);
}
