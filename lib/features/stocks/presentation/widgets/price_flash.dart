import 'package:flutter/material.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';

class PriceFlash extends StatefulWidget {
  const PriceFlash({super.key, required this.value, required this.child});

  final int value;
  final Widget child;

  static const duration = Duration(milliseconds: 600);

  @override
  State<PriceFlash> createState() => _PriceFlashState();
}

class _PriceFlashState extends State<PriceFlash>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: PriceFlash.duration,
    value: 1, 
  );

  Color _flashColor = AppColors.up;

  @override
  void didUpdateWidget(PriceFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == oldWidget.value) return;

    _flashColor = widget.value > oldWidget.value ? AppColors.up : AppColors.down;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (_, child) {
          final fade = Curves.easeOut.transform(_controller.value);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: _flashColor.withAlpha(((1 - fade) * 90).round()),
              borderRadius: BorderRadius.circular(6),
            ),
            child: child,
          );
        },
      ),
    );
  }
}
