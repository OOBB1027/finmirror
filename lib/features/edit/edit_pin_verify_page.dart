import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'edit_pin_service.dart';

/// 数字口令键盘验证页（契约 §三.1：已设置口令→弹数字口令键盘；支持 4–6 位）。
/// 2027-01-01 演示库口令改为 4 位，提示同步放宽为「4–6 位数字口令」。
/// 补契约 §六·补.4 登记的非阻断偏差：原实现为对话框文本框，此处新增
/// 数字键盘页。注：契约写「复用 SecurityGate 的 PIN 键盘」，但
/// SecurityGate 本身用数字文本框、无键盘组件可复用——本组件为新建，
/// 仅风格（锁屏式口令点+数字键）对齐。页面本身不落库：校验走
/// [EditPinService.verify]（5 次锁定、加盐哈希，口径不变）。
/// 路由 `/edit-pin-verify`，pop 返回 bool（true=通过可进编辑）。
class EditPinVerifyPage extends ConsumerStatefulWidget {
  const EditPinVerifyPage({super.key});

  @override
  ConsumerState<EditPinVerifyPage> createState() => _EditPinVerifyPageState();
}

class _EditPinVerifyPageState extends ConsumerState<EditPinVerifyPage> {
  String _pin = '';
  String _error = '';
  bool _busy = false;

  void _tapDigit(String d) {
    if (_busy || _pin.length >= 6) return;
    setState(() {
      _pin += d;
      _error = '';
    });
  }

  void _backspace() {
    if (_busy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _verify() async {
    if (_busy) return;
    if (_pin.isEmpty) {
      setState(() => _error = '请输入编辑口令');
      return;
    }
    setState(() => _busy = true);
    final ok = await ref.read(editPinServiceProvider).verify(_pin);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _pin = '';
        // 文案与 r1 评审回归冻结一致（edit_pin_service_test）；
        // 锁定期内 svc.verify 同样返回 false，走同一提示。
        _error = '口令错误，请重试';
      });
    }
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
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('取消',
                      style: TextStyle(fontSize: 15, color: Color(0xFF666666))),
                ),
                const Expanded(
                  child: Text('验证编辑口令',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 64),
              ]),
            ),
            const SizedBox(height: 24),
            // 6 位口令点：已输入填实。
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 6; i++) ...[
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _pin.length
                          ? const Color(0xFF333333)
                          : Colors.transparent,
                      border: Border.all(color: const Color(0xFFBFBFBF)),
                    ),
                  ),
                  if (i < 5) const SizedBox(width: 14),
                ],
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 20,
              child: _error.isEmpty
                  ? const Text('请输入 4–6 位数字口令',
                      style: TextStyle(fontSize: 13, color: Color(0xFF999999)))
                  : Text(_error,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFFE64545))),
            ),
            const Spacer(),
            Column(
              children: [
                _keyRow(['1', '2', '3']),
                _keyRow(['4', '5', '6']),
                _keyRow(['7', '8', '9']),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _key('⌫', onTap: _backspace),
                    const SizedBox(width: 18),
                    _key('0', onTap: () => _tapDigit('0')),
                    const SizedBox(width: 18),
                    _key('验证', onTap: _verify, emphasized: true),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _keyRow(List<String> digits) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (i, d) in digits.indexed) ...[
              _key(d, onTap: () => _tapDigit(d)),
              if (i < digits.length - 1) const SizedBox(width: 18),
            ],
          ],
        ),
      );

  Widget _key(String label, {required VoidCallback onTap, bool emphasized = false}) =>
      Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: emphasized ? const Color(0xFFEC652B) : Colors.white,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 24,
                color: emphasized ? Colors.white : const Color(0xFF333333),
              ),
            ),
          ),
        ),
      );
}
