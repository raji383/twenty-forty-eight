import 'package:flutter/material.dart';

class TileWidget extends StatelessWidget {
  final int value;

  const TileWidget({super.key, required this.value});

  Color _getColor() {
    switch (value) {
      case 2:
        return Colors.grey.shade300;
      case 4:
        return Colors.grey.shade400;
      case 8:
        return Colors.orange.shade300;
      case 16:
        return Colors.orange.shade400;
      case 32:
        return Colors.orange.shade600;
      case 64:
        return Colors.orange.shade700;
      case 128:
        return Colors.yellow.shade600;
      case 256:
        return Colors.yellow.shade700;
      case 512:
        return Colors.green.shade400;
      case 1024:
        return Colors.green.shade600;
      case 2048:
        return Colors.green.shade800;
      default:
        return Colors.grey.shade200;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (value == 0) {
      return Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _getColor(),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          '$value',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
