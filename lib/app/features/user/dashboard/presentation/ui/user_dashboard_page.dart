import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:dos_insect_app/app/components/gap/custom_gap_widget.dart';
import 'package:dos_insect_app/app/components/loading/loading_indicator.dart';
import 'package:dos_insect_app/app/config/constant.dart';
import 'package:dos_insect_app/app/features/user/dashboard/data/impl/dashboard_impl.dart';
import 'package:dos_insect_app/app/features/user/dashboard/domain/entities/detection_stats.dart';
import 'package:dos_insect_app/app/features/user/dashboard/presentation/ui/detection_history_page.dart';
import 'package:dos_insect_app/app/features/user/setting/presentation/bloc/user_account_bloc.dart';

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

  final RefreshController _refreshController = RefreshController();

  @override
  void initState() {
    super.initState();
    context.read<UserAccountBloc>().add(AccountInitial());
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
    required Color accentColor,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: AppConstant.appShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const Spacer(),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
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

    // Show ALL classes – no artificial cutoff
    final allClasses = sortedEntries;

    // Theme-aware colors – softer, consistent palette
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final baseColor = colorScheme.primary;

    // Generate colors dynamically based on number of classes
    final colors = List.generate(
      allClasses.length,
      (index) => HSLColor.fromColor(baseColor)
          .withLightness(0.45 + (index * 0.08).clamp(0.0, 0.35))
          .withSaturation(0.65 - (index * 0.04).clamp(0.0, 0.4))
          .toColor(),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstant.EDGE_GAP),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.secondary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withOpacity(0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              theme.brightness == Brightness.dark ? 0.14 : 0.06,
            ),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.pie_chart_rounded,
                color: colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Class Distribution',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
              ),
              const Spacer(),
              Text(
                '${_stats!.totalDetections} total',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const XGap(gap: AppConstant.EDGE_GAP),

          Center(
            child: SizedBox(
              height: 240,
              width: 240,
              child: PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(enabled: true),
                  sectionsSpace: 1.2,
                  centerSpaceRadius: 65,
                  sections: allClasses.asMap().entries.map((entry) {
                    final index = entry.key;
                    final data = entry.value;
                    final percentage =
                        (data.value / _stats!.totalDetections) * 100;

                    return PieChartSectionData(
                      color: colors[index % colors.length],
                      value: data.value.toDouble(),
                      radius: 52,
                      title: percentage > 6
                          ? '${percentage.toStringAsFixed(0)}%'
                          : '',
                      titleStyle: theme.textTheme.bodySmall?.copyWith(
                        color: AppConstant.COLOR_WHITE,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          const XGap(gap: AppConstant.EDGE_GAP),

          Text(
            'All Classes',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const XGap(gap: AppConstant.GAP_SMALL),

          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 180),
            child: SingleChildScrollView(
              child: Column(
                children: allClasses.asMap().entries.map((entry) {
                  final index = entry.key;
                  final data = entry.value;
                  final percentage =
                      (data.value / _stats!.totalDetections) * 100;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: colors[index % colors.length],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const XGap(),
                        Expanded(
                          child: Text(
                            data.key,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const XGap(),
                        Text(
                          '${data.value} (${percentage.toStringAsFixed(1)}%)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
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
      padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        boxShadow: AppConstant.appShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.timeline,
                color: AppConstant.PRIMARY_COLOR,
                size: AppConstant.ICON_SIZE,
              ),
              const SizedBox(width: 8),
              Text(
                'Detection Activity (Last 7 Days)',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const XGap(gap: AppConstant.EDGE_GAP),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY:
                    (last7Days
                                .map((e) => e.value)
                                .reduce((a, b) => a > b ? a : b) +
                            2)
                        .toDouble(),
                barTouchData: BarTouchData(
                  enabled: true,
                  handleBuiltInTouches: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBorder: BorderSide(
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    getTooltipColor: (group) =>
                        Theme.of(context).colorScheme.surface,
                    tooltipPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    tooltipMargin: 16,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final dateStr = last7Days[groupIndex].key;
                      final date = DateTime.parse(dateStr);
                      final day = '${date.day}'.padLeft(2, '0');
                      final month = '${date.month}'.padLeft(2, '0');
                      final year = '${date.year}'.padLeft(2, '0');

                      return BarTooltipItem(
                        '$day/$month/$year\n${rod.toY.toInt()} detections',
                        Theme.of(
                          context,
                        ).textTheme.bodySmall!.copyWith(fontSize: 10),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= last7Days.length) {
                          return const Text('');
                        }
                        final date = DateTime.parse(
                          last7Days[value.toInt()].key,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(
                            top: AppConstant.GAP_SMALL,
                          ),
                          child: Text(
                            '${date.month}/${date.day}/${date.year}',
                            style: Theme.of(context).textTheme.bodySmall!
                                .copyWith(
                                  fontSize: 9,
                                  color: AppConstant.DISABLED_COLOR,
                                ),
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
                          style: Theme.of(context).textTheme.bodySmall!
                              .copyWith(
                                fontSize: 9,
                                color: AppConstant.DISABLED_COLOR,
                              ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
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
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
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
      margin: const EdgeInsets.symmetric(horizontal: AppConstant.EDGE_GAP),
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
              Icon(
                Icons.history,
                color: AppConstant.PRIMARY_COLOR,
                size: AppConstant.ICON_SIZE,
              ),
              const XGap(gap: AppConstant.EDGE_GAP),
              Text(
                'Recent Detections',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.bold),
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
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                    decorationColor: AppConstant.PRIMARY_COLOR,
                    color: AppConstant.PRIMARY_COLOR,
                  ),
                ),
              ),
            ],
          ),
          const XGap(gap: AppConstant.EDGE_GAP),
          ...(_recentDetections.take(5).map((detection) {
            return Container(
              margin: const EdgeInsets.only(bottom: AppConstant.EDGE_GAP),
              padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
                border: Border.all(
                  color: AppConstant.DISABLED_COLOR.withOpacity(0.2),
                ),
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
                                return Icon(
                                  Icons.image_outlined,
                                  color: Colors.blue.shade700,
                                );
                              },
                            ),
                          )
                        : Icon(
                            Icons.image_outlined,
                            color: Colors.blue.shade700,
                          ),
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          detection.className,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const XGap(),
                        Text(
                          _formatDateTime(detection.detectedAt),
                          style: Theme.of(context).textTheme.bodySmall!
                              .copyWith(
                                fontSize: 12,
                                color: AppConstant.DISABLED_COLOR,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getConfidenceColor(
                        detection.confidence,
                      ).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
                    ),
                    child: Text(
                      '${(detection.confidence * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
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
        title: BlocConsumer<UserAccountBloc, UserAccountState>(
          listener: (context, state) {},
          builder: (context, state) {
            if (state is AccountLoadedState) {
              return RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Welcome back, ',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: state.user.name,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }
            return Text(
              'Dashboard',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
            );
          },
        ),
        centerTitle: false,
      ),
      body: _isLoading
          ? Center(child: XLoadingIndicator())
          : _stats == null || _stats!.totalDetections == 0
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.analytics_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  Text(
                    'No data yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  const XGap(gap: AppConstant.GAP_SMALL),
                  Text(
                    'Start detecting images to see analytics',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          : SmartRefresher(
              controller: _refreshController,
              onRefresh: _loadData,
              header: ClassicHeader(
                textStyle: Theme.of(context).textTheme.bodySmall!,
                refreshingIcon: CupertinoActivityIndicator(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                refreshStyle: RefreshStyle.Follow,
                refreshingText: '',
                releaseText: '',
                completeText: '',
                failedText: '',
                idleText: '',
                completeIcon: null,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const XGap(gap: AppConstant.GAP_SMALL),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstant.EDGE_GAP,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              title: 'Detected Total',
                              value: '${_stats!.totalDetections}',
                              icon: Icons.image_outlined,
                              accentColor: AppConstant.PRIMARY_COLOR,
                            ),
                          ),
                          const XGap(gap: AppConstant.GAP_SMALL),
                          Expanded(
                            child: _buildStatCard(
                              title: 'Avg Confidence',
                              value:
                                  '${(_stats!.averageConfidence * 100).toStringAsFixed(0)}%',
                              icon: Icons.check_circle_outline,
                              accentColor: AppConstant.PRIMARY_COLOR,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const XGap(gap: AppConstant.GAP_SMALL),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstant.EDGE_GAP,
                      ),
                      child: _buildStatCard(
                        title: 'Most Detected',
                        value: _stats!.mostDetectedClass,
                        icon: Icons.emoji_events_outlined,
                        accentColor: AppConstant.PRIMARY_COLOR,
                      ),
                    ),
                    const XGap(gap: AppConstant.GAP_SMALL),
                    _buildClassDistributionChart(),
                    _buildTimelineChart(),
                    _buildRecentDetections(),
                    const XGap(gap: AppConstant.GAP_SMALL),
                  ],
                ),
              ),
            ),
    );
  }
}
