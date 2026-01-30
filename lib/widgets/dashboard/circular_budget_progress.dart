import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class CircularBudgetProgress extends StatelessWidget {
  final double percentage;
  final String budgetGlobal;
  final String consomme;
  final String reste;

  const CircularBudgetProgress({
    super.key,
    required this.percentage,
    required this.budgetGlobal,
    required this.consomme,
    required this.reste,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF97316).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: Color(0xFFF97316),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'BUDGET',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              // Budget values
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _buildBudgetValue(
                        budgetGlobal, 'Budget global', const Color(0xFF3B82F6)),
                    const SizedBox(height: 12),
                    _buildBudgetValue(
                        consomme, 'Consommé', const Color(0xFF22C55E)),
                    const SizedBox(height: 12),
                    _buildBudgetValue(reste, 'Reste', const Color(0xFFF97316)),
                  ],
                ),
              ),
              // Circular progress
              Expanded(
                flex: 1,
                child: SizedBox(
                  height: 100,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          startDegreeOffset: -90,
                          sectionsSpace: 0,
                          centerSpaceRadius: 35,
                          sections: [
                            PieChartSectionData(
                              value: percentage,
                              color: const Color(0xFFEF4444),
                              radius: 10,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: 100 - percentage,
                              color: const Color(0xFF22C55E),
                              radius: 10,
                              showTitle: false,
                            ),
                          ],
                        ),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeInOutCubic,
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${percentage.toStringAsFixed(0)} %',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Consommé', const Color(0xFFEF4444)),
              const SizedBox(width: 20),
              _buildLegendItem('Reste', const Color(0xFF22C55E)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetValue(String value, String label, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 30,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
}
