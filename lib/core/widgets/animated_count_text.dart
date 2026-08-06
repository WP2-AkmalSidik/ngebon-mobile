import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AnimatedCountText extends StatelessWidget {
  final double value;
  final TextStyle style;

  const AnimatedCountText({
    super.key,
    required this.value,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return TweenAnimationBuilder<double>(
      key: ValueKey(value),
      tween: Tween<double>(begin: 0.0, end: value),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) {
        return Text(
          currencyFormatter.format(animatedValue),
          style: style,
        );
      },
    );
  }
}
