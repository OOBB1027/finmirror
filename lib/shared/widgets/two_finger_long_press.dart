import 'dart:async';

import 'package:flutter/widgets.dart';

/// 双指长按手势（可选同时处理单击）。
///
/// 2026-12-22 李赛定：金额编辑入口从「单指长按」改为「双指长按」，
/// 避免滑动列表/误触时长按误入口令门禁（契约 SCENARIOS-SPEC §六·补.5）。
///
/// 实现要点：
/// - [Listener] 用原始指针事件跟踪多指：两指同时按下并保持 [duration]
///   （默认 500ms）→ 触发 [onTwoFingerLongPress]；任一指移动超过 [moveSlop]
///   或提前抬起 → 取消；触发后本次抬起不再触发单击。
/// - 内部保留 [GestureDetector] 轻触识别器：ListView 等 Scrollable 在没有
///   其它手势识别器竞争时会立刻赢下手势竞技场并开始 DragScrollActivity，
///   此时视口 IgnorePointer 生效，第二根手指根本打不到列表子项（双指永远
///   凑不齐）。有轻触识别器在竞技场里，滚动要等它拒绝后才开始，第二根
///   手指才能命中同一行。
/// - 单指按住超过 [duration] 再抬起也不触发单击（与长按语义一致）。
class TwoFingerLongPress extends StatefulWidget {
  const TwoFingerLongPress({
    super.key,
    required this.child,
    required this.onTwoFingerLongPress,
    this.onTap,
    this.duration = const Duration(milliseconds: 500),
    this.moveSlop = 18,
  });

  final Widget child;
  final VoidCallback onTwoFingerLongPress;
  final VoidCallback? onTap;
  final Duration duration;
  final double moveSlop;

  @override
  State<TwoFingerLongPress> createState() => _TwoFingerLongPressState();
}

class _TwoFingerLongPressState extends State<TwoFingerLongPress> {
  final Map<int, Offset> _positions = {};
  Timer? _twoFingerTimer;
  Timer? _singleHoldTimer;
  bool _triggered = false;
  bool _singleHeld = false;
  bool _suppressTap = false;

  @override
  void dispose() {
    _twoFingerTimer?.cancel();
    _singleHoldTimer?.cancel();
    super.dispose();
  }

  void _cancelTwoFingerTimer() {
    _twoFingerTimer?.cancel();
    _twoFingerTimer = null;
  }

  void _cancelSingleHoldTimer() {
    _singleHoldTimer?.cancel();
    _singleHoldTimer = null;
  }

  void _onDown(PointerDownEvent e) {
    if (_positions.isEmpty) {
      // 新的一轮手势开始：清掉上一轮遗留的状态。
      _triggered = false;
      _singleHeld = false;
      _suppressTap = false;
    }
    _positions[e.pointer] = e.localPosition;
    if (_positions.length == 1) {
      _cancelSingleHoldTimer();
      _singleHoldTimer = Timer(widget.duration, () {
        _singleHeld = true;
      });
      return;
    }
    _cancelSingleHoldTimer();
    if (_triggered) return;
    if (_positions.length == 2) {
      _cancelTwoFingerTimer();
      _twoFingerTimer = Timer(widget.duration, _fire);
    } else if (_positions.length > 2) {
      _cancelTwoFingerTimer();
    }
  }

  void _onMove(PointerMoveEvent e) {
    final start = _positions[e.pointer];
    if (start == null) return;
    if ((e.localPosition - start).distance > widget.moveSlop) {
      _cancelTwoFingerTimer();
      _cancelSingleHoldTimer();
    }
  }

  void _finishPointer(int pointer) {
    final wasSingle = _positions.length == 1;
    _positions.remove(pointer);
    _cancelTwoFingerTimer();
    _cancelSingleHoldTimer();
    if (_positions.isEmpty) {
      // 单指按住超过阈值后抬起：不触发单击（等同长按，不是点按）。
      if (wasSingle && _singleHeld) _suppressTap = true;
      _triggered = false;
      _singleHeld = false;
    }
  }

  void _onUp(PointerUpEvent e) => _finishPointer(e.pointer);

  void _onCancel(PointerCancelEvent e) => _finishPointer(e.pointer);

  void _fire() {
    if (_triggered || _positions.length != 2) return;
    _triggered = true;
    _suppressTap = true;
    widget.onTwoFingerLongPress();
  }

  void _handleTap() {
    if (_suppressTap) return;
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: _onCancel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        child: widget.child,
      ),
    );
  }
}
