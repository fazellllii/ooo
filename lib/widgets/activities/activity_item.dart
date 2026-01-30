import 'package:flutter/material.dart';

class ActivityItem extends StatelessWidget {
  final String type;
  final String description;
  final String projectName;
  final VoidCallback? onTap;

  const ActivityItem({
    super.key,
    required this.type,
    required this.description,
    required this.projectName,
    this.onTap,
  });

  IconData get _activityIcon {
    switch (type) {
      case 'PHASE_CHANGED':
        return Icons.swap_horiz;
      case 'STATUS_CHANGED':
        return Icons.check_circle_outline;
      case 'BUDGET_UPDATED':
        return Icons.attach_money;
      case 'DOCUMENT_ADDED':
        return Icons.description_outlined;
      default:
        return Icons.arrow_forward;
    }
  }

  Color get _iconColor {
    switch (type) {
      case 'PHASE_CHANGED':
        return const Color(0xFF3B82F6);
      case 'STATUS_CHANGED':
        return const Color(0xFF22C55E);
      case 'BUDGET_UPDATED':
        return const Color(0xFFF97316);
      case 'DOCUMENT_ADDED':
        return const Color(0xFF8B5CF6);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade200),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _activityIcon,
                color: _iconColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _iconColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    projectName,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
