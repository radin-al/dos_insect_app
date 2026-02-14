import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/user/dashboard/data/impl/dashboard_impl.dart';
import 'package:ripeness_detection_app/app/features/user/dashboard/domain/entities/detection_stats.dart';
import 'package:ripeness_detection_app/app/features/user/dashboard/presentation/ui/detection_history_page.dart';

/// Dashboard screen showing detection analytics and statistics
///
/// Displays:
/// - Total detections count
/// - Most detected class
/// - Average confidence score
/// - Class distribution pie chart
/// - Detection timeline chart
/// - Recent detections list
class UserDashboardPage extends StatefulWidget {
  const UserDashboardPage({super.key});

  @override
  State<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends State<UserDashboardPage> {
  final _detectionService = DetectionService();
  DetectionStats? _stats;
  List<Detection> _recentDetections = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final stats = await _detectionService.getDetectionStats();
      final recent = await _detectionService.getRecentDetections();

      if (mounted) {
        setState(() {
          _stats = stats;
          _recentDetections = recent;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: ${e.toString()}'),
            backgroundColor: Colors.red.shade400,
          ),
        );
      }
    }
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassDistributionChart() {
    if (_stats == null || _stats!.classDistribution.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedEntries = _stats!.classDistribution.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topClasses = sortedEntries.take(5).toList();

    final colors = [
      Colors.blue.shade600,
      Colors.green.shade600,
      Colors.orange.shade600,
      Colors.purple.shade600,
      Colors.pink.shade600,
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        boxShadow: AppConstant.appShadow
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.pie_chart_outline, color: AppConstant.PRIMARY_COLOR, size: AppConstant.ICON_SIZE),
              const XGap(gap: AppConstant.GAP_SMALL),
              Text(
                'Classifications Overview',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold)
              ),
            ],
          ),
          const XGap(gap: AppConstant.EDGE_GAP),
          SizedBox(
            height: 200,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      sections: topClasses.asMap().entries.map((entry) {
                        final index = entry.key;
                        final data = entry.value;
                        final percentage = (data.value / _stats!.totalDetections) * 100;

                        return PieChartSectionData(
                          color: colors[index % colors.length],
                          value: data.value.toDouble(),
                          title: '${percentage.toStringAsFixed(0)}%',
                          radius: 50,
                          titleStyle: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppConstant.COLOR_WHITE, fontSize: 14)
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const XGap(gap: AppConstant.EDGE_GAP),
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: topClasses.asMap().entries.map((entry) {
                      final index = entry.key;
                      final data = entry.value;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: colors[index % colors.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                data.key,
                                style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 12, color: Theme.of(context).colorScheme.onPrimary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${data.value}',
                              style: Theme.of(context).textTheme.bodySmall
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineChart() {
    if (_stats == null || _stats!.detectionsPerDay.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedEntries = _stats!.detectionsPerDay.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final last7Days = sortedEntries.length > 7
        ? sortedEntries.sublist(sortedEntries.length - 7)
        : sortedEntries;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        boxShadow: AppConstant.appShadow
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline, color: AppConstant.PRIMARY_COLOR, size: AppConstant.ICON_SIZE),
              const SizedBox(width: 8),
              Text(
                'Activity (Last 7 Days)',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold)
              ),
            ],
          ),
          const XGap(gap: AppConstant.EDGE_GAP),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (last7Days.map((e) => e.value).reduce((a, b) => a > b ? a : b) + 2).toDouble(),
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= last7Days.length) return const Text('');
                        final date = DateTime.parse(last7Days[value.toInt()].key);
                        return Padding(
                          padding: const EdgeInsets.only(top: AppConstant.GAP_SMALL),
                          child: Text(
                            '${date.month}/${date.day}/${date.year}',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 9, color: AppConstant.DISABLED_COLOR)
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 9, color: AppConstant.DISABLED_COLOR)
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barGroups: last7Days.asMap().entries.map((entry) {
                  return BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: entry.value.value.toDouble(),
                        color: AppConstant.PRIMARY_COLOR,
                        width: 16,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentDetections() {
    if (_recentDetections.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(AppConstant.EDGE_GAP),
      padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, color: AppConstant.PRIMARY_COLOR, size: AppConstant.ICON_SIZE),
              const XGap(gap: AppConstant.EDGE_GAP),
              Text(
                'Recent Detections',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold)
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DetectionHistoryScreen(),
                    ),
                  );
                },
                child: Text(
                  'View All',
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.bold, decoration: TextDecoration.underline, decorationColor: Theme.of(context).colorScheme.onPrimary)
                ),
              ),
            ],
          ),
          const XGap(gap: AppConstant.EDGE_GAP),
          ...(_recentDetections.take(5).map((detection) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
              decoration: BoxDecoration(
                color: AppConstant.DISABLED_COLOR.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppConstant.DISABLED_COLOR.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: detection.imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              detection.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(Icons.image_outlined,
                                    color: Colors.blue.shade700);
                              },
                            ),
                          )
                        : Icon(Icons.image_outlined, color: Colors.blue.shade700),
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          detection.className,
                          style: Theme.of(context).textTheme.bodyMedium
                        ),
                        const XGap(),
                        Text(
                          _formatDateTime(detection.detectedAt),
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 12, color: AppConstant.DISABLED_COLOR)
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getConfidenceColor(detection.confidence).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${(detection.confidence * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _getConfidenceColor(detection.confidence),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList()),
        ],
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence > 0.8) return Colors.green;
    if (confidence > 0.6) return Colors.orange;
    return Colors.red;
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dashboard',
        ),
        centerTitle: true,
        // actions: [
        //   IconButton(
        //     icon: Icon(Icons.refresh, color: Colors.grey.shade900),
        //     onPressed: _loadData,
        //   ),
        // ],
      ),
      body: _isLoading
          ? Center(
              child: XLoadingIndicator()
            )
          : _stats == null || _stats!.totalDetections == 0
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.analytics_outlined,
                          size: 64, color: Theme.of(context).colorScheme.onPrimary),
                      const SizedBox(height: 16),
                      Text(
                        'No data yet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Start detecting images to see analytics',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  title: 'Total',
                                  value: '${_stats!.totalDetections}',
                                  icon: Icons.image_outlined,
                                  color: Colors.blue.shade600,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildStatCard(
                                  title: 'Avg Confidence',
                                  value: '${(_stats!.averageConfidence * 100).toStringAsFixed(0)}%',
                                  icon: Icons.check_circle_outline,
                                  color: Colors.green.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildStatCard(
                            title: 'Most Detected',
                            value: _stats!.mostDetectedClass,
                            icon: Icons.emoji_events_outlined,
                            color: Colors.orange.shade600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildClassDistributionChart(),
                        _buildTimelineChart(),
                        _buildRecentDetections(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
    );
  }
}
