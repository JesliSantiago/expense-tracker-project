import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class EntryTile extends StatelessWidget {
  final String name;
  final double projected;
  final double actual;
  final double difference;

  const EntryTile({super.key, required this.name, required this.projected, required this.actual, required this.difference});

  @override
  Widget build(BuildContext context) {
    final diffColor = difference >= 0 ? AppColors.accentGreen : AppColors.accentPink;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w500)),
        const SizedBox(height: 5),
        Row(children: [
          Text('₱${_fmt(projected)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
          const Spacer(),
          Text('₱${_fmt(actual)}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(width: 10),
          SizedBox(
            width: 70,
            child: Text(
              '${difference >= 0 ? '+' : ''}₱${_fmt(difference)}',
              textAlign: TextAlign.right,
              style: TextStyle(color: diffColor, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ]),
      ]),
    );
  }

  String _fmt(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}
