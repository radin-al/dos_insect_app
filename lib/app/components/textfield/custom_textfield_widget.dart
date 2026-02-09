// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XTextFormField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final bool isPassword;
  final String? Function(String?)? validator;
  final VoidCallback? onTap;
  final bool? isReadOnly;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const XTextFormField({
    super.key,
    required this.controller,
    this.isPassword = false,
    this.isReadOnly = false,
    this.validator,
    this.onTap,
    required this.hintText,
    this.focusNode,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  State<XTextFormField> createState() => _XTextFormFieldState();
}

class _XTextFormFieldState extends State<XTextFormField> {
  bool isShowPassword = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      focusNode: widget.focusNode,
      readOnly: widget.isReadOnly!,
      onTap: widget.onTap ?? () {},
      autocorrect: false,
      controller: widget.controller,
      obscureText: !isShowPassword && widget.isPassword,
      obscuringCharacter: '•',
      style: Theme.of(context).textTheme.bodySmall,
      keyboardType: widget.keyboardType ?? TextInputType.text,
      inputFormatters: widget.inputFormatters,
      validator: widget.validator,
      contextMenuBuilder: widget.isReadOnly!
          ? (context, editableTextState) => const SizedBox.shrink()
          : null,
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: Theme.of(context).textTheme.bodySmall,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstant.EDGE_GAP,
          vertical: AppConstant.EDGE_GAP * 1.2,
        ),
        fillColor: Theme.of(context).colorScheme.secondary,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
          borderSide: BorderSide(
            width: 1.5,
            color: AppConstant.DISABLED_COLOR.withOpacity(0.5),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
          borderSide: BorderSide(
            width: 1.5,
            color: AppConstant.DISABLED_COLOR.withOpacity(0.2),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
          borderSide: BorderSide(
            color: AppConstant.DISABLED_COLOR.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        errorStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onError,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
          borderSide: BorderSide(
            width: 1.5,
            color: Theme.of(context).colorScheme.onError,
          ),
        ),
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  isShowPassword ? Icons.visibility : Icons.visibility_off,
                  color: AppConstant.DISABLED_COLOR,
                ),
                style: ButtonStyle(
                  overlayColor: WidgetStateProperty.resolveWith<Color?>((
                    states,
                  ) {
                    if (states.contains(WidgetState.pressed)) {
                      return Colors.transparent;
                    }
                    return null;
                  }),
                ),
                onPressed: () {
                  setState(() {
                    isShowPassword = !isShowPassword;
                  });
                },
              )
            : null,
      ),
    );
  }
}
