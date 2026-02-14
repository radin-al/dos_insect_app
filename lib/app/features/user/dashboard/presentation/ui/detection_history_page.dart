import 'package:fluentui_icons/fluentui_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:ripeness_detection_app/app/components/button/back_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/user/dashboard/data/impl/dashboard_impl.dart';
import 'package:ripeness_detection_app/app/features/user/dashboard/domain/entities/detection_stats.dart';
import 'package:ripeness_detection_app/app/features/user/dashboard/presentation/ui/detection_detail_page.dart';

/// Screen showing complete history of user's detections
///
/// Features:
/// - List of all detections
/// - Filter by class
/// - Delete functionality
/// - Pull to refresh
/// - View detection details
class DetectionHistoryScreen extends StatefulWidget {
  const DetectionHistoryScreen({super.key});

  @override
  State<DetectionHistoryScreen> createState() => _DetectionHistoryScreenState();
}

class _DetectionHistoryScreenState extends State<DetectionHistoryScreen> {
  final _detectionService = DetectionService();
  String? _selectedClass;
  List<String> _availableClasses = [];

  @override
  void initState() {
    super.initState();
    _loadAvailableClasses();
  }

  Future<void> _loadAvailableClasses() async {
    final stats = await _detectionService.getDetectionStats();
    if (mounted) {
      setState(() {
        _availableClasses = stats.classDistribution.keys.toList()..sort();
      });
    }
  }

  Future<void> _deleteDetection(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Detection',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete this detection?',
          style: Theme.of(
            context,
          ).textTheme.bodySmall!.copyWith(color: AppConstant.DISABLED_COLOR),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: AppConstant.DISABLED_COLOR,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(
              'Delete',
              style: Theme.of(
                context,
              ).textTheme.bodySmall!.copyWith(color: AppConstant.COLOR_ERROR),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _detectionService.deleteDetection(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Detection deleted'),
              backgroundColor: Colors.green.shade400,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red.shade400,
            ),
          );
        }
      }
    }
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Filter by Class',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: Icon(
                Icons.all_inclusive,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                'All Classes',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              trailing: _selectedClass == null
                  ? Icon(
                      Icons.check,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
              onTap: () {
                setState(() => _selectedClass = null);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ..._availableClasses.map((className) {
              return ListTile(
                leading: Icon(Icons.label_outline, color: Colors.grey.shade700),
                title: Text(
                  className,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                trailing: _selectedClass == className
                    ? Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  setState(() => _selectedClass = className);
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetectionCard(Detection detection) {
    return Card(
      color: Theme.of(context).colorScheme.secondary,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppConstant.DISABLED_COLOR.withOpacity(0.4)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetectionDetailScreen(detection: detection),
            ),
          );
        },
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        child: Padding(
          padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
          child: Row(
            children: [
              // Image thumbnail
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: detection.imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          detection.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.image_outlined,
                              color: Colors.grey.shade400,
                              size: 32,
                            );
                          },
                        ),
                      )
                    : Icon(
                        Icons.image_outlined,
                        color: Colors.grey.shade400,
                        size: 32,
                      ),
              ),
              const XGap(gap: AppConstant.EDGE_GAP),
              // Detection info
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
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: AppConstant.DISABLED_COLOR,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getConfidenceColor(
                              detection.confidence,
                            ).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${(detection.confidence * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _getConfidenceColor(detection.confidence),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (detection.results.length > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.onPrimary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '+${detection.results.length - 1} more',
                              style: Theme.of(context).textTheme.bodySmall!
                                  .copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSecondary,
                                    fontSize: 12,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Delete button
              IconButton(
                icon: Icon(CupertinoIcons.trash, color: Colors.red.shade400),
                onPressed: () => _deleteDetection(detection.id),
              ),
            ],
          ),
        ),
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

    if (difference.inDays > 7) {
      return '${dateTime.month}/${dateTime.day}/${dateTime.year}';
    } else if (difference.inDays > 0) {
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
        leadingWidth: 100,
        leading: Padding(
          padding: const EdgeInsets.only(left: AppConstant.EDGE_GAP),
          child: XBackButton(),
        ),
        title: Text(_selectedClass ?? 'All Detections'),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstant.EDGE_GAP),
            child: IconButton(
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedSettings05,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              iconSize: AppConstant.ICON_SIZE,
              onPressed: _showFilterDialog,
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<Detection>>(
        stream: _selectedClass == null
            ? _detectionService.getUserDetections()
            : _detectionService.getDetectionsByClass(_selectedClass!),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading detections',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade900,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final detections = snapshot.data ?? [];

          if (detections.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_outlined,
                    size: AppConstant.ICON_EXTRA_LARGE,
                    color: AppConstant.DISABLED_COLOR,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No detections found',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectedClass != null
                        ? 'No detections for "$_selectedClass"'
                        : 'Start detecting images to see history',
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: AppConstant.DISABLED_COLOR,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: detections.length,
            itemBuilder: (context, index) {
              return _buildDetectionCard(detections[index]);
            },
          );
        },
      ),
    );
  }
}
