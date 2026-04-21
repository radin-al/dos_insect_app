import 'package:flutter/material.dart';
import 'package:dos_insect_app/app/components/gap/custom_gap_widget.dart';
import 'package:dos_insect_app/app/config/constant.dart';
import 'package:dos_insect_app/app/features/admin/detectable/domain/entities/detectable.dart';

class XBookCardWidget extends StatefulWidget {
  final Detectable detectable;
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
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.35).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final book = widget.detectable;
    final isActive = book.isActiveForDetection;

    return SizedBox(
      child: Stack(
        children: [
          Column(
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
                        color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.2),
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
                    child: Text(
                      widget.detectable.name,
                      style: Theme.of(context).textTheme.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ── Pulsing glowing active indicator ───────────────────────────────
          if (isActive)
            Positioned(
              top: 10,
              right: 10,
              child: AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.greenAccent.shade400,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.greenAccent.withOpacity(0.65),
                            blurRadius: 8 * _pulseAnimation.value,
                            spreadRadius: 2 * _pulseAnimation.value,
                          ),
                          BoxShadow(
                            color: Colors.greenAccent.withOpacity(0.35),
                            blurRadius: 14 * _pulseAnimation.value,
                            spreadRadius: 5 * _pulseAnimation.value,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
