import 'dart:convert';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:my_project/services/api_service/api_endpoints.dart';

class HomeAdminController extends GetxController {
  // Loading state
  RxBool isLoading = false.obs;
  RxBool hasError = false.obs;

  // Project Metrics
  RxInt totalMarches = 0.obs;
  RxInt ongoingMarches = 0.obs;
  RxInt completedMarches = 0.obs;
  RxInt delayedMarches = 0.obs;
  RxInt atRiskMarches = 0.obs;
  RxInt nonLanceMarches = 0.obs;

  // Budget Metrics
  RxDouble totalBudget = 0.0.obs;
  RxDouble allocatedBudget = 0.0.obs;
  RxDouble spentBudget = 0.0.obs;
  RxDouble remainingBudget = 0.0.obs;
  RxDouble budgetUtilizationRate = 0.0.obs;

  // Top Performers
  RxList<Map<String, dynamic>> topPerformers = <Map<String, dynamic>>[].obs;

  // Upcoming Deadlines
  RxList<Map<String, dynamic>> upcomingDeadlines = <Map<String, dynamic>>[].obs;

  // Recent Activities
  RxList<Map<String, dynamic>> recentActivities = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  /// Fetch all dashboard data from a single API call
  Future<void> fetchDashboardData() async {
    if (isLoading.value) return;

    isLoading.value = true;
    hasError.value = false;

    try {
      final url = ApiEndpoints.getDashboardGlobalStats;
      log('Fetching dashboard stats: $url', name: 'HomeAdminController');

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _parseProjectMetrics(data['projectMetrics']);
        _parseBudgetMetrics(data['budgetMetrics']);
        _parseTimelineMetrics(data['timelineMetrics']);
        _parseTopPerformers(data['topPerformers']);
        _parseRecentActivities(data['recentActivities']);
      } else {
        log('Error fetching dashboard: ${response.statusCode}',
            name: 'HomeAdminController');
        hasError.value = true;
      }
    } catch (e) {
      log('Exception fetching dashboard: $e', name: 'HomeAdminController');
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void _parseProjectMetrics(Map<String, dynamic>? metrics) {
    if (metrics == null) return;

    totalMarches.value = metrics['totalMarches'] ?? 0;
    ongoingMarches.value = metrics['ongoingMarches'] ?? 0;
    completedMarches.value = metrics['completedMarches'] ?? 0;
    delayedMarches.value = metrics['delayedMarches'] ?? 0;
    atRiskMarches.value = metrics['atRiskMarches'] ?? 0;
    nonLanceMarches.value = metrics['cancelledMarches'] ?? 0; // NON_LANCE
  }

  void _parseBudgetMetrics(Map<String, dynamic>? metrics) {
    if (metrics == null) return;

    totalBudget.value = (metrics['totalBudget'] ?? 0).toDouble();
    allocatedBudget.value = (metrics['allocatedBudget'] ?? 0).toDouble();
    spentBudget.value = (metrics['spentBudget'] ?? 0).toDouble();
    remainingBudget.value = (metrics['remainingBudget'] ?? 0).toDouble();
    budgetUtilizationRate.value =
        (metrics['budgetUtilizationRate'] ?? 0).toDouble();
  }

  void _parseTimelineMetrics(Map<String, dynamic>? metrics) {
    if (metrics == null) return;

    final deadlines = metrics['upcomingDeadlines'];
    if (deadlines is List) {
      upcomingDeadlines.value =
          deadlines.map((e) => Map<String, dynamic>.from(e)).toList();
    }
  }

  void _parseTopPerformers(List<dynamic>? performers) {
    if (performers == null) return;

    topPerformers.value =
        performers.map((e) => Map<String, dynamic>.from(e)).take(5).toList();
  }

  void _parseRecentActivities(List<dynamic>? activities) {
    if (activities == null) return;

    recentActivities.value =
        activities.map((e) => Map<String, dynamic>.from(e)).take(5).toList();
  }

  /// Format budget value for display (e.g., 70.0 M DH)
  String formatBudget(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)} M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)} K';
    }
    return '${value.toStringAsFixed(0)} DH';
  }

  /// Get chart data for pie/donut chart
  Map<String, int> get chartData => {
        'En Cours': ongoingMarches.value,
        'Achevés': completedMarches.value,
        'En Retard': delayedMarches.value,
        'À Risque': atRiskMarches.value,
        'Non Lancé': nonLanceMarches.value,
      };

  /// Refresh dashboard
  Future<void> refresh() async {
    await fetchDashboardData();
  }
}
