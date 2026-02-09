import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:flutter/material.dart';

class XListThemeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget trailing;
  const XListThemeTile({
    super.key,
    required this.label,
    required this.icon,
    required this.trailing
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: AppConstant.EDGE_GAP),
      iconColor: Theme.of(context).colorScheme.onPrimary,
      leading: Icon(icon, size: AppConstant.ICON_SIZE,),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      trailing: trailing
    );
  }
}
