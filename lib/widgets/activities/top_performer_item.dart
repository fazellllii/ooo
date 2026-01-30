import 'package:flutter/material.dart';

class TopPerformerItem extends StatelessWidget {
  final int rank;
  final String name;
  final String projectName;
  final double completionRate;

  const TopPerformerItem({
    super.key,
    required this.rank,
    required this.name,
    required this.projectName,
    required this.completionRate,
  });

  Color get _rankColor {
    switch (rank) {
      case 1:
        return const Color(0xFFEF4444); // Red
      case 2:
        return const Color(0xFF3B82F6); // Blue
      case 3:
        return const Color(0xFF22C55E); // Green
      case 4:
        return const Color(0xFFEAB308); // Yellow
      default:
        return const Color(0xFF94A3B8); // Gray
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: _rankColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                rank.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  projectName,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${completionRate.toInt()}%',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _rankColor,
            ),
          ),
        ],
      ),
    );
  }
}
