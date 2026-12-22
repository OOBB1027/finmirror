import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'edit_pin_service.dart';

/// 设置「编辑金额口令」页。金额编辑门禁在无口令时跳到这里。
/// 输入两次 6 位数字口令 → 保存到 editPinService。
class EditPinSetupPage extends ConsumerStatefulWidget {
  const EditPinSetupPage({super.key});

  @override
  ConsumerState<EditPinSetupPage> createState() => _EditPinSetupPageState();
}

class _EditPinSetupPageState extends ConsumerState<EditPinSetupPage> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  String _error = '';
  bool _busy = false;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final a = _pin.text.trim(), b = _confirm.text.trim();
    if (a.length < 4 || a.length > 6 || b != a) {
      setState(() => _error = '请输入 4–6 位数字，两次一致');
      return;
    }
    setState(() => _busy = true);
    await ref.read(editPinServiceProvider).setPin(a);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('编辑口令已设置')));
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 44,
              child: Row(children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Expanded(
                  child: Text('设置编辑口令',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 48),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('凡改动账单金额都需先验证此口令。',
                      style: TextStyle(fontSize: 14, color: Color(0xFF999999))),
                  const SizedBox(height: 16),
                  CupertinoTextField(
                    controller: _pin,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    obscureText: true,
                    placeholder: '新口令（4–6 位数字）',
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  const SizedBox(height: 12),
                  CupertinoTextField(
                    controller: _confirm,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    obscureText: true,
                    placeholder: '确认新口令',
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                  if (_error.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(_error,
                        style: const TextStyle(color: Color(0xFFE64545))),
                  ],
                  const SizedBox(height: 20),
                  CupertinoButton.filled(
                    onPressed: _busy ? null : _save,
                    child: Text(_busy ? '保存中…' : '保存'),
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
