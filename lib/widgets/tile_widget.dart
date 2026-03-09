import 'package:flutter/material.dart';
import '../constants/colors.dart';

class TileWidget extends StatelessWidget {
  final int value;
  final double size;

  const TileWidget({super.key, required this.value, required this.size});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.getTileColor(value),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            value == 0 ? '' : value.toString(),
            key: ValueKey<int>(value),
            style: TextStyle(
              color: AppColors.getTextColor(value),
              fontSize: value > 512 ? 24 : 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
