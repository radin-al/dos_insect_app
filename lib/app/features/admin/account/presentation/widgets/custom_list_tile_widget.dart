
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/widgets/icon_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class XListTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData icon;
  final Color? color;
  const XListTile({
    super.key,
    required this.label,
    required this.onTap,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: AppConstant.EDGE_GAP),
      onTap: onTap,
      iconColor: color ?? Theme.of(context).colorScheme.onPrimary,
      leading: Icon(icon, size: AppConstant.ICON_SIZE),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
          color: color ?? Theme.of(context).colorScheme.onPrimary,
        ),
      ),
      trailing: XIcon(
        icon: CupertinoIcons.chevron_right,
        color: AppConstant.DISABLED_COLOR,
        size: AppConstant.ICON_SIZE_SMALL,
      ),
    );
  }
}
