// ignore_for_file: deprecated_member_use, avoid_types_as_parameter_names
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/domain/entities/detectable.dart';

class XBookCardWidget extends StatefulWidget {
  final UserDetectable detectable;
  final VoidCallback onTap;
  final String currentUserId;
  final bool isToggleLikeFavorite;
  const XBookCardWidget({
    super.key,
    required this.detectable,
    required this.onTap,
    required this.currentUserId,
    required this.isToggleLikeFavorite,
  });

  @override
  State<XBookCardWidget> createState() => _XBookCardWidgetState();
}

class _XBookCardWidgetState extends State<XBookCardWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final book = widget.detectable;
    return SizedBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              onTap: widget.onTap,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppConstant.EDGE_GAP),
                  border: Border.all(
                    width: 1,
                    color: Theme.of(
                      context,
                    ).colorScheme.onPrimary.withOpacity(0.2),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstant.EDGE_GAP - 2),
                  child: Image.network(
                    book.thumbnailUrl ?? '',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const XGap(gap: AppConstant.GAP_SMALL),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: Text(widget.detectable.name,
                    style: Theme.of(context).textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
