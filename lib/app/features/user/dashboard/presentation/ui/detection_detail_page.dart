import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ripeness_detection_app/app/components/button/back_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/user/dashboard/domain/entities/detection_stats.dart';

class DetectionDetailScreen extends StatelessWidget {
  final Detection detection;

  const DetectionDetailScreen({super.key, required this.detection});

  Color _getConfidenceColor(double confidence) {
    if (confidence > 0.8) return Colors.green;
    if (confidence > 0.6) return Colors.orange;
    return Colors.red;
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);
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
        title: Text('Detection Details'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            if (detection.imageUrl != null)
              Container(
                margin: const EdgeInsets.all(AppConstant.EDGE_GAP),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(
                    AppConstant.BORDER_RADIUS_LARGE,
                  ),
                  boxShadow: AppConstant.appShadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    AppConstant.BORDER_RADIUS_LARGE,
                  ),
                  child: Image.network(
                    detection.imageUrl!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        color: Colors.grey.shade100,
                        child: Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

            // Main Classification
            Container(
              margin: const EdgeInsets.symmetric(
                horizontal: AppConstant.EDGE_GAP,
              ),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppConstant.appShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Primary Classification',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  Text(
                    detection.className,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppConstant.PRIMARY_COLOR,
                    ),
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Confidence',
                              style: Theme.of(context).textTheme.bodySmall!
                                  .copyWith(color: AppConstant.DISABLED_COLOR),
                            ),
                            const XGap(),
                            Text(
                              '${(detection.confidence * 100).toStringAsFixed(2)}%',
                              style: Theme.of(context).textTheme.bodyLarge!
                                  .copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppConstant.PRIMARY_COLOR,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppConstant.DISABLED_COLOR,
                      ),
                      const XGap(gap: AppConstant.EDGE_GAP),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Detected',
                              style: Theme.of(context).textTheme.bodySmall!
                                  .copyWith(color: AppConstant.DISABLED_COLOR),
                            ),
                            const XGap(),
                            Text(
                              _formatDateTime(detection.detectedAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // All Results
            if (detection.results.isNotEmpty)
              Container(
                margin: const EdgeInsets.all(AppConstant.EDGE_GAP),
                padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.circular(
                    AppConstant.BORDER_RADIUS_LARGE,
                  ),
                  boxShadow: AppConstant.appShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppConstant.DISABLED_COLOR.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(
                              AppConstant.BORDER_RADIUS_MEDIUM,
                            ),
                          ),
                          child: Icon(
                            Icons.list,
                            color: Theme.of(context).colorScheme.onPrimary,
                            size: AppConstant.ICON_SIZE,
                          ),
                        ),
                        const XGap(gap: AppConstant.EDGE_GAP),
                        Text(
                          'All Results',
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppConstant.PRIMARY_COLOR,
                            borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
                          ),
                          child: Text(
                            '${detection.results.length}',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppConstant.COLOR_WHITE)
                          ),
                        ),
                      ],
                    ),
                    const XGap(gap: AppConstant.EDGE_GAP),
                    ...detection.results.map((result) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: AppConstant.GAP_SMALL),
                        padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
                        decoration: BoxDecoration(
                          color: AppConstant.DISABLED_COLOR.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
                          border: Border.all(color: AppConstant.DISABLED_COLOR.withOpacity(0.4)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: AppConstant.DISABLED_COLOR.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${result.rank}',
                                      style: Theme.of(context).textTheme.bodySmall
                                    ),
                                  ),
                                ),
                                const XGap(gap: AppConstant.GAP_SMALL),
                                Expanded(
                                  child: Text(
                                    result.className,
                                    style: Theme.of(context).textTheme.bodyMedium
                                  ),
                                ),
                                Text(
                                  '${(result.confidence * 100).toStringAsFixed(1)}%',
                                  style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppConstant.DISABLED_COLOR)
                                ),
                              ],
                            ),
                            const XGap(gap: AppConstant.GAP_SMALL),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: result.confidence,
                                minHeight: 6,
                                backgroundColor: AppConstant.DISABLED_COLOR.withOpacity(0.4),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _getConfidenceColor(result.confidence),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),

            // Metadata
            if (detection.metadata != null && detection.metadata!.isNotEmpty)
              Container(
                margin: const EdgeInsets.fromLTRB(AppConstant.EDGE_GAP, 0, AppConstant.EDGE_GAP, AppConstant.EDGE_GAP),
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
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppConstant.DISABLED_COLOR.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(
                              AppConstant.BORDER_RADIUS_MEDIUM,
                            ),
                          ),
                          child: Icon(
                            Icons.info_outline,
                            color: Theme.of(context).colorScheme.onPrimary,
                            size: AppConstant.ICON_SIZE,
                          ),
                        ),
                        const XGap(gap: AppConstant.EDGE_GAP,),
                        Text(
                          'Metadata',
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const XGap(gap: AppConstant.EDGE_GAP),
                    ...detection.metadata!.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 4,
                              height: 4,
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                color: AppConstant.DISABLED_COLOR.withOpacity(0.8),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const XGap(gap: AppConstant.GAP_SMALL),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.key,
                                    style: Theme.of(context).textTheme.bodySmall
                                  ),
                                  const XGap(),
                                  Text(
                                    entry.value.toString(),
                                    style: Theme.of(context).textTheme.bodySmall
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),

            const XGap(gap: AppConstant.GAP_LARGE),
          ],
        ),
      ),
    );
  }
}
