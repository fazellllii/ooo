import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_project/controllers/home_admin_controller.dart';
import 'package:my_project/utils/resources/admin/admin_strings.dart';
import 'package:my_project/widgets/custom_app_bar.dart';
import 'package:my_project/widgets/activities/top_performer_item.dart';
import 'package:my_project/widgets/activities/deadline_card.dart';
import 'package:my_project/widgets/activities/activity_item.dart';

class ActivitesAdminView extends StatelessWidget {
  ActivitesAdminView({super.key});

  final HomeAdminController _controller = Get.find<HomeAdminController>();

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: const CustomAppBar(),
      body: Obx(() {
        if (_controller.isLoading.value && _controller.topPerformers.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF22C55E),
            ),
          );
        }

        return RefreshIndicator(
          color: const Color(0xFF22C55E),
          onRefresh: _controller.refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: size.width * 0.05,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopPerformers(),
                const SizedBox(height: 24),
                _buildUpcomingDeadlines(),
                const SizedBox(height: 24),
                _buildRecentActivities(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopPerformers() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSectionHeader(
            AdminStrings.topPerformers,
            Icons.emoji_events_outlined,
            const Color(0xFFF97316),
          ),
          if (_controller.topPerformers.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Aucun performer disponible',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ...List.generate(
              _controller.topPerformers.length,
              (index) {
                final performer = _controller.topPerformers[index];
                return TopPerformerItem(
                  rank: index + 1,
                  name: performer['name'] ?? 'N/A',
                  projectName: performer['projectName'] ?? '',
                  completionRate: (performer['completionRate'] ?? 0).toDouble(),
                );
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildUpcomingDeadlines() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.schedule,
                color: Color(0xFF3B82F6),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              AdminStrings.echeancesVenir,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_controller.upcomingDeadlines.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Center(
              child: Text(
                'Aucune échéance à venir',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ...List.generate(
            _controller.upcomingDeadlines.length,
            (index) {
              final deadline = _controller.upcomingDeadlines[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DeadlineCard(
                  daysRemaining: (deadline['daysRemaining'] ?? 0).toInt(),
                  projectName: deadline['projectName'] ?? 'N/A',
                  phase: deadline['phase'] ?? 'N/A',
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildRecentActivities() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSectionHeader(
            AdminStrings.activitesRecentes,
            Icons.update,
            const Color(0xFF8B5CF6),
          ),
          if (_controller.recentActivities.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Aucune activité récente',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ...List.generate(
              _controller.recentActivities.length,
              (index) {
                final activity = _controller.recentActivities[index];
                return ActivityItem(
                  type: activity['type'] ?? '',
                  description: activity['description'] ?? 'Activité',
                  projectName: activity['projectName'] ?? 'N/A',
                );
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
