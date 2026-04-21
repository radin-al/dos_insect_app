// // ignore_for_file: deprecated_member_use, unused_element
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:dos_insect_app/app/features/admin/detectable/domain/entities/detectable.dart';
// import 'package:dos_insect_app/app/features/admin/detectable/data/models/admin_detectable_model.dart';
// import 'package:dos_insect_app/app/features/auth/domain/entities/app_user.dart';

// // ─────────────────────────────────────────────
// // DETECTION ENTITY
// // ─────────────────────────────────────────────

// class DetectionEntity {
//   final String id;
//   final String className;
//   final double confidence;
//   final DateTime detectedAt;
//   final String imageUrl;
//   final int totalResults;
//   final String userId;
//   final Map<String, dynamic>? metadata;
//   final List<Map<String, dynamic>> results;

//   const DetectionEntity({
//     required this.id,
//     required this.className,
//     required this.confidence,
//     required this.detectedAt,
//     required this.imageUrl,
//     required this.totalResults,
//     required this.userId,
//     this.metadata,
//     this.results = const [],
//   });

//   factory DetectionEntity.fromFirestore(DocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>;
//     return DetectionEntity(
//       id: doc.id,
//       className: data['className'] as String? ?? 'Unknown',
//       confidence: (data['confidence'] as num?)?.toDouble() ?? 0.0,
//       detectedAt:
//           (data['detectedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
//       imageUrl: data['imageUrl'] as String? ?? '',
//       totalResults: (data['totalResults'] as num?)?.toInt() ?? 0,
//       userId: data['userId'] as String? ?? '',
//       metadata: data['metadata'] as Map<String, dynamic>?,
//       results: (data['results'] as List<dynamic>? ?? [])
//           .map((e) => Map<String, dynamic>.from(e as Map))
//           .toList(),
//     );
//   }
// }

// // ─────────────────────────────────────────────
// // COLOR THEME
// // ─────────────────────────────────────────────

// class _C {
//   final bool dark;
//   const _C(this.dark);

//   factory _C.of(BuildContext context) =>
//       _C(Theme.of(context).brightness == Brightness.dark);

//   Color get bg => dark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F5);
//   Color get surface => dark ? const Color(0xFF141414) : const Color(0xFFFFFFFF);
//   Color get surface2 =>
//       dark ? const Color(0xFF1E1E1E) : const Color(0xFFF0F0F0);
//   Color get surface3 =>
//       dark ? const Color(0xFF282828) : const Color(0xFFE4E4E4);
//   Color get border => dark ? const Color(0xFF2A2A2A) : const Color(0xFFDDDDDD);
//   Color get primary => dark ? const Color(0xFFFFFFFF) : const Color(0xFF0A0A0A);
//   Color get secondary =>
//       dark ? const Color(0xFFB0B0B0) : const Color(0xFF444444);
//   Color get tertiary =>
//       dark ? const Color(0xFF707070) : const Color(0xFF888888);
//   Color get muted => dark ? const Color(0xFF404040) : const Color(0xFFBBBBBB);
//   Color get bar => dark ? const Color(0xFFFFFFFF) : const Color(0xFF111111);
//   Color get barBg => dark ? const Color(0xFF2A2A2A) : const Color(0xFFE0E0E0);
//   Color get lineFill =>
//       dark ? const Color(0xFF3A3A3A) : const Color(0xFFCCCCCC);
//   Color get dot => dark ? const Color(0xFFFFFFFF) : const Color(0xFF111111);

//   Color classShade(String name) {
//     final lower = name.toLowerCase();
//     if (dark) {
//       if (lower.contains('ripe') && !lower.contains('unripe')) {
//         return const Color(0xFFFFFFFF);
//       }
//       if (lower.contains('unripe')) return const Color(0xFFB0B0B0);
//       if (lower.contains('overripe') ||
//           lower.contains('rot') ||
//           lower.contains('spoil')) {
//         return const Color(0xFF707070);
//       }
//       return const Color(0xFF404040);
//     } else {
//       if (lower.contains('ripe') && !lower.contains('unripe')) {
//         return const Color(0xFF111111);
//       }
//       if (lower.contains('unripe')) return const Color(0xFF555555);
//       if (lower.contains('overripe') ||
//           lower.contains('rot') ||
//           lower.contains('spoil')) {
//         return const Color(0xFF888888);
//       }
//       return const Color(0xFFBBBBBB);
//     }
//   }
// }

// // ─────────────────────────────────────────────
// // ADMIN DASHBOARD PAGE
// // ─────────────────────────────────────────────

// class AdminDashboardPage extends StatefulWidget {
//   const AdminDashboardPage({super.key});

//   @override
//   State<AdminDashboardPage> createState() => _AdminDashboardPageState();
// }

// class _AdminDashboardPageState extends State<AdminDashboardPage>
//     with TickerProviderStateMixin {
//   late final AnimationController _masterCtrl;
//   late final AnimationController _chartCtrl;
//   late final AnimationController _lineCtrl;
//   late final AnimationController _pulseCtrl;
//   late final Animation<double> _fadeIn;
//   late final Animation<double> _slideUp;
//   late final Animation<double> _chartAnim;
//   late final Animation<double> _lineAnim;
//   late final Animation<double> _pulseAnim;

//   int _tab = 0;
//   bool _loading = true;
//   String? _error;

//   List<DetectionEntity> _detections = [];
//   List<AppUser> _users = [];
//   List<Detectable> _detectables = [];

//   @override
//   void initState() {
//     super.initState();

//     _masterCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 900),
//     );
//     _chartCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1800),
//     );
//     _lineCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2200),
//     );
//     _pulseCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2400),
//     )..repeat(reverse: true);

//     _fadeIn = CurvedAnimation(parent: _masterCtrl, curve: Curves.easeOut);
//     _slideUp = Tween<double>(
//       begin: 20,
//       end: 0,
//     ).animate(CurvedAnimation(parent: _masterCtrl, curve: Curves.easeOutCubic));
//     _chartAnim = CurvedAnimation(parent: _chartCtrl, curve: Curves.easeOutExpo);
//     _lineAnim = CurvedAnimation(parent: _lineCtrl, curve: Curves.easeOutCubic);
//     _pulseAnim = Tween<double>(
//       begin: 0.3,
//       end: 1.0,
//     ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

//     _loadData();
//   }

//   Future<void> _loadData() async {
//     if (!mounted) return;
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     _masterCtrl.reset();
//     _chartCtrl.reset();
//     _lineCtrl.reset();

//     try {
//       final fs = FirebaseFirestore.instance;
//       final results = await Future.wait([
//         fs
//             .collection('detections')
//             .orderBy('detectedAt', descending: true)
//             .get(),
//         fs.collection('users').get(),
//         fs.collection('detectables').get(),
//       ]);

//       final detSnap = results[0] as QuerySnapshot;
//       final usersSnap = results[1] as QuerySnapshot;
//       final detectablesSnap = results[2] as QuerySnapshot;

//       if (!mounted) return;
//       setState(() {
//         _detections = detSnap.docs
//             .map((d) => DetectionEntity.fromFirestore(d))
//             .toList();
//         _users = usersSnap.docs
//             .map((d) => AppUser.fromJson(d.data() as Map<String, dynamic>))
//             .toList();
//         _detectables = detectablesSnap.docs
//             .map(
//               (d) => AdminDetectableModel.fromJson(
//                 d.data() as Map<String, dynamic>,
//               ),
//             )
//             .toList();
//         _loading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _error = e.toString();
//         _loading = false;
//       });
//     }

//     await Future.delayed(const Duration(milliseconds: 80));
//     if (!mounted) return;
//     _masterCtrl.forward();
//     _chartCtrl.forward();
//     _lineCtrl.forward();
//   }

//   @override
//   void dispose() {
//     _masterCtrl.dispose();
//     _chartCtrl.dispose();
//     _lineCtrl.dispose();
//     _pulseCtrl.dispose();
//     super.dispose();
//   }

//   // ── Computed ──────────────────────────────────

//   List<DetectionEntity> get _filtered {
//     final now = DateTime.now();
//     switch (_tab) {
//       case 1:
//         final weekAgo = now.subtract(const Duration(days: 7));
//         return _detections.where((d) => d.detectedAt.isAfter(weekAgo)).toList();
//       case 2:
//         return _detections
//             .where(
//               (d) =>
//                   d.detectedAt.year == now.year &&
//                   d.detectedAt.month == now.month &&
//                   d.detectedAt.day == now.day,
//             )
//             .toList();
//       default:
//         return _detections;
//     }
//   }

//   int get total => _filtered.length;

//   double get avgConf => _filtered.isEmpty
//       ? 0.0
//       : _filtered.fold(0.0, (s, d) => s + d.confidence) / _filtered.length;

//   int get ripeCount => _filtered.where((d) {
//     final lower = d.className.toLowerCase();
//     return lower.contains('ripe') && !lower.contains('unripe');
//   }).length;

//   int get userCount => _users.length;

//   Map<String, int> get classCounts {
//     final m = <String, int>{};
//     for (final d in _filtered) {
//       m[d.className] = (m[d.className] ?? 0) + 1;
//     }
//     final sorted = m.entries.toList()
//       ..sort((a, b) => b.value.compareTo(a.value));
//     return Map.fromEntries(sorted);
//   }

//   Map<String, double> get avgConfByClass {
//     final cnt = <String, int>{};
//     final sum = <String, double>{};
//     for (final d in _filtered) {
//       cnt[d.className] = (cnt[d.className] ?? 0) + 1;
//       sum[d.className] = (sum[d.className] ?? 0) + d.confidence;
//     }
//     final result = sum.map((k, v) => MapEntry(k, v / cnt[k]!));
//     final sorted = result.entries.toList()
//       ..sort((a, b) => b.value.compareTo(a.value));
//     return Map.fromEntries(sorted.take(5));
//   }

//   List<int> get weeklyData {
//     final now = DateTime.now();
//     return List.generate(7, (i) {
//       final day = now.subtract(Duration(days: 6 - i));
//       return _detections
//           .where(
//             (d) =>
//                 d.detectedAt.year == day.year &&
//                 d.detectedAt.month == day.month &&
//                 d.detectedAt.day == day.day,
//           )
//           .length;
//     });
//   }

//   List<double> get normalizedMonthTrend {
//     final now = DateTime.now();
//     final raw = List.generate(30, (i) {
//       final day = now.subtract(Duration(days: 29 - i));
//       return _detections
//           .where(
//             (d) =>
//                 d.detectedAt.year == day.year &&
//                 d.detectedAt.month == day.month &&
//                 d.detectedAt.day == day.day,
//           )
//           .length
//           .toDouble();
//     });
//     final mx = raw.isEmpty ? 1.0 : raw.reduce(max);
//     return mx == 0 ? raw : raw.map((v) => v / mx).toList();
//   }

//   List<double> get hourlyHeat {
//     final h = List.filled(24, 0.0);
//     for (final d in _filtered) {
//       h[d.detectedAt.hour] += 1;
//     }
//     final mx = h.reduce(max);
//     return mx == 0 ? h : h.map((v) => v / mx).toList();
//   }

//   Map<String, int> get perUser {
//     final m = <String, int>{};
//     for (final d in _filtered) {
//       final u = _users.firstWhere(
//         (u) => u.uid == d.userId,
//         orElse: () => AppUser(uid: '', email: '', name: 'Unknown'),
//       );
//       final label = u.name ?? u.email;
//       m[label] = (m[label] ?? 0) + 1;
//     }
//     final sorted = m.entries.toList()
//       ..sort((a, b) => b.value.compareTo(a.value));
//     return Map.fromEntries(sorted);
//   }

//   List<Detectable> get sortedDetectables {
//     return [..._detectables]
//       ..sort((a, b) => b.views.length.compareTo(a.views.length));
//   }

//   String get _dateLabel {
//     final now = DateTime.now();
//     const months = [
//       'Jan',
//       'Feb',
//       'Mar',
//       'Apr',
//       'May',
//       'Jun',
//       'Jul',
//       'Aug',
//       'Sep',
//       'Oct',
//       'Nov',
//       'Dec',
//     ];
//     return 'Ripeness Detection · ${months[now.month - 1]} ${now.year}';
//   }

//   // ── Build ─────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     final c = _C.of(context);

//     if (_loading) {
//       return Scaffold(
//         backgroundColor: c.bg,
//         body: Center(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               SizedBox(
//                 width: 22,
//                 height: 22,
//                 child: CircularProgressIndicator(
//                   strokeWidth: 2,
//                   color: c.primary,
//                 ),
//               ),
//               const SizedBox(height: 14),
//               Text(
//                 'Loading analytics...',
//                 style: GoogleFonts.dmMono(fontSize: 12, color: c.tertiary),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return Scaffold(
//       backgroundColor: c.bg,
//       body: AnimatedBuilder(
//         animation: _masterCtrl,
//         builder: (_, child) => Opacity(
//           opacity: _fadeIn.value,
//           child: Transform.translate(
//             offset: Offset(0, _slideUp.value),
//             child: child,
//           ),
//         ),
//         child: SafeArea(
//           child: CustomScrollView(
//             physics: const BouncingScrollPhysics(),
//             slivers: [
//               _gap(24),
//               _buildHeader(c),
//               if (_error != null) ...[_gap(8), _buildErrorBanner(c)],
//               _gap(20),
//               _buildStatCards(c),
//               _gap(20),
//               _buildTabRow(c),
//               _gap(16),
//               _buildBarChart(c),
//               _gap(12),
//               _buildLineChart(c),
//               _gap(12),
//               _buildDonutAndConf(c),
//               // _gap(12),
//               // _buildHeatmap(c),
//               // if (_detectables.isNotEmpty) ...[
//               //   _gap(12),
//               //   _buildDetectables(c),
//               // ],
//               _gap(12),
//               _buildLeaderboard(c),
//               _gap(12),
//               _buildRecentDetections(c),
//               _gap(32),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   SliverToBoxAdapter _gap(double h) =>
//       SliverToBoxAdapter(child: SizedBox(height: h));

//   // ── Error Banner ────────────────────────────────
//   SliverToBoxAdapter _buildErrorBanner(_C c) => SliverToBoxAdapter(
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: _TapCard(
//         c: c,
//         onTap: _loadData,
//         child: Row(
//           children: [
//             Icon(Icons.warning_amber_rounded, size: 13, color: c.tertiary),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(
//                 'Failed to load data. Tap to retry.',
//                 style: GoogleFonts.dmMono(fontSize: 10, color: c.tertiary),
//               ),
//             ),
//             Icon(Icons.refresh_rounded, size: 13, color: c.muted),
//           ],
//         ),
//       ),
//     ),
//   );

//   SliverToBoxAdapter _buildHeader(_C c) {
//     return SliverToBoxAdapter(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     'Analytics',
//                     style: GoogleFonts.dmMono(
//                       fontSize: 30,
//                       fontWeight: FontWeight.w700,
//                       color: c.primary,
//                       letterSpacing: -1.5,
//                     ),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     _dateLabel,
//                     style: GoogleFonts.dmMono(fontSize: 11, color: c.tertiary),
//                   ),
//                   // const SizedBox(height: 10),
//                   // User count pills
//                   // Row(children: [
//                   //   _UserPill(
//                   //     icon: Icons.people_outline_rounded,
//                   //     label: '$regularUsers users',
//                   //     c: c,
//                   //   ),
//                   //   const SizedBox(width: 6),
//                   //   _UserPill(
//                   //     icon: Icons.admin_panel_settings_outlined,
//                   //     label: '$adminUsers admins',
//                   //     c: c,
//                   //   ),
//                   // ]),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 12),
//             AnimatedBuilder(
//               animation: _pulseAnim,
//               builder: (_, _) => GestureDetector(
//                 onTap: _loadData,
//                 child: Container(
//                   width: 40,
//                   height: 40,
//                   decoration: BoxDecoration(
//                     color: c.surface,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: c.border.withOpacity(_pulseAnim.value),
//                     ),
//                   ),
//                   child: Icon(
//                     Icons.refresh_rounded,
//                     color: c.tertiary,
//                     size: 18,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Stat Cards ──────────────────────────────────
//   SliverToBoxAdapter _buildStatCards(_C c) {
//     final activeCount = _detectables
//         .where((d) => d.isActiveForDetection)
//         .length;
//     final regularUsers = _users.where((u) => u.role?.name == 'user').length;

//     final items = [
//       _CD('Users', '$regularUsers', '$regularUsers', Icons.group),
//       _CD(
//         'Detections',
//         '$total',
//         '${_filtered.length}',
//         Icons.document_scanner_outlined,
//       ),
//       _CD(
//         'Avg Conf.',
//         '${(avgConf * 100).toStringAsFixed(1)}%',
//         'avg',
//         Icons.analytics_outlined,
//       ),
//       // _CD('Ripe',       '$ripeCount', ripePercent,            Icons.check_circle_outline),
//       _CD(
//         'Detectables',
//         '${_detectables.length}',
//         '$activeCount active',
//         Icons.category_outlined,
//       ),
//     ];
//     return SliverToBoxAdapter(
//       child: SizedBox(
//         height: 112,
//         child: ListView.separated(
//           scrollDirection: Axis.horizontal,
//           padding: const EdgeInsets.symmetric(horizontal: 20),
//           itemCount: items.length,
//           separatorBuilder: (_, _) => const SizedBox(width: 10),
//           itemBuilder: (_, i) => _StatCard(
//             data: items[i],
//             c: c,
//             delay: Duration(milliseconds: 80 * i),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Tab Row ─────────────────────────────────────
//   SliverToBoxAdapter _buildTabRow(_C c) {
//     const tabs = ['All Time', 'This Week', 'Today'];
//     return SliverToBoxAdapter(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: Row(
//           children: List.generate(tabs.length, (i) {
//             final on = _tab == i;
//             return GestureDetector(
//               onTap: () => setState(() => _tab = i),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 7,
//                 ),
//                 decoration: BoxDecoration(
//                   color: on ? c.primary : c.surface,
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: on ? c.primary : c.border),
//                 ),
//                 child: Text(
//                   tabs[i],
//                   style: GoogleFonts.dmMono(
//                     fontSize: 11,
//                     fontWeight: FontWeight.w600,
//                     color: on ? c.bg : c.tertiary,
//                   ),
//                 ),
//               ),
//             );
//           }),
//         ),
//       ),
//     );
//   }

//   // ── Bar Chart ────────────────────────────────────
//   SliverToBoxAdapter _buildBarChart(_C c) => SliverToBoxAdapter(
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: _TapCard(
//         c: c,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _DashCardHeader(
//               c: c,
//               title: 'Detections / Day',
//               sub: 'Last 7 days',
//             ),
//             const SizedBox(height: 16),
//             AnimatedBuilder(
//               animation: _chartAnim,
//               builder: (_, _) =>
//                   _BarWidget(data: weeklyData, anim: _chartAnim.value, c: c),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );

//   // ── Line Chart ───────────────────────────────────
//   SliverToBoxAdapter _buildLineChart(_C c) => SliverToBoxAdapter(
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: _TapCard(
//         c: c,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _DashCardHeader(c: c, title: '30-Day Trend', sub: 'Volume'),
//             const SizedBox(height: 16),
//             AnimatedBuilder(
//               animation: _lineAnim,
//               builder: (_, _) => _LineWidget(
//                 data: normalizedMonthTrend,
//                 anim: _lineAnim.value,
//                 c: c,
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );

//   // ── Donut + Confidence ───────────────────────────
//   SliverToBoxAdapter _buildDonutAndConf(_C c) => SliverToBoxAdapter(
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: IntrinsicHeight(
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Expanded(
//               child: _TapCard(
//                 c: c,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     _DashCardHeader(c: c, title: 'Classes', sub: 'Split'),
//                     const SizedBox(height: 14),
//                     AnimatedBuilder(
//                       animation: _chartAnim,
//                       builder: (_, _) => _DonutWidget(
//                         data: classCounts,
//                         anim: _chartAnim.value,
//                         total: total,
//                         c: c,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     ...classCounts.entries.map(
//                       (e) => _LegendItem(
//                         label: e.key,
//                         count: e.value,
//                         total: total,
//                         shade: c.classShade(e.key),
//                         c: c,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(width: 10),
//             Expanded(
//               child: _TapCard(
//                 c: c,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     _DashCardHeader(c: c, title: 'Confidence', sub: 'Avg'),
//                     const SizedBox(height: 14),
//                     if (avgConfByClass.isEmpty)
//                       Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 20),
//                         child: Center(
//                           child: Text(
//                             'No data',
//                             style: GoogleFonts.dmMono(
//                               fontSize: 11,
//                               color: c.muted,
//                             ),
//                           ),
//                         ),
//                       )
//                     else
//                       ...avgConfByClass.entries.map(
//                         (e) => _ConfBar(
//                           label: e.key,
//                           value: e.value,
//                           ctrl: _chartCtrl,
//                           c: c,
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );

//   // ── Heatmap ──────────────────────────────────────
//   // SliverToBoxAdapter _buildHeatmap(_C c) => SliverToBoxAdapter(
//   //   child: Padding(
//   //     padding: const EdgeInsets.symmetric(horizontal: 20),
//   //     child: _TapCard(c: c, child: Column(
//   //       crossAxisAlignment: CrossAxisAlignment.start,
//   //       mainAxisSize: MainAxisSize.min,
//   //       children: [
//   //         _DashCardHeader(c: c, title: 'Activity Heatmap', sub: 'Hour of day'),
//   //         const SizedBox(height: 14),
//   //         AnimatedBuilder(
//   //           animation: _chartAnim,
//   //           builder: (_, __) => _HeatmapWidget(heat: hourlyHeat, anim: _chartAnim.value, c: c),
//   //         ),
//   //         const SizedBox(height: 8),
//   //         Row(
//   //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   //           children: ['0h', '6h', '12h', '18h', '23h']
//   //               .map((t) => Text(t, style: GoogleFonts.dmMono(fontSize: 9, color: c.muted)))
//   //               .toList(),
//   //         ),
//   //       ],
//   //     )),
//   //   ),
//   // );

//   // ── Detectables ──────────────────────────────────
//   SliverToBoxAdapter _buildDetectables(_C c) {
//     final active = _detectables.where((d) => d.isActiveForDetection).length;
//     final sorted = sortedDetectables;
//     final maxViews = sorted.isNotEmpty ? sorted.first.views.length : 1;

//     return SliverToBoxAdapter(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: _TapCard(
//           c: c,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Detectables',
//                     style: GoogleFonts.dmMono(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w700,
//                       color: c.primary,
//                     ),
//                   ),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 7,
//                       vertical: 3,
//                     ),
//                     decoration: BoxDecoration(
//                       color: c.surface2,
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Text(
//                       '$active active',
//                       style: GoogleFonts.dmMono(
//                         fontSize: 10,
//                         color: c.tertiary,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               ...sorted
//                   .take(5)
//                   .toList()
//                   .asMap()
//                   .entries
//                   .map(
//                     (e) => _DetectableRow(
//                       item: e.value,
//                       rank: e.key + 1,
//                       maxViews: maxViews == 0 ? 1 : maxViews,
//                       ctrl: _chartCtrl,
//                       c: c,
//                       delay: Duration(milliseconds: 80 * e.key),
//                     ),
//                   ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Leaderboard ──────────────────────────────────
//   SliverToBoxAdapter _buildLeaderboard(_C c) => SliverToBoxAdapter(
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: _TapCard(
//         c: c,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _DashCardHeader(c: c, title: 'Top Users', sub: 'By count'),
//             const SizedBox(height: 14),
//             if (perUser.isEmpty)
//               Center(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 12),
//                   child: Text(
//                     'No data yet',
//                     style: GoogleFonts.dmMono(fontSize: 11, color: c.muted),
//                   ),
//                 ),
//               )
//             else
//               ...perUser.entries.toList().asMap().entries.map(
//                 (e) => _LeaderRow(
//                   rank: e.key + 1,
//                   name: e.value.key,
//                   count: e.value.value,
//                   maxCount: perUser.values.first,
//                   ctrl: _chartCtrl,
//                   c: c,
//                   delay: Duration(milliseconds: 80 * e.key),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     ),
//   );

//   // ── Recent Detections ────────────────────────────
//   SliverToBoxAdapter _buildRecentDetections(_C c) {
//     final sorted = [..._detections]
//       ..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
//     return SliverToBoxAdapter(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: _TapCard(
//           c: c,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Recent',
//                     style: GoogleFonts.dmMono(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w700,
//                       color: c.primary,
//                     ),
//                   ),
//                   Text(
//                     'See all',
//                     style: GoogleFonts.dmMono(fontSize: 11, color: c.muted),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               if (sorted.isEmpty)
//                 Center(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                     child: Text(
//                       'No detections yet',
//                       style: GoogleFonts.dmMono(fontSize: 11, color: c.muted),
//                     ),
//                   ),
//                 )
//               else
//                 ...sorted.take(6).toList().asMap().entries.map((e) {
//                   final det = e.value;
//                   final user = _users.firstWhere(
//                     (u) => u.uid == det.userId,
//                     orElse: () => AppUser(uid: '', email: '', name: 'Unknown'),
//                   );
//                   return _DetRow(
//                     det: det,
//                     user: user,
//                     c: c,
//                     delay: Duration(milliseconds: 70 * e.key),
//                     parent: _masterCtrl,
//                   );
//                 }),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────
// // DASH CARD — plain container (no press effect)
// // ─────────────────────────────────────────────

// class _TapCard extends StatelessWidget {
//   final Widget child;
//   final _C c;
//   final VoidCallback? onTap;

//   const _TapCard({required this.child, required this.c, this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     final card = Container(
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: c.surface,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: c.border),
//         boxShadow: c.dark
//             ? []
//             : [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.05),
//                   blurRadius: 8,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//       ),
//       child: child,
//     );
//     if (onTap != null) {
//       return GestureDetector(onTap: onTap, child: card);
//     }
//     return card;
//   }
// }

// // ─────────────────────────────────────────────
// // SHARED WIDGETS
// // ─────────────────────────────────────────────

// class _DashCardHeader extends StatelessWidget {
//   final String title, sub;
//   final _C c;
//   const _DashCardHeader({
//     required this.title,
//     required this.sub,
//     required this.c,
//   });

//   @override
//   Widget build(BuildContext context) => Row(
//     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//     children: [
//       Text(
//         title,
//         style: GoogleFonts.dmMono(
//           fontSize: 14,
//           fontWeight: FontWeight.w700,
//           color: c.primary,
//         ),
//       ),
//       Container(
//         padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
//         decoration: BoxDecoration(
//           color: c.surface2,
//           borderRadius: BorderRadius.circular(6),
//         ),
//         child: Text(
//           sub,
//           style: GoogleFonts.dmMono(fontSize: 10, color: c.tertiary),
//         ),
//       ),
//     ],
//   );
// }

// class _CD {
//   final String label, value, badge;
//   final IconData icon;
//   const _CD(this.label, this.value, this.badge, this.icon);
// }

// // ── Stat Card ──────────────────────────────────

// class _StatCard extends StatefulWidget {
//   final _CD data;
//   final _C c;
//   final Duration delay;
//   const _StatCard({required this.data, required this.c, required this.delay});

//   @override
//   State<_StatCard> createState() => _StatCardState();
// }

// class _StatCardState extends State<_StatCard>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _enterCtrl;
//   late final Animation<double> _f, _s;

//   @override
//   void initState() {
//     super.initState();
//     _enterCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 500),
//     );
//     _f = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut);
//     _s = Tween<double>(
//       begin: 14,
//       end: 0,
//     ).animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOutCubic));
//     Future.delayed(widget.delay, () {
//       if (mounted) _enterCtrl.forward();
//     });
//   }

//   @override
//   void dispose() {
//     _enterCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final c = widget.c;
//     return AnimatedBuilder(
//       animation: _enterCtrl,
//       builder: (_, child) => Opacity(
//         opacity: _f.value,
//         child: Transform.translate(offset: Offset(0, _s.value), child: child),
//       ),
//       child: Container(
//         width: 126,
//         height: 112,
//         padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
//         decoration: BoxDecoration(
//           color: c.surface,
//           borderRadius: BorderRadius.circular(18),
//           border: Border.all(color: c.border),
//           boxShadow: c.dark
//               ? []
//               : [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 6,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Container(
//                   width: 28,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     color: c.surface2,
//                     borderRadius: BorderRadius.circular(7),
//                   ),
//                   child: Icon(widget.data.icon, size: 13, color: c.tertiary),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 5,
//                     vertical: 2,
//                   ),
//                   decoration: BoxDecoration(
//                     color: c.surface3,
//                     borderRadius: BorderRadius.circular(5),
//                   ),
//                   child: Text(
//                     widget.data.badge,
//                     style: GoogleFonts.dmMono(
//                       fontSize: 9,
//                       color: c.secondary,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const Spacer(),
//             Text(
//               widget.data.value,
//               style: GoogleFonts.dmMono(
//                 fontSize: 22,
//                 fontWeight: FontWeight.w700,
//                 color: c.primary,
//                 letterSpacing: -0.8,
//               ),
//             ),
//             const SizedBox(height: 2),
//             Text(
//               widget.data.label,
//               style: GoogleFonts.dmMono(fontSize: 10, color: c.tertiary),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ── Bar Widget ─────────────────────────────────
// class _BarWidget extends StatefulWidget {
//   final List<int> data;
//   final double anim;
//   final _C c;
//   const _BarWidget({required this.data, required this.anim, required this.c});

//   @override
//   State<_BarWidget> createState() => _BarWidgetState();
// }

// class _BarWidgetState extends State<_BarWidget> {
//   int? _tapped;

//   @override
//   Widget build(BuildContext context) {
//     const daysShort = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
//     const daysFull = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
//     final c = widget.c;
//     final mx = widget.data.isEmpty ? 1.0 : widget.data.reduce(max).toDouble();
//     final peak = widget.data.isEmpty
//         ? 0
//         : widget.data.indexOf(widget.data.reduce(max));

//     return SizedBox(
//       height: 130,
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: List.generate(widget.data.length, (i) {
//           final pct = mx == 0 ? 0.0 : widget.data[i] / mx;
//           final hi = i == peak && widget.data[i] > 0;
//           final active = _tapped == i;

//           return Expanded(
//             child: GestureDetector(
//               behavior: HitTestBehavior.opaque,
//               onTapDown: (_) => setState(() => _tapped = i),
//               onTapUp: (_) => setState(() => _tapped = null),
//               onTapCancel: () => setState(() => _tapped = null),
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 3),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     // Tooltip bubble (shown on tap)
//                     AnimatedSwitcher(
//                       duration: const Duration(milliseconds: 150),
//                       child: active
//                           ? Column(
//                               key: ValueKey('tip_$i'),
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 7,
//                                     vertical: 4,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: c.primary,
//                                     borderRadius: BorderRadius.circular(7),
//                                   ),
//                                   child: Text(
//                                     '${widget.data[i]}',
//                                     style: GoogleFonts.dmMono(
//                                       fontSize: 10,
//                                       fontWeight: FontWeight.w700,
//                                       color: c.bg,
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 2),
//                               ],
//                             )
//                           : SizedBox(
//                               key: ValueKey('empty_$i'),
//                               height: hi ? 20 : 20,
//                               child: hi
//                                   ? Center(
//                                       child: Text(
//                                         '${widget.data[i]}',
//                                         style: GoogleFonts.dmMono(
//                                           fontSize: 9,
//                                           color: c.primary,
//                                           fontWeight: FontWeight.w700,
//                                         ),
//                                       ),
//                                     )
//                                   : null,
//                             ),
//                     ),
//                     const SizedBox(height: 2),
//                     // Bar
//                     AnimatedContainer(
//                       duration: const Duration(milliseconds: 120),
//                       width: double.infinity,
//                       height: (84 * pct * widget.anim).clamp(2.0, 84.0),
//                       decoration: BoxDecoration(
//                         color: active ? c.primary : (hi ? c.bar : c.barBg),
//                         borderRadius: BorderRadius.circular(5),
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       active ? daysFull[i] : daysShort[i],
//                       style: GoogleFonts.dmMono(
//                         fontSize: active ? 8 : 9,
//                         color: active ? c.primary : c.muted,
//                         fontWeight: active
//                             ? FontWeight.w700
//                             : FontWeight.normal,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }),
//       ),
//     );
//   }
// }

// // ── User Pill ──────────────────────────────────

// class _UserPill extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final _C c;
//   const _UserPill({required this.icon, required this.label, required this.c});

//   @override
//   Widget build(BuildContext context) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
//     decoration: BoxDecoration(
//       color: c.surface,
//       borderRadius: BorderRadius.circular(20),
//       border: Border.all(color: c.border),
//     ),
//     child: Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(icon, size: 11, color: c.tertiary),
//         const SizedBox(width: 5),
//         Text(
//           label,
//           style: GoogleFonts.dmMono(fontSize: 10, color: c.secondary),
//         ),
//       ],
//     ),
//   );
// }

// // ── Arrow Painter ──────────────────────────────

// class _ArrowPainter extends CustomPainter {
//   final Color color;
//   const _ArrowPainter(this.color);

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = color
//       ..style = PaintingStyle.fill;
//     final path = Path()
//       ..moveTo(0, 0)
//       ..lineTo(size.width / 2, size.height)
//       ..lineTo(size.width, 0)
//       ..close();
//     canvas.drawPath(path, paint);
//   }

//   @override
//   bool shouldRepaint(_ArrowPainter o) => o.color != color;
// }

// // ── Line Widget ────────────────────────────────

// class _LineWidget extends StatefulWidget {
//   final List<double> data;
//   final double anim;
//   final _C c;
//   const _LineWidget({required this.data, required this.anim, required this.c});

//   @override
//   State<_LineWidget> createState() => _LineWidgetState();
// }

// class _LineWidgetState extends State<_LineWidget> {
//   int? _touchIndex;

//   void _handleTouch(Offset local, Size size) {
//     final n = widget.data.length;
//     if (n == 0) return;
//     final idx = ((local.dx / size.width) * (n - 1)).round().clamp(0, n - 1);
//     setState(() {
//       _touchIndex = idx;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final c = widget.c;
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final size = Size(constraints.maxWidth, 100.0);
//         return SizedBox(
//           height: 100,
//           width: double.infinity,
//           child: GestureDetector(
//             behavior: HitTestBehavior.opaque,
//             onPanStart: (d) => _handleTouch(d.localPosition, size),
//             onPanUpdate: (d) => _handleTouch(d.localPosition, size),
//             onPanEnd: (_) => setState(() => _touchIndex = null),
//             onTapDown: (d) => _handleTouch(d.localPosition, size),
//             onTapUp: (_) => setState(() => _touchIndex = null),
//             onTapCancel: () => setState(() => _touchIndex = null),
//             child: CustomPaint(
//               size: size,
//               painter: _LinePainter(
//                 data: widget.data,
//                 anim: widget.anim,
//                 c: c,
//                 touchIndex: _touchIndex,
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class _LinePainter extends CustomPainter {
//   final List<double> data;
//   final double anim;
//   final _C c;
//   final int? touchIndex;
//   const _LinePainter({
//     required this.data,
//     required this.anim,
//     required this.c,
//     this.touchIndex,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     final n = data.length;
//     if (n < 2) return;
//     final vis = (n * anim).round().clamp(2, n);
//     final pts = List.generate(
//       vis,
//       (i) => Offset(
//         i / (n - 1) * size.width,
//         (1 - data[i]) * (size.height - 28) + 8,
//       ),
//     );

//     // Gradient fill
//     final fp = Path()..moveTo(pts.first.dx, size.height);
//     for (final p in pts) {
//       fp.lineTo(p.dx, p.dy);
//     }
//     fp.lineTo(pts.last.dx, size.height);
//     fp.close();
//     canvas.drawPath(
//       fp,
//       Paint()
//         ..shader = LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [c.lineFill.withOpacity(0.7), c.lineFill.withOpacity(0)],
//         ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
//     );

//     // Smooth line
//     final lp = Path()..moveTo(pts[0].dx, pts[0].dy);
//     for (int i = 1; i < pts.length; i++) {
//       final cx = (pts[i - 1].dx + pts[i].dx) / 2;
//       lp.cubicTo(cx, pts[i - 1].dy, cx, pts[i].dy, pts[i].dx, pts[i].dy);
//     }
//     canvas.drawPath(
//       lp,
//       Paint()
//         ..color = c.secondary
//         ..strokeWidth = 1.5
//         ..style = PaintingStyle.stroke
//         ..strokeCap = StrokeCap.round,
//     );

//     // Animated tip dot
//     canvas.drawCircle(pts.last, 6, Paint()..color = c.dot.withOpacity(0.15));
//     canvas.drawCircle(pts.last, 3, Paint()..color = c.dot);

//     // Touch crosshair + tooltip
//     if (touchIndex != null && touchIndex! < vis) {
//       final tp = pts[touchIndex!];

//       // Vertical dashed line
//       const dashH = 5.0;
//       const gapH = 3.0;
//       double dy = tp.dy + 8;
//       final dashPaint = Paint()
//         ..color = c.secondary.withOpacity(0.5)
//         ..strokeWidth = 1.0;
//       while (dy < size.height) {
//         canvas.drawLine(
//           Offset(tp.dx, dy),
//           Offset(tp.dx, (dy + dashH).clamp(0, size.height)),
//           dashPaint,
//         );
//         dy += dashH + gapH;
//       }

//       // Highlight dot
//       canvas.drawCircle(tp, 8, Paint()..color = c.primary.withOpacity(0.15));
//       canvas.drawCircle(tp, 4, Paint()..color = c.primary);
//       canvas.drawCircle(
//         tp,
//         4,
//         Paint()
//           ..color = c.bg
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 1.5,
//       );

//       // Tooltip bubble
//       final rawVal = data[touchIndex!];
//       final pctLabel = '${(rawVal * 100).toStringAsFixed(0)}%';
//       final dayLabel = 'Day ${touchIndex! + 1}';
//       final label = '$dayLabel · $pctLabel';

//       final tp2 = TextPainter(
//         text: TextSpan(
//           text: label,
//           style: TextStyle(
//             color: c.bg,
//             fontSize: 10,
//             fontWeight: FontWeight.w700,
//             fontFamily: 'DM Mono',
//           ),
//         ),
//         textDirection: TextDirection.ltr,
//       )..layout();

//       const padH = 8.0;
//       const padV = 5.0;
//       final bw = tp2.width + padH * 2;
//       final bh = tp2.height + padV * 2;
//       double bx = tp.dx - bw / 2;
//       bx = bx.clamp(4.0, size.width - bw - 4);
//       final by = tp.dy - bh - 10;

//       final rrect = RRect.fromRectAndRadius(
//         Rect.fromLTWH(bx, by, bw, bh),
//         const Radius.circular(7),
//       );
//       canvas.drawRRect(rrect, Paint()..color = c.primary);
//       tp2.paint(canvas, Offset(bx + padH, by + padV));
//     }
//   }

//   @override
//   bool shouldRepaint(_LinePainter o) =>
//       o.anim != anim || o.c.dark != c.dark || o.touchIndex != touchIndex;
// }

// // ── Donut Widget ───────────────────────────────

// class _DonutWidget extends StatelessWidget {
//   final Map<String, int> data;
//   final double anim;
//   final int total;
//   final _C c;
//   const _DonutWidget({
//     required this.data,
//     required this.anim,
//     required this.total,
//     required this.c,
//   });

//   @override
//   Widget build(BuildContext context) => Center(
//     child: SizedBox(
//       width: 100,
//       height: 100,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           CustomPaint(
//             size: const Size(100, 100),
//             painter: _DonutPainter(data: data, anim: anim, c: c),
//           ),
//           Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 '$total',
//                 style: GoogleFonts.dmMono(
//                   fontSize: 20,
//                   fontWeight: FontWeight.w700,
//                   color: c.primary,
//                   letterSpacing: -1,
//                 ),
//               ),
//               Text(
//                 'total',
//                 style: GoogleFonts.dmMono(fontSize: 9, color: c.tertiary),
//               ),
//             ],
//           ),
//         ],
//       ),
//     ),
//   );
// }

// class _DonutPainter extends CustomPainter {
//   final Map<String, int> data;
//   final double anim;
//   final _C c;
//   const _DonutPainter({
//     required this.data,
//     required this.anim,
//     required this.c,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     final total = data.values.fold(0, (a, b) => a + b).toDouble();
//     if (total == 0) return;
//     final center = Offset(size.width / 2, size.height / 2);
//     const sw = 12.0;
//     final r = size.width / 2 - sw / 2;

//     canvas.drawCircle(
//       center,
//       r,
//       Paint()
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = sw
//         ..color = c.border,
//     );

//     final shades = [c.primary, c.secondary, c.tertiary, c.muted];
//     double start = -pi / 2;
//     int idx = 0;
//     for (final e in data.entries) {
//       final sweep = (e.value / total) * 2 * pi * anim;
//       canvas.drawArc(
//         Rect.fromCircle(center: center, radius: r),
//         start,
//         sweep,
//         false,
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = sw
//           ..color = shades[idx % shades.length]
//           ..strokeCap = StrokeCap.butt,
//       );
//       start += (e.value / total) * 2 * pi;
//       idx++;
//     }
//   }

//   @override
//   bool shouldRepaint(_DonutPainter o) => o.anim != anim || o.c.dark != c.dark;
// }

// // ── Legend Item ────────────────────────────────

// class _LegendItem extends StatelessWidget {
//   final String label;
//   final int count, total;
//   final Color shade;
//   final _C c;
//   const _LegendItem({
//     required this.label,
//     required this.count,
//     required this.total,
//     required this.shade,
//     required this.c,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final pct = total == 0 ? '0' : (count / total * 100).toStringAsFixed(0);
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 5),
//       child: Row(
//         children: [
//           Container(
//             width: 6,
//             height: 6,
//             decoration: BoxDecoration(
//               color: shade,
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),
//           const SizedBox(width: 7),
//           Expanded(
//             child: Text(
//               label,
//               style: GoogleFonts.dmMono(fontSize: 10, color: c.secondary),
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           Text(
//             '$pct%',
//             style: GoogleFonts.dmMono(fontSize: 10, color: c.tertiary),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Conf Bar ───────────────────────────────────

// class _ConfBar extends StatelessWidget {
//   final String label;
//   final double value;
//   final AnimationController ctrl;
//   final _C c;
//   const _ConfBar({
//     required this.label,
//     required this.value,
//     required this.ctrl,
//     required this.c,
//   });

//   @override
//   Widget build(BuildContext context) => Padding(
//     padding: const EdgeInsets.only(bottom: 14),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Expanded(
//               child: Text(
//                 label,
//                 style: GoogleFonts.dmMono(fontSize: 10, color: c.secondary),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//             Text(
//               '${(value * 100).toStringAsFixed(1)}%',
//               style: GoogleFonts.dmMono(
//                 fontSize: 11,
//                 color: c.primary,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 6),
//         ClipRRect(
//           borderRadius: BorderRadius.circular(3),
//           child: Stack(
//             children: [
//               Container(height: 4, color: c.surface3),
//               AnimatedBuilder(
//                 animation: ctrl,
//                 builder: (_, _) => FractionallySizedBox(
//                   widthFactor: value * ctrl.value,
//                   child: Container(
//                     height: 4,
//                     decoration: BoxDecoration(
//                       color: c.bar,
//                       borderRadius: BorderRadius.circular(3),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ── Heatmap Widget ─────────────────────────────

// class _HeatmapWidget extends StatefulWidget {
//   final List<double> heat;
//   final double anim;
//   final _C c;
//   const _HeatmapWidget({
//     required this.heat,
//     required this.anim,
//     required this.c,
//   });

//   @override
//   State<_HeatmapWidget> createState() => _HeatmapWidgetState();
// }

// class _HeatmapWidgetState extends State<_HeatmapWidget> {
//   int? _tapped;

//   @override
//   Widget build(BuildContext context) {
//     final c = widget.c;
//     // Use Stack so the tooltip overlays above without affecting layout
//     return SizedBox(
//       height: 30,
//       child: Stack(
//         clipBehavior: Clip.none,
//         children: [
//           // Cells row
//           Row(
//             children: List.generate(24, (i) {
//               final v = widget.heat[i] * widget.anim;
//               final active = _tapped == i;
//               return Expanded(
//                 child: GestureDetector(
//                   behavior: HitTestBehavior.opaque,
//                   onTapDown: (_) => setState(() => _tapped = i),
//                   onTapUp: (_) => setState(() => _tapped = null),
//                   onTapCancel: () => setState(() => _tapped = null),
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 1),
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 100),
//                       height: 30,
//                       decoration: BoxDecoration(
//                         color: active
//                             ? c.primary
//                             : Color.lerp(c.surface3, c.bar, v),
//                         borderRadius: BorderRadius.circular(3),
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//             }),
//           ),
//           // Tooltip overlay — positioned above tapped cell, never affects layout
//           if (_tapped != null)
//             LayoutBuilder(
//               builder: (context, constraints) {
//                 const cellCount = 24;
//                 final cellW = constraints.maxWidth / cellCount;
//                 final idx = _tapped!;
//                 // Center of the tapped cell
//                 final cx = (idx + 0.5) * cellW;
//                 const tipW = 148.0;
//                 // Clamp so tooltip stays within widget bounds
//                 final tipX = (cx - tipW / 2).clamp(
//                   0.0,
//                   constraints.maxWidth - tipW,
//                 );
//                 return Positioned(
//                   bottom: 36, // sits above the cells
//                   left: tipX,
//                   child: Material(
//                     color: Colors.transparent,
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Container(
//                           width: tipW,
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 10,
//                             vertical: 6,
//                           ),
//                           decoration: BoxDecoration(
//                             color: c.primary,
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Text(
//                             '${_tapped!}:00–${_tapped! + 1}:00  ${(widget.heat[_tapped!] * 100).toStringAsFixed(0)}% activity',
//                             textAlign: TextAlign.center,
//                             style: GoogleFonts.dmMono(
//                               fontSize: 9,
//                               fontWeight: FontWeight.w700,
//                               color: c.bg,
//                             ),
//                           ),
//                         ),
//                         // Arrow pointing down to the cell
//                         CustomPaint(
//                           size: const Size(8, 4),
//                           painter: _ArrowPainter(c.primary),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//         ],
//       ),
//     );
//   }
// }

// // ── Detectable Row ─────────────────────────────

// class _DetectableRow extends StatefulWidget {
//   final Detectable item;
//   final int rank, maxViews;
//   final AnimationController ctrl;
//   final _C c;
//   final Duration delay;
//   const _DetectableRow({
//     required this.item,
//     required this.rank,
//     required this.maxViews,
//     required this.ctrl,
//     required this.c,
//     required this.delay,
//   });

//   @override
//   State<_DetectableRow> createState() => _DetectableRowState();
// }

// class _DetectableRowState extends State<_DetectableRow>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _fadeCtrl;
//   late final Animation<double> _f;

//   @override
//   void initState() {
//     super.initState();
//     _fadeCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 380),
//     );
//     _f = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//     Future.delayed(widget.delay + const Duration(milliseconds: 400), () {
//       if (mounted) _fadeCtrl.forward();
//     });
//   }

//   @override
//   void dispose() {
//     _fadeCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final c = widget.c;
//     final pct = widget.maxViews == 0
//         ? 0.0
//         : widget.item.views.length / widget.maxViews;
//     return AnimatedBuilder(
//       animation: _f,
//       builder: (_, child) => Opacity(opacity: _f.value, child: child),
//       child: Padding(
//         padding: const EdgeInsets.only(bottom: 12),
//         child: Row(
//           children: [
//             SizedBox(
//               width: 22,
//               child: Text(
//                 '#${widget.rank}',
//                 style: GoogleFonts.dmMono(fontSize: 10, color: c.tertiary),
//               ),
//             ),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           widget.item.name,
//                           style: GoogleFonts.dmMono(
//                             fontSize: 11,
//                             color: c.primary,
//                             fontWeight: FontWeight.w600,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                       Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(
//                             Icons.visibility_outlined,
//                             size: 9,
//                             color: c.muted,
//                           ),
//                           const SizedBox(width: 3),
//                           Text(
//                             '${widget.item.views.length}',
//                             style: GoogleFonts.dmMono(
//                               fontSize: 10,
//                               color: c.secondary,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Icon(
//                             Icons.favorite_border_rounded,
//                             size: 9,
//                             color: c.muted,
//                           ),
//                           const SizedBox(width: 3),
//                           Text(
//                             '${widget.item.likes.length}',
//                             style: GoogleFonts.dmMono(
//                               fontSize: 10,
//                               color: c.secondary,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 5),
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(3),
//                     child: Stack(
//                       children: [
//                         Container(height: 3, color: c.surface3),
//                         AnimatedBuilder(
//                           animation: widget.ctrl,
//                           builder: (_, _) => FractionallySizedBox(
//                             widthFactor: pct * widget.ctrl.value,
//                             child: Container(
//                               height: 3,
//                               color: widget.rank == 1 ? c.bar : c.tertiary,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ── Leader Row ─────────────────────────────────

// class _LeaderRow extends StatefulWidget {
//   final int rank, count, maxCount;
//   final String name;
//   final AnimationController ctrl;
//   final _C c;
//   final Duration delay;
//   const _LeaderRow({
//     required this.rank,
//     required this.name,
//     required this.count,
//     required this.maxCount,
//     required this.ctrl,
//     required this.c,
//     required this.delay,
//   });

//   @override
//   State<_LeaderRow> createState() => _LeaderRowState();
// }

// class _LeaderRowState extends State<_LeaderRow>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _fadeCtrl;
//   late final Animation<double> _f;

//   @override
//   void initState() {
//     super.initState();
//     _fadeCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 380),
//     );
//     _f = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//     Future.delayed(widget.delay + const Duration(milliseconds: 400), () {
//       if (mounted) _fadeCtrl.forward();
//     });
//   }

//   @override
//   void dispose() {
//     _fadeCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final c = widget.c;
//     final pct = widget.maxCount == 0 ? 0.0 : widget.count / widget.maxCount;
//     return AnimatedBuilder(
//       animation: _f,
//       builder: (_, child) => Opacity(opacity: _f.value, child: child),
//       child: Padding(
//         padding: const EdgeInsets.only(bottom: 12),
//         child: Row(
//           children: [
//             SizedBox(
//               width: 22,
//               child: Text(
//                 '#${widget.rank}',
//                 style: GoogleFonts.dmMono(fontSize: 10, color: c.tertiary),
//               ),
//             ),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           widget.name,
//                           style: GoogleFonts.dmMono(
//                             fontSize: 11,
//                             color: c.primary,
//                             fontWeight: FontWeight.w600,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                       Text(
//                         '${widget.count}',
//                         style: GoogleFonts.dmMono(
//                           fontSize: 11,
//                           color: c.secondary,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 5),
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(3),
//                     child: Stack(
//                       children: [
//                         Container(height: 3, color: c.surface3),
//                         AnimatedBuilder(
//                           animation: widget.ctrl,
//                           builder: (_, _) => FractionallySizedBox(
//                             widthFactor: pct * widget.ctrl.value,
//                             child: Container(
//                               height: 3,
//                               color: widget.rank == 1 ? c.bar : c.tertiary,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ── Det Row ────────────────────────────────────

// class _DetRow extends StatefulWidget {
//   final DetectionEntity det;
//   final AppUser user;
//   final Duration delay;
//   final AnimationController parent;
//   final _C c;
//   const _DetRow({
//     required this.det,
//     required this.user,
//     required this.c,
//     required this.delay,
//     required this.parent,
//   });

//   @override
//   State<_DetRow> createState() => _DetRowState();
// }

// class _DetRowState extends State<_DetRow> with SingleTickerProviderStateMixin {
//   late final AnimationController _ctrl;
//   late final Animation<double> _f, _s;

//   @override
//   void initState() {
//     super.initState();
//     _ctrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 420),
//     );
//     _f = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
//     _s = Tween<double>(
//       begin: 10,
//       end: 0,
//     ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
//     Future.delayed(widget.delay + const Duration(milliseconds: 700), () {
//       if (mounted) _ctrl.forward();
//     });
//   }

//   @override
//   void dispose() {
//     _ctrl.dispose();
//     super.dispose();
//   }

//   String _rel(DateTime dt) {
//     final now = DateTime.now();
//     final diff = DateTime(
//       now.year,
//       now.month,
//       now.day,
//     ).difference(DateTime(dt.year, dt.month, dt.day)).inDays;
//     if (diff == 0) return 'Today';
//     if (diff == 1) return 'Yesterday';
//     if (diff < 7) return '${diff}d ago';
//     if (diff < 30) return '${(diff / 7).floor()}w ago';
//     return '${(diff / 30).floor()}mo ago';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final c = widget.c;
//     return AnimatedBuilder(
//       animation: _ctrl,
//       builder: (_, child) => Opacity(
//         opacity: _f.value,
//         child: Transform.translate(offset: Offset(0, _s.value), child: child),
//       ),
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//         decoration: BoxDecoration(
//           color: c.surface2,
//           borderRadius: BorderRadius.circular(13),
//           border: Border.all(color: c.border),
//         ),
//         child: Row(
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: widget.det.imageUrl.isNotEmpty
//                   ? Image.network(
//                       widget.det.imageUrl,
//                       width: 32,
//                       height: 32,
//                       fit: BoxFit.cover,
//                       errorBuilder: (_, _, _) => Container(
//                         width: 32,
//                         height: 32,
//                         color: c.surface3,
//                         child: Icon(
//                           Icons.image_outlined,
//                           size: 13,
//                           color: c.muted,
//                         ),
//                       ),
//                     )
//                   : Container(
//                       width: 32,
//                       height: 32,
//                       color: c.surface3,
//                       child: Icon(
//                         Icons.image_outlined,
//                         size: 13,
//                         color: c.muted,
//                       ),
//                     ),
//             ),
//             const SizedBox(width: 11),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Row(
//                     children: [
//                       Container(
//                         width: 5,
//                         height: 5,
//                         decoration: BoxDecoration(
//                           color: c.classShade(widget.det.className),
//                           borderRadius: BorderRadius.circular(2),
//                         ),
//                       ),
//                       const SizedBox(width: 5),
//                       Expanded(
//                         child: Text(
//                           widget.det.className,
//                           style: GoogleFonts.dmMono(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                             color: c.primary,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 1),
//                   Text(
//                     widget.user.name ?? widget.user.email,
//                     style: GoogleFonts.dmMono(fontSize: 10, color: c.tertiary),
//                   ),
//                 ],
//               ),
//             ),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   '${(widget.det.confidence * 100).toStringAsFixed(1)}%',
//                   style: GoogleFonts.dmMono(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                     color: c.primary,
//                   ),
//                 ),
//                 Text(
//                   _rel(widget.det.detectedAt),
//                   style: GoogleFonts.dmMono(fontSize: 9, color: c.muted),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// ignore_for_file: deprecated_member_use, unused_element
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dos_insect_app/app/features/admin/detectable/domain/entities/detectable.dart';
import 'package:dos_insect_app/app/features/admin/detectable/data/models/admin_detectable_model.dart';
import 'package:dos_insect_app/app/features/auth/domain/entities/app_user.dart';

// ─────────────────────────────────────────────
// DETECTION ENTITY
// ─────────────────────────────────────────────

class DetectionEntity {
  final String id;
  final String className;
  final double confidence;
  final DateTime detectedAt;
  final String imageUrl;
  final int totalResults;
  final String userId;
  final Map<String, dynamic>? metadata;
  final List<Map<String, dynamic>> results;

  const DetectionEntity({
    required this.id,
    required this.className,
    required this.confidence,
    required this.detectedAt,
    required this.imageUrl,
    required this.totalResults,
    required this.userId,
    this.metadata,
    this.results = const [],
  });

  factory DetectionEntity.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DetectionEntity(
      id: doc.id,
      className: data['className'] as String? ?? 'Unknown',
      confidence: (data['confidence'] as num?)?.toDouble() ?? 0.0,
      detectedAt:
          (data['detectedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      imageUrl: data['imageUrl'] as String? ?? '',
      totalResults: (data['totalResults'] as num?)?.toInt() ?? 0,
      userId: data['userId'] as String? ?? '',
      metadata: data['metadata'] as Map<String, dynamic>?,
      results: (data['results'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────
// COLOR THEME
// ─────────────────────────────────────────────

class _C {
  final bool dark;
  const _C(this.dark);

  factory _C.of(BuildContext context) =>
      _C(Theme.of(context).brightness == Brightness.dark);

  Color get bg => dark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F5);
  Color get surface =>
      dark ? const Color(0xFF141414) : const Color(0xFFFFFFFF);
  Color get surface2 =>
      dark ? const Color(0xFF1E1E1E) : const Color(0xFFF0F0F0);
  Color get surface3 =>
      dark ? const Color(0xFF282828) : const Color(0xFFE4E4E4);
  Color get border =>
      dark ? const Color(0xFF2A2A2A) : const Color(0xFFDDDDDD);
  Color get primary =>
      dark ? const Color(0xFFFFFFFF) : const Color(0xFF0A0A0A);
  Color get secondary =>
      dark ? const Color(0xFFB0B0B0) : const Color(0xFF444444);
  Color get tertiary =>
      dark ? const Color(0xFF707070) : const Color(0xFF888888);
  Color get muted =>
      dark ? const Color(0xFF404040) : const Color(0xFFBBBBBB);
  Color get bar => dark ? const Color(0xFFFFFFFF) : const Color(0xFF111111);
  Color get barBg =>
      dark ? const Color(0xFF2A2A2A) : const Color(0xFFE0E0E0);
  Color get lineFill =>
      dark ? const Color(0xFF3A3A3A) : const Color(0xFFCCCCCC);
  Color get dot => dark ? const Color(0xFFFFFFFF) : const Color(0xFF111111);

  Color classShade(String name) {
    final lower = name.toLowerCase();
    if (dark) {
      if (lower.contains('ripe') && !lower.contains('unripe')) {
        return const Color(0xFFFFFFFF);
      }
      if (lower.contains('unripe')) return const Color(0xFFB0B0B0);
      if (lower.contains('overripe') ||
          lower.contains('rot') ||
          lower.contains('spoil')) {
        return const Color(0xFF707070);
      }
      return const Color(0xFF404040);
    } else {
      if (lower.contains('ripe') && !lower.contains('unripe')) {
        return const Color(0xFF111111);
      }
      if (lower.contains('unripe')) return const Color(0xFF555555);
      if (lower.contains('overripe') ||
          lower.contains('rot') ||
          lower.contains('spoil')) {
        return const Color(0xFF888888);
      }
      return const Color(0xFFBBBBBB);
    }
  }
}

// ─────────────────────────────────────────────
// ADMIN DASHBOARD PAGE
// ─────────────────────────────────────────────

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage>
    with TickerProviderStateMixin {
  late final AnimationController _masterCtrl;
  late final AnimationController _chartCtrl;
  late final AnimationController _lineCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _fadeIn;
  late final Animation<double> _slideUp;
  late final Animation<double> _chartAnim;
  late final Animation<double> _lineAnim;
  late final Animation<double> _pulseAnim;

  int _tab = 0;
  bool _loading = true;
  String? _error;

  List<DetectionEntity> _detections = [];
  List<AppUser> _users = [];
  List<Detectable> _detectables = [];

  @override
  void initState() {
    super.initState();

    _masterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _chartCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _lineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _fadeIn = CurvedAnimation(parent: _masterCtrl, curve: Curves.easeOut);
    _slideUp = Tween<double>(begin: 20, end: 0).animate(
      CurvedAnimation(parent: _masterCtrl, curve: Curves.easeOutCubic),
    );
    _chartAnim =
        CurvedAnimation(parent: _chartCtrl, curve: Curves.easeOutExpo);
    _lineAnim =
        CurvedAnimation(parent: _lineCtrl, curve: Curves.easeOutCubic);
    _pulseAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    _masterCtrl.reset();
    _chartCtrl.reset();
    _lineCtrl.reset();

    try {
      final fs = FirebaseFirestore.instance;
      final results = await Future.wait([
        fs
            .collection('detections')
            .orderBy('detectedAt', descending: true)
            .get(),
        fs.collection('users').get(),
        fs.collection('detectables').get(),
      ]);

      final detSnap = results[0] as QuerySnapshot;
      final usersSnap = results[1] as QuerySnapshot;
      final detectablesSnap = results[2] as QuerySnapshot;

      if (!mounted) return;
      setState(() {
        _detections = detSnap.docs
            .map((d) => DetectionEntity.fromFirestore(d))
            .toList();
        _users = usersSnap.docs
            .map((d) => AppUser.fromJson(d.data() as Map<String, dynamic>))
            .toList();
        _detectables = detectablesSnap.docs
            .map(
              (d) => DetectableModel.fromJson(
                d.data() as Map<String, dynamic>,
              ),
            )
            .toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }

    await Future.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;
    _masterCtrl.forward();
    _chartCtrl.forward();
    _lineCtrl.forward();
  }

  // KEY FIX: _switchTab re-runs chart animations from 0 every time
  // so all graph widgets redraw with the new filtered dataset.
  void _switchTab(int index) {
    if (_tab == index) return;
    setState(() => _tab = index);
    _chartCtrl.forward(from: 0);
    _lineCtrl.forward(from: 0);
  }

  @override
  void dispose() {
    _masterCtrl.dispose();
    _chartCtrl.dispose();
    _lineCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  // ── Computed — all properties use _filtered ──

  /// Single source of truth: all filter logic lives here.
  List<DetectionEntity> get _filtered {
    final now = DateTime.now();
    switch (_tab) {
      case 1: // This Week
        final weekAgo = now.subtract(const Duration(days: 7));
        return _detections
            .where((d) => d.detectedAt.isAfter(weekAgo))
            .toList();
      case 2: // Today
        return _detections
            .where(
              (d) =>
                  d.detectedAt.year == now.year &&
                  d.detectedAt.month == now.month &&
                  d.detectedAt.day == now.day,
            )
            .toList();
      default: // All Time
        return _detections;
    }
  }

  int get total => _filtered.length;

  double get avgConf => _filtered.isEmpty
      ? 0.0
      : _filtered.fold(0.0, (s, d) => s + d.confidence) / _filtered.length;

  int get ripeCount => _filtered.where((d) {
        final lower = d.className.toLowerCase();
        return lower.contains('ripe') && !lower.contains('unripe');
      }).length;

  Map<String, int> get classCounts {
    final m = <String, int>{};
    for (final d in _filtered) {
      m[d.className] = (m[d.className] ?? 0) + 1;
    }
    final sorted = m.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  Map<String, double> get avgConfByClass {
    final cnt = <String, int>{};
    final sum = <String, double>{};
    for (final d in _filtered) {
      cnt[d.className] = (cnt[d.className] ?? 0) + 1;
      sum[d.className] = (sum[d.className] ?? 0) + d.confidence;
    }
    final result = sum.map((k, v) => MapEntry(k, v / cnt[k]!));
    final sorted = result.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted.take(5));
  }

  // Bar chart: shows last 7 days bucketed, sourced from _filtered
  List<int> get weeklyData {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      return _filtered
          .where(
            (d) =>
                d.detectedAt.year == day.year &&
                d.detectedAt.month == day.month &&
                d.detectedAt.day == day.day,
          )
          .length;
    });
  }

  // Line chart: 30-day trend, sourced from _filtered
  List<double> get normalizedMonthTrend {
    final now = DateTime.now();
    final raw = List.generate(30, (i) {
      final day = now.subtract(Duration(days: 29 - i));
      return _filtered
          .where(
            (d) =>
                d.detectedAt.year == day.year &&
                d.detectedAt.month == day.month &&
                d.detectedAt.day == day.day,
          )
          .length
          .toDouble();
    });
    final mx = raw.isEmpty ? 1.0 : raw.reduce(max);
    return mx == 0 ? raw : raw.map((v) => v / mx).toList();
  }

  List<double> get hourlyHeat {
    final h = List.filled(24, 0.0);
    for (final d in _filtered) {
      h[d.detectedAt.hour] += 1;
    }
    final mx = h.reduce(max);
    return mx == 0 ? h : h.map((v) => v / mx).toList();
  }

  Map<String, int> get perUser {
    final m = <String, int>{};
    for (final d in _filtered) {
      final u = _users.firstWhere(
        (u) => u.uid == d.userId,
        orElse: () => AppUser(uid: '', email: '', name: 'Unknown'),
      );
      final label = u.name ?? u.email;
      m[label] = (m[label] ?? 0) + 1;
    }
    final sorted = m.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  // Recent list also respects filter
  List<DetectionEntity> get filteredRecent {
    return [..._filtered]
      ..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
  }

  // List<Detectable> get sortedDetectables {
  //   return [..._detectables]
  //     ..sort((a, b) => b.views.length.compareTo(a.views.length));
  // }

  String get _dateLabel {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return 'Ripeness Detection · ${months[now.month - 1]} ${now.year}';
  }

  String get _tabLabel {
    switch (_tab) {
      case 1:
        return 'this week';
      case 2:
        return 'today';
      default:
        return 'all time';
    }
  }

  // ── Build ─────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final c = _C.of(context);

    if (_loading) {
      return Scaffold(
        backgroundColor: c.bg,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.primary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Loading analytics...',
                style: GoogleFonts.dmMono(fontSize: 12, color: c.tertiary),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.bg,
      body: AnimatedBuilder(
        animation: _masterCtrl,
        builder: (_, child) => Opacity(
          opacity: _fadeIn.value,
          child: Transform.translate(
            offset: Offset(0, _slideUp.value),
            child: child,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _gap(24),
              _buildHeader(c),
              if (_error != null) ...[_gap(8), _buildErrorBanner(c)],
              _gap(20),
              _buildStatCards(c),
              _gap(20),
              _buildTabRow(c),
              _gap(16),
              _buildBarChart(c),
              _gap(12),
              _buildLineChart(c),
              _gap(12),
              _buildDonutAndConf(c),
              _gap(12),
              _buildLeaderboard(c),
              _gap(12),
              _buildRecentDetections(c),
              _gap(32),
            ],
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _gap(double h) =>
      SliverToBoxAdapter(child: SizedBox(height: h));

  // ── Error Banner ─────────────────────────────────
  SliverToBoxAdapter _buildErrorBanner(_C c) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _TapCard(
            c: c,
            onTap: _loadData,
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    size: 13, color: c.tertiary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Failed to load data. Tap to retry.',
                    style: GoogleFonts.dmMono(
                        fontSize: 10, color: c.tertiary),
                  ),
                ),
                Icon(Icons.refresh_rounded, size: 13, color: c.muted),
              ],
            ),
          ),
        ),
      );

  // ── Header ───────────────────────────────────────
  SliverToBoxAdapter _buildHeader(_C c) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Analytics',
                    style: GoogleFonts.dmMono(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: c.primary,
                      letterSpacing: -1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _dateLabel,
                    style: GoogleFonts.dmMono(
                        fontSize: 11, color: c.tertiary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, _) => GestureDetector(
                onTap: _loadData,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: c.border.withOpacity(_pulseAnim.value),
                    ),
                  ),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: c.tertiary,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Stat Cards ───────────────────────────────────
  SliverToBoxAdapter _buildStatCards(_C c) {
    final activeCount =
        _detectables.where((d) => d.isActiveForDetection).length;
    final regularUsers =
        _users.where((u) => u.role?.name == 'user').length;

    final items = [
      _CD('Users', '$regularUsers', '$regularUsers', Icons.group),
      _CD(
        'Detections',
        '$total',
        _tabLabel,
        Icons.document_scanner_outlined,
      ),
      _CD(
        'Avg Conf.',
        '${(avgConf * 100).toStringAsFixed(1)}%',
        'avg',
        Icons.analytics_outlined,
      ),
      _CD(
        'Detectables',
        '${_detectables.length}',
        '$activeCount active',
        Icons.category_outlined,
      ),
    ];
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 112,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (_, i) => _StatCard(
            data: items[i],
            c: c,
            delay: Duration(milliseconds: 80 * i),
          ),
        ),
      ),
    );
  }

  // ── Tab Row ──────────────────────────────────────
  SliverToBoxAdapter _buildTabRow(_C c) {
    const tabs = ['All Time', 'This Week', 'Today'];
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: List.generate(tabs.length, (i) {
            final on = _tab == i;
            return GestureDetector(
              onTap: () => _switchTab(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: on ? c.primary : c.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: on ? c.primary : c.border),
                ),
                child: Text(
                  tabs[i],
                  style: GoogleFonts.dmMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: on ? c.bg : c.tertiary,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ── Bar Chart ────────────────────────────────────
  SliverToBoxAdapter _buildBarChart(_C c) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _TapCard(
            c: c,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _DashCardHeader(
                  c: c,
                  title: 'Detections / Day',
                  sub: _tab == 2 ? 'Today' : 'Last 7 days',
                ),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: _chartAnim,
                  builder: (_, _) => _BarWidget(
                    data: weeklyData,
                    anim: _chartAnim.value,
                    c: c,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  // ── Line Chart ───────────────────────────────────
  SliverToBoxAdapter _buildLineChart(_C c) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _TapCard(
            c: c,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _DashCardHeader(
                  c: c,
                  title: '30-Day Trend',
                  sub: _tab == 2
                      ? 'Today'
                      : _tab == 1
                          ? 'This week'
                          : 'Volume',
                ),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: _lineAnim,
                  builder: (_, _) => _LineWidget(
                    data: normalizedMonthTrend,
                    anim: _lineAnim.value,
                    c: c,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  // ── Donut + Confidence ───────────────────────────
  SliverToBoxAdapter _buildDonutAndConf(_C c) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _TapCard(
                    c: c,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _DashCardHeader(
                            c: c, title: 'Classes', sub: 'Split'),
                        const SizedBox(height: 14),
                        AnimatedBuilder(
                          animation: _chartAnim,
                          builder: (_, _) => _DonutWidget(
                            data: classCounts,
                            anim: _chartAnim.value,
                            total: total,
                            c: c,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (classCounts.isEmpty)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 8),
                            child: Center(
                              child: Text(
                                'No data',
                                style: GoogleFonts.dmMono(
                                    fontSize: 11, color: c.muted),
                              ),
                            ),
                          )
                        else
                          ...classCounts.entries.map(
                            (e) => _LegendItem(
                              label: e.key,
                              count: e.value,
                              total: total,
                              shade: c.classShade(e.key),
                              c: c,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TapCard(
                    c: c,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _DashCardHeader(
                            c: c, title: 'Confidence', sub: 'Avg'),
                        const SizedBox(height: 14),
                        if (avgConfByClass.isEmpty)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: Text(
                                'No data',
                                style: GoogleFonts.dmMono(
                                    fontSize: 11, color: c.muted),
                              ),
                            ),
                          )
                        else
                          ...avgConfByClass.entries.map(
                            (e) => _ConfBar(
                              label: e.key,
                              value: e.value,
                              ctrl: _chartCtrl,
                              c: c,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  // ── Leaderboard ──────────────────────────────────
  SliverToBoxAdapter _buildLeaderboard(_C c) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _TapCard(
            c: c,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _DashCardHeader(
                    c: c, title: 'Top Users', sub: 'By detection count'),
                const SizedBox(height: 14),
                if (perUser.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'No data for this period',
                        style: GoogleFonts.dmMono(
                            fontSize: 11, color: c.muted),
                      ),
                    ),
                  )
                else
                  ...perUser.entries.toList().asMap().entries.map(
                        (e) => _LeaderRow(
                          rank: e.key + 1,
                          name: e.value.key,
                          count: e.value.value,
                          maxCount: perUser.values.first,
                          ctrl: _chartCtrl,
                          c: c,
                          delay: Duration(milliseconds: 80 * e.key),
                        ),
                      ),
              ],
            ),
          ),
        ),
      );

  // ── Recent Detections ────────────────────────────
  SliverToBoxAdapter _buildRecentDetections(_C c) {
    final recent = filteredRecent; // respects active tab
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _TapCard(
          c: c,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent',
                    style: GoogleFonts.dmMono(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.primary,
                    ),
                  ),
                  Text(
                    '${recent.length} result${recent.length == 1 ? '' : 's'}',
                    style: GoogleFonts.dmMono(
                        fontSize: 11, color: c.muted),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (recent.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No detections for this period',
                      style: GoogleFonts.dmMono(
                          fontSize: 11, color: c.muted),
                    ),
                  ),
                )
              else
                ...recent.take(6).toList().asMap().entries.map((e) {
                  final det = e.value;
                  final user = _users.firstWhere(
                    (u) => u.uid == det.userId,
                    orElse: () =>
                        AppUser(uid: '', email: '', name: 'Unknown'),
                  );
                  return _DetRow(
                    det: det,
                    user: user,
                    c: c,
                    delay: Duration(milliseconds: 70 * e.key),
                    parent: _masterCtrl,
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// DASH CARD
// ─────────────────────────────────────────────

class _TapCard extends StatelessWidget {
  final Widget child;
  final _C c;
  final VoidCallback? onTap;

  const _TapCard({required this.child, required this.c, this.onTap});

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
        boxShadow: c.dark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: child,
    );
    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }
    return card;
  }
}

// ─────────────────────────────────────────────
// SHARED WIDGETS
// ─────────────────────────────────────────────

class _DashCardHeader extends StatelessWidget {
  final String title, sub;
  final _C c;
  const _DashCardHeader({
    required this.title,
    required this.sub,
    required this.c,
  });

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.dmMono(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.primary,
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: c.surface2,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              sub,
              style: GoogleFonts.dmMono(fontSize: 10, color: c.tertiary),
            ),
          ),
        ],
      );
}

class _CD {
  final String label, value, badge;
  final IconData icon;
  const _CD(this.label, this.value, this.badge, this.icon);
}

// ── Stat Card ──────────────────────────────────

class _StatCard extends StatefulWidget {
  final _CD data;
  final _C c;
  final Duration delay;
  const _StatCard(
      {required this.data, required this.c, required this.delay});

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final Animation<double> _f, _s;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _f = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut);
    _s = Tween<double>(begin: 14, end: 0).animate(
      CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOutCubic),
    );
    Future.delayed(widget.delay, () {
      if (mounted) _enterCtrl.forward();
    });
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return AnimatedBuilder(
      animation: _enterCtrl,
      builder: (_, child) => Opacity(
        opacity: _f.value,
        child: Transform.translate(
            offset: Offset(0, _s.value), child: child),
      ),
      child: Container(
        width: 126,
        height: 112,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border),
          boxShadow: c.dark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: c.surface2,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(widget.data.icon,
                      size: 13, color: c.tertiary),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.surface3,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    widget.data.badge,
                    style: GoogleFonts.dmMono(
                      fontSize: 9,
                      color: c.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              widget.data.value,
              style: GoogleFonts.dmMono(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: c.primary,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.data.label,
              style: GoogleFonts.dmMono(fontSize: 10, color: c.tertiary),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bar Widget ─────────────────────────────────

class _BarWidget extends StatefulWidget {
  final List<int> data;
  final double anim;
  final _C c;
  const _BarWidget(
      {required this.data, required this.anim, required this.c});

  @override
  State<_BarWidget> createState() => _BarWidgetState();
}

class _BarWidgetState extends State<_BarWidget> {
  int? _tapped;

  @override
  Widget build(BuildContext context) {
    const daysShort = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const daysFull = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final c = widget.c;
    final mx =
        widget.data.isEmpty ? 1.0 : widget.data.reduce(max).toDouble();
    final peak = widget.data.isEmpty
        ? 0
        : widget.data.indexOf(widget.data.reduce(max));

    // Fixed zones: tooltip(36) + gap(2) + bar(84) + label(22) = 144
    return SizedBox(
      height: 144,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(widget.data.length, (i) {
          final pct = mx == 0 ? 0.0 : widget.data[i] / mx;
          final hi = i == peak && widget.data[i] > 0;
          final active = _tapped == i;
          final barH = (84 * pct * widget.anim).clamp(2.0, 84.0);

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => setState(() => _tapped = i),
              onTapUp: (_) => setState(() => _tapped = null),
              onTapCancel: () => setState(() => _tapped = null),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    // Fixed tooltip zone — 36px, never causes overflow
                    SizedBox(
                      height: 36,
                      child: active
                          ? Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.primary,
                                    borderRadius:
                                        BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${widget.data[i]}',
                                    style: GoogleFonts.dmMono(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: c.bg,
                                    ),
                                  ),
                                ),
                                CustomPaint(
                                  size: const Size(8, 4),
                                  painter: _ArrowPainter(c.primary),
                                ),
                              ],
                            )
                          : (hi
                              ? Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Text(
                                    '${widget.data[i]}',
                                    style: GoogleFonts.dmMono(
                                      fontSize: 9,
                                      color: c.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink()),
                    ),
                    const SizedBox(height: 2),
                    // Bar
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: double.infinity,
                      height: barH,
                      decoration: BoxDecoration(
                        color: active
                            ? c.primary
                            : (hi ? c.bar : c.barBg),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    // Label
                    SizedBox(
                      height: 22,
                      child: Center(
                        child: Text(
                          active ? daysFull[i] : daysShort[i],
                          style: GoogleFonts.dmMono(
                            fontSize: active ? 8 : 9,
                            color: active ? c.primary : c.muted,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Arrow Painter ──────────────────────────────

class _ArrowPainter extends CustomPainter {
  final Color color;
  const _ArrowPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ArrowPainter o) => o.color != color;
}

// ── User Pill ──────────────────────────────────

class _UserPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final _C c;
  const _UserPill(
      {required this.icon, required this.label, required this.c});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11, color: c.tertiary),
            const SizedBox(width: 5),
            Text(
              label,
              style:
                  GoogleFonts.dmMono(fontSize: 10, color: c.secondary),
            ),
          ],
        ),
      );
}

// ── Line Widget ────────────────────────────────

class _LineWidget extends StatefulWidget {
  final List<double> data;
  final double anim;
  final _C c;
  const _LineWidget({
    required this.data,
    required this.anim,
    required this.c,
  });

  @override
  State<_LineWidget> createState() => _LineWidgetState();
}

class _LineWidgetState extends State<_LineWidget> {
  int? _touchIndex;

  void _handleTouch(Offset local, Size size) {
    final n = widget.data.length;
    if (n == 0) return;
    final idx =
        ((local.dx / size.width) * (n - 1)).round().clamp(0, n - 1);
    setState(() {
      _touchIndex = idx;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, 100.0);
        return SizedBox(
          height: 100,
          width: double.infinity,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (d) => _handleTouch(d.localPosition, size),
            onPanUpdate: (d) => _handleTouch(d.localPosition, size),
            onPanEnd: (_) => setState(() => _touchIndex = null),
            onTapDown: (d) => _handleTouch(d.localPosition, size),
            onTapUp: (_) => setState(() => _touchIndex = null),
            onTapCancel: () => setState(() => _touchIndex = null),
            child: CustomPaint(
              size: size,
              painter: _LinePainter(
                data: widget.data,
                anim: widget.anim,
                c: c,
                touchIndex: _touchIndex,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> data;
  final double anim;
  final _C c;
  final int? touchIndex;
  const _LinePainter({
    required this.data,
    required this.anim,
    required this.c,
    this.touchIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final n = data.length;
    if (n < 2) return;
    final vis = (n * anim).round().clamp(2, n);
    final pts = List.generate(
      vis,
      (i) => Offset(
        i / (n - 1) * size.width,
        (1 - data[i]) * (size.height - 28) + 8,
      ),
    );

    // Gradient fill
    final fp = Path()..moveTo(pts.first.dx, size.height);
    for (final p in pts) {
      fp.lineTo(p.dx, p.dy);
    }
    fp.lineTo(pts.last.dx, size.height);
    fp.close();
    canvas.drawPath(
      fp,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            c.lineFill.withOpacity(0.7),
            c.lineFill.withOpacity(0),
          ],
        ).createShader(
          Rect.fromLTWH(0, 0, size.width, size.height),
        ),
    );

    // Smooth line
    final lp = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 1; i < pts.length; i++) {
      final cx = (pts[i - 1].dx + pts[i].dx) / 2;
      lp.cubicTo(
          cx, pts[i - 1].dy, cx, pts[i].dy, pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(
      lp,
      Paint()
        ..color = c.secondary
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // Tip dot
    canvas.drawCircle(
        pts.last, 6, Paint()..color = c.dot.withOpacity(0.15));
    canvas.drawCircle(pts.last, 3, Paint()..color = c.dot);

    // Touch crosshair + tooltip
    if (touchIndex != null && touchIndex! < vis) {
      final tp = pts[touchIndex!];

      // Dashed vertical line
      const dashH = 5.0;
      const gapH = 3.0;
      double dy = tp.dy + 8;
      final dashPaint = Paint()
        ..color = c.secondary.withOpacity(0.5)
        ..strokeWidth = 1.0;
      while (dy < size.height) {
        canvas.drawLine(
          Offset(tp.dx, dy),
          Offset(tp.dx, (dy + dashH).clamp(0.0, size.height)),
          dashPaint,
        );
        dy += dashH + gapH;
      }

      // Highlight dot
      canvas.drawCircle(
          tp, 8, Paint()..color = c.primary.withOpacity(0.15));
      canvas.drawCircle(tp, 4, Paint()..color = c.primary);
      canvas.drawCircle(
        tp,
        4,
        Paint()
          ..color = c.bg
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      // Tooltip bubble
      final rawVal = data[touchIndex!];
      final pctLabel = '${(rawVal * 100).toStringAsFixed(0)}%';
      final dayLabel = 'Day ${touchIndex! + 1}';
      final label = '$dayLabel · $pctLabel';

      final tp2 = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: c.bg,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            fontFamily: 'DM Mono',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      const padH = 8.0;
      const padV = 5.0;
      final bw = tp2.width + padH * 2;
      final bh = tp2.height + padV * 2;
      double bx = tp.dx - bw / 2;
      bx = bx.clamp(4.0, size.width - bw - 4);
      final by = tp.dy - bh - 10;

      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(bx, by, bw, bh),
        const Radius.circular(7),
      );
      canvas.drawRRect(rrect, Paint()..color = c.primary);
      tp2.paint(canvas, Offset(bx + padH, by + padV));
    }
  }

  @override
  bool shouldRepaint(_LinePainter o) =>
      o.anim != anim || o.c.dark != c.dark || o.touchIndex != touchIndex;
}

// ── Donut Widget ───────────────────────────────

class _DonutWidget extends StatelessWidget {
  final Map<String, int> data;
  final double anim;
  final int total;
  final _C c;
  const _DonutWidget({
    required this.data,
    required this.anim,
    required this.total,
    required this.c,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: SizedBox(
          width: 100,
          height: 100,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(100, 100),
                painter: _DonutPainter(data: data, anim: anim, c: c),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$total',
                    style: GoogleFonts.dmMono(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: c.primary,
                      letterSpacing: -1,
                    ),
                  ),
                  Text(
                    'total',
                    style: GoogleFonts.dmMono(
                        fontSize: 9, color: c.tertiary),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}

class _DonutPainter extends CustomPainter {
  final Map<String, int> data;
  final double anim;
  final _C c;
  const _DonutPainter({
    required this.data,
    required this.anim,
    required this.c,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = data.values.fold(0, (a, b) => a + b).toDouble();
    if (total == 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    const sw = 12.0;
    final r = size.width / 2 - sw / 2;

    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw
        ..color = c.border,
    );

    final shades = [c.primary, c.secondary, c.tertiary, c.muted];
    double start = -pi / 2;
    int idx = 0;
    for (final e in data.entries) {
      final sweep = (e.value / total) * 2 * pi * anim;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw
          ..color = shades[idx % shades.length]
          ..strokeCap = StrokeCap.butt,
      );
      start += (e.value / total) * 2 * pi;
      idx++;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter o) =>
      o.anim != anim || o.c.dark != c.dark;
}

// ── Legend Item ────────────────────────────────

class _LegendItem extends StatelessWidget {
  final String label;
  final int count, total;
  final Color shade;
  final _C c;
  const _LegendItem({
    required this.label,
    required this.count,
    required this.total,
    required this.shade,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    final pct =
        total == 0 ? '0' : (count / total * 100).toStringAsFixed(0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: shade,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              label,
              style:
                  GoogleFonts.dmMono(fontSize: 10, color: c.secondary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '$pct%',
            style: GoogleFonts.dmMono(fontSize: 10, color: c.tertiary),
          ),
        ],
      ),
    );
  }
}

// ── Conf Bar ───────────────────────────────────

class _ConfBar extends StatelessWidget {
  final String label;
  final double value;
  final AnimationController ctrl;
  final _C c;
  const _ConfBar({
    required this.label,
    required this.value,
    required this.ctrl,
    required this.c,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.dmMono(
                        fontSize: 10, color: c.secondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${(value * 100).toStringAsFixed(1)}%',
                  style: GoogleFonts.dmMono(
                    fontSize: 11,
                    color: c.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: Stack(
                children: [
                  Container(height: 4, color: c.surface3),
                  AnimatedBuilder(
                    animation: ctrl,
                    builder: (_, _) => FractionallySizedBox(
                      widthFactor: value * ctrl.value,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: c.bar,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

// ── Heatmap Widget ─────────────────────────────

class _HeatmapWidget extends StatefulWidget {
  final List<double> heat;
  final double anim;
  final _C c;
  const _HeatmapWidget({
    required this.heat,
    required this.anim,
    required this.c,
  });

  @override
  State<_HeatmapWidget> createState() => _HeatmapWidgetState();
}

class _HeatmapWidgetState extends State<_HeatmapWidget> {
  int? _tapped;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return SizedBox(
      height: 30,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            children: List.generate(24, (i) {
              final v = widget.heat[i] * widget.anim;
              final active = _tapped == i;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => setState(() => _tapped = i),
                  onTapUp: (_) => setState(() => _tapped = null),
                  onTapCancel: () => setState(() => _tapped = null),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      height: 30,
                      decoration: BoxDecoration(
                        color: active
                            ? c.primary
                            : Color.lerp(c.surface3, c.bar, v),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          if (_tapped != null)
            LayoutBuilder(
              builder: (context, constraints) {
                const cellCount = 24;
                final cellW = constraints.maxWidth / cellCount;
                final idx = _tapped!;
                final cx = (idx + 0.5) * cellW;
                const tipW = 148.0;
                final tipX = (cx - tipW / 2)
                    .clamp(0.0, constraints.maxWidth - tipW);
                return Positioned(
                  bottom: 36,
                  left: tipX,
                  child: Material(
                    color: Colors.transparent,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: tipW,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_tapped!}:00–${_tapped! + 1}:00  '
                            '${(widget.heat[_tapped!] * 100).toStringAsFixed(0)}% activity',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.dmMono(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: c.bg,
                            ),
                          ),
                        ),
                        CustomPaint(
                          size: const Size(8, 4),
                          painter: _ArrowPainter(c.primary),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ── Detectable Row ─────────────────────────────

class _DetectableRow extends StatefulWidget {
  final Detectable item;
  final int rank, maxViews;
  final AnimationController ctrl;
  final _C c;
  final Duration delay;
  const _DetectableRow({
    required this.item,
    required this.rank,
    required this.maxViews,
    required this.ctrl,
    required this.c,
    required this.delay,
  });

  @override
  State<_DetectableRow> createState() => _DetectableRowState();
}

class _DetectableRowState extends State<_DetectableRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _f;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _f = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    Future.delayed(
      widget.delay + const Duration(milliseconds: 400),
      () {
        if (mounted) _fadeCtrl.forward();
      },
    );
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return AnimatedBuilder(
      animation: _f,
      builder: (_, child) => Opacity(opacity: _f.value, child: child),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              child: Text(
                '#${widget.rank}',
                style: GoogleFonts.dmMono(
                    fontSize: 10, color: c.tertiary),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.item.name,
                          style: GoogleFonts.dmMono(
                            fontSize: 11,
                            color: c.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: Stack(
                      children: [
                        Container(height: 3, color: c.surface3),
                      ],
                    ),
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

// ── Leader Row ─────────────────────────────────

class _LeaderRow extends StatefulWidget {
  final int rank, count, maxCount;
  final String name;
  final AnimationController ctrl;
  final _C c;
  final Duration delay;
  const _LeaderRow({
    required this.rank,
    required this.name,
    required this.count,
    required this.maxCount,
    required this.ctrl,
    required this.c,
    required this.delay,
  });

  @override
  State<_LeaderRow> createState() => _LeaderRowState();
}

class _LeaderRowState extends State<_LeaderRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _f;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _f = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    Future.delayed(
      widget.delay + const Duration(milliseconds: 400),
      () {
        if (mounted) _fadeCtrl.forward();
      },
    );
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final pct =
        widget.maxCount == 0 ? 0.0 : widget.count / widget.maxCount;
    return AnimatedBuilder(
      animation: _f,
      builder: (_, child) => Opacity(opacity: _f.value, child: child),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              child: Text(
                '#${widget.rank}',
                style: GoogleFonts.dmMono(
                    fontSize: 10, color: c.tertiary),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.name,
                          style: GoogleFonts.dmMono(
                            fontSize: 11,
                            color: c.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${widget.count}',
                        style: GoogleFonts.dmMono(
                          fontSize: 11,
                          color: c.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: Stack(
                      children: [
                        Container(height: 3, color: c.surface3),
                        AnimatedBuilder(
                          animation: widget.ctrl,
                          builder: (_, _) => FractionallySizedBox(
                            widthFactor: pct * widget.ctrl.value,
                            child: Container(
                              height: 3,
                              color: widget.rank == 1
                                  ? c.bar
                                  : c.tertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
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

// ── Det Row ────────────────────────────────────

class _DetRow extends StatefulWidget {
  final DetectionEntity det;
  final AppUser user;
  final Duration delay;
  final AnimationController parent;
  final _C c;
  const _DetRow({
    required this.det,
    required this.user,
    required this.c,
    required this.delay,
    required this.parent,
  });

  @override
  State<_DetRow> createState() => _DetRowState();
}

class _DetRowState extends State<_DetRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _f, _s;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _f = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _s = Tween<double>(begin: 10, end: 0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    Future.delayed(
      widget.delay + const Duration(milliseconds: 300),
      () {
        if (mounted) _ctrl.forward();
      },
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _rel(DateTime dt) {
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(dt.year, dt.month, dt.day))
        .inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return '${diff}d ago';
    if (diff < 30) return '${(diff / 7).floor()}w ago';
    return '${(diff / 30).floor()}mo ago';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Opacity(
        opacity: _f.value,
        child: Transform.translate(
            offset: Offset(0, _s.value), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: c.surface2,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: widget.det.imageUrl.isNotEmpty
                  ? Image.network(
                      widget.det.imageUrl,
                      width: 32,
                      height: 32,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 32,
                        height: 32,
                        color: c.surface3,
                        child: Icon(Icons.image_outlined,
                            size: 13, color: c.muted),
                      ),
                    )
                  : Container(
                      width: 32,
                      height: 32,
                      color: c.surface3,
                      child: Icon(Icons.image_outlined,
                          size: 13, color: c.muted),
                    ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: c.classShade(widget.det.className),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          widget.det.className,
                          style: GoogleFonts.dmMono(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.primary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    widget.user.name ?? widget.user.email,
                    style: GoogleFonts.dmMono(
                        fontSize: 10, color: c.tertiary),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(widget.det.confidence * 100).toStringAsFixed(1)}%',
                  style: GoogleFonts.dmMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.primary,
                  ),
                ),
                Text(
                  _rel(widget.det.detectedAt),
                  style: GoogleFonts.dmMono(
                      fontSize: 9, color: c.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
