import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_project/controllers/home_admin_controller.dart';
import 'package:my_project/controllers/data_marches_admin_controller.dart';
import 'package:my_project/controllers/navigation_menu_controller.dart';
import 'package:my_project/utils/resources/admin/admin_strings.dart';
import 'package:my_project/widgets/custom_app_bar.dart';
import 'package:my_project/widgets/dashboard/kpi_card.dart';
import 'package:my_project/widgets/dashboard/stat_card.dart';
import 'package:my_project/widgets/dashboard/budget_card.dart';
import 'package:my_project/widgets/dashboard/donut_chart_widget.dart';
import 'package:my_project/widgets/dashboard/circular_budget_progress.dart';

class HomeAdminView extends StatelessWidget {
  HomeAdminView({super.key});

  final HomeAdminController _controller = Get.put(HomeAdminController());
  final NavigationMenuController _navController = Get.find();

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: const CustomAppBar(),
      body: Obx(() {
        if (_controller.isLoading.value &&
            _controller.totalMarches.value == 0) {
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
                _buildSectionTitle(AdminStrings.kpiTitle),
                const SizedBox(height: 12),
                _buildKPISection(),
                const SizedBox(height: 24),
                _buildSectionTitle(AdminStrings.statsTitle),
                const SizedBox(height: 12),
                _buildStatsSection(),
                const SizedBox(height: 24),
                _buildSectionTitle(AdminStrings.budgetOverviewTitle),
                const SizedBox(height: 12),
                _buildBudgetSection(),
                const SizedBox(height: 24),
                _buildDonutChart(),
                const SizedBox(height: 24),
                _buildCircularBudgetProgress(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFF22C55E),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildKPISection() {
    return Row(
      children: [
        Expanded(
          child: KpiCard(
            icon: Icons.folder_copy_outlined,
            iconColor: const Color(0xFF3B82F6),
            backgroundColor: Colors.white,
            value: _controller.totalMarches.value.toString(),
            label: AdminStrings.marches,
            subtitle: '+0 ce mois',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: KpiCard(
            icon: Icons.account_balance_wallet_outlined,
            iconColor: Colors.white,
            backgroundColor: const Color(0xFF22C55E),
            value: _controller.formatBudget(_controller.totalBudget.value),
            label: 'BUDGET GLOBAL (DH)',
            subtitle:
                '${_controller.budgetUtilizationRate.value.toStringAsFixed(0)}% utilisé',
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    return GridView.count(
      crossAxisCount: 5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 6,
      mainAxisSpacing: 8,
      childAspectRatio: 0.65,
      children: [
        StatCard(
          icon: Icons.check_circle_outline,
          color: const Color(0xFF22C55E),
          count: _controller.completedMarches.value,
          label: AdminStrings.acheves,
          onTap: () => _navigateToMarchesWithFilter(2), // Achevé
        ),
        StatCard(
          icon: Icons.autorenew,
          color: const Color(0xFF3B82F6),
          count: _controller.ongoingMarches.value,
          label: AdminStrings.enCours,
          onTap: () => _navigateToMarchesWithFilter(1), // En Cours
        ),
        StatCard(
          icon: Icons.warning_amber_outlined,
          color: const Color(0xFFEAB308),
          count: _controller.atRiskMarches.value,
          label: AdminStrings.enRisque,
          onTap: () => _navigateToMarchesWithFilter(3), // En Risque
        ),
        StatCard(
          icon: Icons.schedule,
          color: const Color(0xFFEF4444),
          count: _controller.delayedMarches.value,
          label: AdminStrings.enRetard,
          onTap: () => _navigateToMarchesWithFilter(4), // En Retard
        ),
        StatCard(
          icon: Icons.block,
          color: const Color(0xFF94A3B8),
          count: _controller.nonLanceMarches.value,
          label: AdminStrings.nonLance,
          onTap: () => _navigateToMarchesWithFilter(5), // Non Lancé
        ),
      ],
    );
  }

  void _navigateToMarchesWithFilter(int filterIndex) {
    // Navigate to Marchés tab (index 1) and apply filter
    _navController.currentPageIndex = 1;

    // Apply the filter to the DataMarchesAdminController
    final dataController = Get.find<DataMarchesAdminController>();
    dataController.onFilterChanged(filterIndex);
  }

  Widget _buildBudgetSection() {
    return Row(
      children: [
        BudgetCard(
          icon: Icons.account_balance_wallet,
          color: const Color(0xFF3B82F6),
          value: _controller.formatBudget(_controller.allocatedBudget.value),
          label: AdminStrings.budgetAlloue,
        ),
        const SizedBox(width: 8),
        BudgetCard(
          icon: Icons.trending_down,
          color: const Color(0xFFEAB308),
          value: _controller.formatBudget(_controller.spentBudget.value),
          label: AdminStrings.montantDepense,
        ),
        const SizedBox(width: 8),
        BudgetCard(
          icon: Icons.savings_outlined,
          color: const Color(0xFF22C55E),
          value: _controller.formatBudget(_controller.remainingBudget.value),
          label: AdminStrings.resteConsommer,
        ),
      ],
    );
  }

  Widget _buildDonutChart() {
    return DonutChartWidget(
      data: _controller.chartData,
      title: AdminStrings.situationTitle,
    );
  }

  Widget _buildCircularBudgetProgress() {
    return CircularBudgetProgress(
      percentage: _controller.budgetUtilizationRate.value,
      budgetGlobal:
          '${_controller.formatBudget(_controller.allocatedBudget.value)} Dh',
      consomme: '${_controller.formatBudget(_controller.spentBudget.value)} Dh',
      reste:
          '${_controller.formatBudget(_controller.remainingBudget.value)} Dh',
    );
  }
}
