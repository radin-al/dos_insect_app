// ignore_for_file: deprecated_member_use

import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:dos_insect_app/app/config/constant.dart';

class XDropdownField<T> extends StatelessWidget {
  final String hintText;
  final T? initialItem;
  final List<T>? items;
  final String Function(T)? itemToString;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;
  final bool enabled;
  final bool excludeSelected;

  const XDropdownField({
    super.key,
    required this.hintText,
    this.initialItem,
    this.items,
    required this.itemToString,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.excludeSelected = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hintText,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppConstant.GAP_SMALL),

        CustomDropdown<T>(
          initialItem: initialItem,
          items: items ?? [],
          excludeSelected: excludeSelected,
          decoration: CustomDropdownDecoration(
            expandedFillColor: Theme.of(context).colorScheme.secondary,
            closedFillColor: Theme.of(context).colorScheme.secondary,
            listItemStyle: Theme.of(context).textTheme.bodySmall,
            headerStyle: Theme.of(context).textTheme.bodySmall,
            errorStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: Theme.of(context).colorScheme.onError,
            ),
            hintStyle: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(color: AppConstant.DISABLED_COLOR),
            closedBorder: BoxBorder.all(
              width: 1.5,
              color: AppConstant.DISABLED_COLOR.withOpacity(0.2),
            ),
            expandedBorder: BoxBorder.all(
              width: 1.5,
              color: AppConstant.DISABLED_COLOR.withOpacity(0.5),
            ),
          ),
          onChanged: enabled ? onChanged : null,
          validator: validator,
          // You can enable search if you want later
          // searchHintStyle: ...
          // overlayColor: ...
        ),

        const SizedBox(height: AppConstant.EDGE_GAP),
      ],
    );
  }
}
