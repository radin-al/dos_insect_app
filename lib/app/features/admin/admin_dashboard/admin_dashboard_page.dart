// ignore_for_file: deprecated_member_use, unused_element
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:async';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int totalUsers = 0;
  int totalPosts = 0;
  int totalComments = 0;
  int totalLikes = 0;
  List<PostAnalytics> recentPosts = [];
  Map<String, int> postsPerMonth = {};
  bool isLoading = true;

  StreamSubscription<QuerySnapshot>? _usersSubscription;
  StreamSubscription<QuerySnapshot>? _booksSubscription;
  final Map<String, StreamSubscription<QuerySnapshot>> _commentsSubscriptions =
      {};

  @override
  void initState() {
    super.initState();
    _setupRealtimeListeners();
  }

  @override
  void dispose() {
    _usersSubscription?.cancel();
    _booksSubscription?.cancel();
    for (var subscription in _commentsSubscriptions.values) {
      subscription.cancel();
    }
    _commentsSubscriptions.clear();
    super.dispose();
  }

  void _setupRealtimeListeners() {
    setState(() => isLoading = true);

    _usersSubscription = _firestore
        .collection('users')
        .where('role', isEqualTo: 'user')
        .snapshots()
        .listen(
          (usersSnapshot) {
            setState(() {
              totalUsers = usersSnapshot.docs.length;
            });
          },
          onError: (error) {
            debugPrint('Error listening to users: $error');
          },
        );

    _booksSubscription = _firestore
        .collection('books')
        .snapshots()
        .listen(
          (postsSnapshot) async {
            setState(() {
              totalPosts = postsSnapshot.docs.length;
            });

            for (var subscription in _commentsSubscriptions.values) {
              subscription.cancel();
            }
            _commentsSubscriptions.clear();

            int likesCount = 0;
            int commentsCount = 0;
            List<PostAnalytics> postsList = [];
            Map<String, int> monthlyPosts = {};

            for (var postDoc in postsSnapshot.docs) {
              final data = postDoc.data();

              if (data['likes'] != null && data['likes'] is List) {
                likesCount += (data['likes'] as List).length;
              }

              final postId = postDoc.id;
              _commentsSubscriptions[postId] = postDoc.reference
                  .collection('comments')
                  .snapshots()
                  .listen((commentsSnapshot) {
                    _updateCommentsCount();
                  });

              // Get initial comments count
              final commentsSnapshot = await postDoc.reference
                  .collection('comments')
                  .get();
              final postCommentsCount = commentsSnapshot.docs.length;
              commentsCount += postCommentsCount;

              if (data['createdAt'] != null) {
                DateTime createdDate;
                if (data['createdAt'] is Timestamp) {
                  createdDate = (data['createdAt'] as Timestamp).toDate();
                } else if (data['createdAt'] is String) {
                  createdDate = DateTime.parse(data['createdAt']);
                } else {
                  createdDate = DateTime.now();
                }

                final monthKey =
                    '${createdDate.year}-${createdDate.month.toString().padLeft(2, '0')}';
                monthlyPosts[monthKey] = (monthlyPosts[monthKey] ?? 0) + 1;

                postsList.add(
                  PostAnalytics(
                    postId: postId,
                    title: data['postTitle'] ?? 'Untitled',
                    likes: data['likes'] != null
                        ? (data['likes'] as List).length
                        : 0,
                    comments: postCommentsCount,
                    views: data['viewCount'] ?? 0,
                    createdAt: createdDate,
                  ),
                );
              }
            }

            postsList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            final topPosts = postsList.take(5).toList();

            final sortedMonths = monthlyPosts.keys.toList()..sort();
            final recentMonths = sortedMonths.length > 6
                ? sortedMonths.skip(sortedMonths.length - 6).toList()
                : sortedMonths;

            if (mounted) {
              setState(() {
                totalLikes = likesCount;
                totalComments = commentsCount;
                recentPosts = topPosts;
                postsPerMonth = {
                  for (var k in recentMonths) k: monthlyPosts[k]!,
                };
                isLoading = false;
              });
            }
          },
          onError: (error) {
            debugPrint('Error listening to posts: $error');
            if (mounted) {
              setState(() => isLoading = false);
            }
          },
        );
  }

  Future<void> _updateCommentsCount() async {
    try {
      int commentsCount = 0;
      List<PostAnalytics> updatedPosts = [];

      final postsSnapshot = await _firestore.collection('books').get();

      for (var postDoc in postsSnapshot.docs) {
        final data = postDoc.data();
        final commentsSnapshot = await postDoc.reference
            .collection('comments')
            .get();
        final postCommentsCount = commentsSnapshot.docs.length;
        commentsCount += postCommentsCount;

        if (data['createdAt'] != null) {
          DateTime createdDate;
          if (data['createdAt'] is Timestamp) {
            createdDate = (data['createdAt'] as Timestamp).toDate();
          } else if (data['createdAt'] is String) {
            createdDate = DateTime.parse(data['createdAt']);
          } else {
            createdDate = DateTime.now();
          }

          updatedPosts.add(
            PostAnalytics(
              postId: postDoc.id,
              title: data['title'] ?? 'Untitled',
              likes: data['likes'] != null ? (data['likes'] as List).length : 0,
              comments: postCommentsCount,
              views: data['viewCount'] ?? 0,
              createdAt: createdDate,
            ),
          );
        }
      }

      updatedPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final topPosts = updatedPosts.take(5).toList();

      if (mounted) {
        setState(() {
          totalComments = commentsCount;
          recentPosts = topPosts;
        });
      }
    } catch (e) {
      debugPrint('Error updating comments count: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthLoadingState || isLoading) {
            return const Center(child: XLoadingIndicator());
          }

          if (state is AuthenticatedState) {
            final user = state.user;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstant.GAP_SMALL,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SafeArea(
                    child: Row(
                      children: [
                         Text(
                          "Dashboard",
                          style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)
                        ),

                      ],
                    ),
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                Theme.of(context).colorScheme.primary,
                                Theme.of(context).colorScheme.primary,
                              ]
                            : [
                                Theme.of(context).colorScheme.primary,
                                Theme.of(context).colorScheme.primary,
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppConstant.appShadow,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Welcome back! 👋",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const XGap(),
                              Text(
                                user.name!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.dashboard_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const XGap(gap: AppConstant.GAP_SMALL),
                  // Stats Cards Grid
                  _buildStatsGrid(colorScheme, isDark),
                  const SizedBox(height: AppConstant.GAP_LARGE),
                  // Charts Section
                  Text(
                    "Analytics",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),

                  // Posts Trend Chart
                  _buildPostsTrendChart(colorScheme, isDark),
                  const XGap(gap: AppConstant.GAP_SMALL),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth > 800) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildEngagementChart(colorScheme, isDark),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: _buildQuickStats(colorScheme, isDark),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          _buildEngagementChart(colorScheme, isDark),
                          const SizedBox(height: AppConstant.GAP_SMALL),
                          _buildQuickStats(colorScheme, isDark),
                        ],
                      );
                    },
                  ),
                  const XGap(gap: AppConstant.GAP_LARGE),
                  // Text(
                  //   "Top Performing Books",
                  //   style: theme.textTheme.bodyLarge?.copyWith(
                  //     fontWeight: FontWeight.bold,
                  //   ),
                  // ),
                  // const XGap(gap: AppConstant.EDGE_GAP),
                  // _buildRecentPostsList(colorScheme, isDark),
                  const XGap(gap: AppConstant.GAP_SMALL),
                ],
              ),
            );
          }

          return const Center(child: XLoadingIndicator());
        },
      ),
    );
  }

  Widget _buildStatsGrid(ColorScheme colorScheme, bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;
        final aspectRatio = constraints.maxWidth > 800 ? 1.5 : 1.3;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppConstant.GAP_SMALL,
          crossAxisSpacing: AppConstant.GAP_SMALL,
          childAspectRatio: aspectRatio,
          children: [
            _buildModernStatCard(
              title: "Users",
              value: totalUsers.toString(),
              icon: Icons.people_rounded,
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              isDark: isDark,
            ),
            _buildModernStatCard(
              title: "Detectables",
              value: totalPosts.toString(),
              icon: CupertinoIcons.camera,
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              isDark: isDark,
            ),
          ],
        );
      },
    );
  }

  Widget _buildModernStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Gradient gradient,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
        child: Stack(
          children: [
            // Background Icon
            Positioned(
              right: -10,
              top: -10,
              child: Icon(
                icon,
                size: 100,
                color: Colors.white.withOpacity(0.15),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppConstant.GAP_SMALL),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(
                            AppConstant.BORDER_RADIUS_SMALL,
                          ),
                        ),
                        child: Icon(icon, color: Colors.white, size: 20),
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              value,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                height: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            title,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostsTrendChart(ColorScheme colorScheme, bool isDark) {
    if (postsPerMonth.isEmpty) {
      return _buildEmptyChart("No detectable data available", isDark);
    }

    return Container(
      padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
          ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppConstant.C4.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.trending_up_rounded,
                  color: AppConstant.C4,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "Posts Trend",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppConstant.C4,
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < postsPerMonth.keys.length) {
                          final monthKey = postsPerMonth.keys.elementAt(index);
                          final parts = monthKey.split('-');
                          final month = int.parse(parts[1]);
                          final monthName = [
                            'Jan',
                            'Feb',
                            'Mar',
                            'Apr',
                            'May',
                            'Jun',
                            'Jul',
                            'Aug',
                            'Sep',
                            'Oct',
                            'Nov',
                            'Dec',
                          ][month - 1];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              monthName,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                          );
                        }
                        return const Text('');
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
                lineBarsData: [
                  LineChartBarData(
                    spots: postsPerMonth.entries.map((entry) {
                      final index = postsPerMonth.keys.toList().indexOf(
                        entry.key,
                      );
                      return FlSpot(index.toDouble(), entry.value.toDouble());
                    }).toList(),
                    isCurved: true,
                    gradient: const LinearGradient(
                      colors: [AppConstant.C4, AppConstant.C4],
                    ),
                    color: AppConstant.C4,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 6,
                          color: Colors.white,
                          strokeWidth: 3,
                          strokeColor: AppConstant.C4,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      color: AppConstant.C4,
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppConstant.C4.withOpacity(0.3),
                          AppConstant.C4.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        return LineTooltipItem(
                          '${spot.y.toInt()} posts',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEngagementChart(ColorScheme colorScheme, bool isDark) {
    final totalEngagement = totalLikes + totalComments;

    if (totalEngagement == 0) {
      return _buildEmptyChart("No detectable data", isDark);
    }

    return Container(
      padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
          ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppConstant.C4.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.pie_chart_rounded,
                  color: AppConstant.C4,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "Engagement",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 0,
                      centerSpaceRadius: 20,
                      sections: [
                        PieChartSectionData(
                          value: totalLikes.toDouble(),
                          title:
                              '${(totalLikes / totalEngagement * 100).toStringAsFixed(0)}%',
                          color: AppConstant.C4,
                          radius: 60,
                          titleStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          badgeWidget: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppConstant.C4,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.favorite,
                              color: AppConstant.COLOR_WHITE,
                              size: 16,
                            ),
                          ),
                          badgePositionPercentageOffset: 1.3,
                        ),
                        PieChartSectionData(
                          value: totalComments.toDouble(),
                          title:
                              '${(totalComments / totalEngagement * 100).toStringAsFixed(0)}%',
                          color: AppConstant.C1,
                          radius: 60,
                          titleStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          badgeWidget: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppConstant.C1,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              CupertinoIcons.chat_bubble_fill,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          badgePositionPercentageOffset: 1.3,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildModernLegendItem(
                        "Comments",
                        AppConstant.C1,
                        totalComments,
                        isDark,
                      ),
                      _buildModernLegendItem(
                        "Likes",
                        AppConstant.C4,
                        totalLikes,
                        isDark,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernLegendItem(
    String label,
    Color color,
    int value,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Text(
            value.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats(ColorScheme colorScheme, bool isDark) {
    final avgLikesPerPost = totalPosts > 0
        ? (totalLikes / totalPosts).toStringAsFixed(1)
        : '0';
    final avgCommentsPerPost = totalPosts > 0
        ? (totalComments / totalPosts).toStringAsFixed(1)
        : '0';

    final engagementRate = totalPosts > 0
        ? (((totalLikes + totalComments) / totalPosts) * 10).toStringAsFixed(1)
        : '0';

    return Container(
      padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppConstant.C4.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.speed_rounded,
                  color: AppConstant.C4,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "Quick Stats",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildQuickStatItem(
            icon: Icons.favorite_rounded,
            label: "Avg Likes/Post",
            value: avgLikesPerPost,
            color: AppConstant.C4,
            isDark: isDark,
          ),
          const SizedBox(height: 16),
          _buildQuickStatItem(
            icon: Icons.chat_bubble_rounded,
            label: "Avg Comments/Post",
            value: avgCommentsPerPost,
            color: AppConstant.C4,
            isDark: isDark,
          ),
          const XGap(gap: AppConstant.EDGE_GAP),
          _buildQuickStatItem(
            icon: Icons.trending_up_rounded,
            label: "Engagement Rate",
            value: "$engagementRate%",
            color: AppConstant.C4,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppConstant.EDGE_GAP),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentPostsList(ColorScheme colorScheme, bool isDark) {
    if (recentPosts.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
          ),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.inbox_rounded,
                size: 64,
                color: isDark ? Colors.grey[600] : Colors.grey[300],
              ),
              const SizedBox(height: 16),
              Text(
                "No posts yet",
                style: TextStyle(
                  fontSize: 16,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: recentPosts.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppConstant.GAP_SMALL),
      itemBuilder: (context, index) {
        final post = recentPosts[index];
        final totalEngagement = post.likes + post.comments;

        return Container(
          padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            borderRadius: BorderRadius.circular(
              AppConstant.BORDER_RADIUS_LARGE,
            ),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppConstant.C4, AppConstant.C4],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const XGap(),
                        Text(
                          _formatDate(post.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const XGap(gap: AppConstant.EDGE_GAP),
              Container(
                padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey[50],
                  borderRadius: BorderRadius.circular(
                    AppConstant.BORDER_RADIUS_MEDIUM,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildPostMetric(
                        icon: CupertinoIcons.heart_fill,
                        value: post.likes.toString(),
                        color: Theme.of(context).colorScheme.onPrimary,
                        isDark: isDark,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey[300],
                    ),
                    Expanded(
                      child: _buildPostMetric(
                        icon: CupertinoIcons.chat_bubble_fill,
                        value: post.comments.toString(),
                        color: Theme.of(context).colorScheme.onPrimary,
                        isDark: isDark,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey[300],
                    ),
                    Expanded(
                      child: _buildPostMetric(
                        icon: CupertinoIcons.eye_fill,
                        value: post.views.toString(),
                        color: Theme.of(context).colorScheme.onPrimary,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ),
              if (totalEngagement > 0) ...[
                const XGap(gap: AppConstant.GAP_SMALL,),
                Row(
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      size: 16,
                      color: AppConstant.C4
                    ),
                    const XGap(),
                    Text(
                      "$totalEngagement total engagements",
                      style: TextStyle(
                        fontSize: 12,
                        color: AppConstant.C4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildPostMetric({
    required IconData icon,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyChart(String message, bool isDark) {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart_rounded,
              size: 64,
              color: isDark ? Colors.grey[600] : Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

class PostAnalytics {
  final String postId;
  final String title;
  final int likes;
  final int comments;
  final int views;
  final DateTime createdAt;

  PostAnalytics({
    required this.postId,
    required this.title,
    required this.likes,
    required this.comments,
    required this.views,
    required this.createdAt,
  });

  PostAnalytics copyWith({
    String? postId,
    String? title,
    int? likes,
    int? comments,
    int? views,
    DateTime? createdAt,
  }) {
    return PostAnalytics(
      postId: postId ?? this.postId,
      title: title ?? this.title,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      views: views ?? this.views,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PostAnalytics &&
        other.postId == postId &&
        other.title == title &&
        other.likes == likes &&
        other.comments == comments &&
        other.views == views &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return postId.hashCode ^
        title.hashCode ^
        likes.hashCode ^
        comments.hashCode ^
        views.hashCode ^
        createdAt.hashCode;
  }

  @override
  String toString() {
    return 'PostAnalytics(postId: $postId, title: $title, likes: $likes, comments: $comments, views: $views, createdAt: $createdAt)';
  }
}
