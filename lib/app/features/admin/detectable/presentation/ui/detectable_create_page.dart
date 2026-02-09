// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:dotted_border/dotted_border.dart'; // Add this package if not already present
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ripeness_detection_app/app/components/button/back_button_widget.dart';
import 'package:ripeness_detection_app/app/components/button/primary_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:ripeness_detection_app/app/components/textfield/expandable_textfield_widget.dart';
import 'package:ripeness_detection_app/app/components/toast/toast_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/domain/entities/detectable.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/presentation/bloc/detectable_bloc.dart';
import 'package:toastification/toastification.dart';

class AdminCreateDetectablePage extends StatefulWidget {
  const AdminCreateDetectablePage({super.key});

  @override
  State<AdminCreateDetectablePage> createState() =>
      _AdminCreateDetectablePageState();
}

class _AdminCreateDetectablePageState extends State<AdminCreateDetectablePage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final appearanceController = TextEditingController();
  final scientificNameController = TextEditingController();
  final dayFromController = TextEditingController();
  final dayToController = TextEditingController();
  final daysToRotController = TextEditingController();
  final descriptionController = TextEditingController();

  final List<XFile> _images = [];
  int? _selectedThumbnailIndex;
  final _picker = ImagePicker();

  @override
  void dispose() {
    nameController.dispose();
    appearanceController.dispose();
    scientificNameController.dispose();
    dayFromController.dispose();
    dayToController.dispose();
    daysToRotController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> selected = await _picker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (selected.isNotEmpty) {
        setState(() {
          _images.addAll(selected);
          if (_selectedThumbnailIndex == null && _images.isNotEmpty) {
            _selectedThumbnailIndex = 0;
          }
        });
      }
    } catch (e) {
      XToast.show(
        context: context,
        message: 'Failed to pick images',
        toastType: ToastificationType.error,
        color: Theme.of(context).colorScheme.onError,
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      if (_selectedThumbnailIndex == index) {
        _selectedThumbnailIndex = null;
      } else if (_selectedThumbnailIndex != null &&
          _selectedThumbnailIndex! > index) {
        _selectedThumbnailIndex = _selectedThumbnailIndex! - 1;
      }
      _images.removeAt(index);
    });
  }

  void _setAsThumbnail(int index) {
    setState(() => _selectedThumbnailIndex = index);
  }

  Future<void> _createDetectable() async {
    if (!_formKey.currentState!.validate()) return;

    if (_images.isEmpty) {
      XToast.show(
        context: context,
        message: 'Please add at least one image',
        toastType: ToastificationType.warning,
        color: Theme.of(context).colorScheme.onError,
      );
      return;
    }

    if (_selectedThumbnailIndex == null) {
      XToast.show(
        context: context,
        message: 'Please select a thumbnail image',
        toastType: ToastificationType.warning,
        color: Theme.of(context).colorScheme.onError,
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      XToast.show(
        context: context,
        message: 'You must be logged in',
        toastType: ToastificationType.error,
        color: Theme.of(context).colorScheme.onError,
      );
      return;
    }

    final detectable = Detectable(
      userId: user.uid,
      name: nameController.text.trim(),
      appearance: appearanceController.text.trim(),
      dayFrom: int.parse(dayFromController.text.toString()),
      dayTo: int.parse(dayToController.text.toString()),
      daysToRot: daysToRotController.text.isEmpty
          ? null
          : int.parse(daysToRotController.text.toString()),
      scientificName: scientificNameController.text.trim(),
      description: descriptionController.text.trim(),
      createdAt: DateTime.now(),
    );

    context.read<AdminDetectableBloc>().add(
      AdminCreateDetectable(
        detectable: detectable,
        images: _images,
        thumbnailIndex: _selectedThumbnailIndex!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Detectable'),
        leading: Padding(
          padding: const EdgeInsets.only(left: AppConstant.GAP_SMALL),
          child: XBackButton(),
        ),
        elevation: 0,
        backgroundColor: colorScheme.surface,
      ),
      body: BlocListener<AdminDetectableBloc, AdminDetectableState>(
        listener: (context, state) {
          if (state is BookCreatedState) {
            Navigator.pop(context);
            XToast.show(
              context: context,
              message: 'Detectable created successfully',
              toastType: ToastificationType.success,
              color: Theme.of(context).colorScheme.primary,
            );
          } else if (state is BookErrorActionState) {
            XToast.show(
              context: context,
              message: state.message,
              toastType: ToastificationType.error,
              color: Theme.of(context).colorScheme.onError,
            );
          }
        },
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Image Upload Section
              Text(
                'Images',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              GestureDetector(
                onTap: _pickImages,
                child: DottedBorder(
                  borderType: BorderType.RRect,
                  radius: const Radius.circular(16),
                  color: colorScheme.primary.withOpacity(0.5),
                  strokeWidth: 2,
                  dashPattern: const [8, 6],
                  child: Container(
                    height: 140,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceVariant.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Add more images',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const XGap(gap: AppConstant.EDGE_GAP),

              // Image preview grid
              if (_images.isNotEmpty) ...[
                SizedBox(
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _images.length,
                    itemBuilder: (context, index) {
                      final isSelected = _selectedThumbnailIndex == index;
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () => _setAsThumbnail(index),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(_images[index].path),
                                  width: 140,
                                  height: 140,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppConstant.DISABLED_COLOR
                                          .withOpacity(0.5),
                                      width: 1,
                                    ),
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: colorScheme.primary,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: CircleAvatar(
                                    radius: 14,
                                    backgroundColor: Colors.black.withOpacity(
                                      0.6,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Positioned(
                                  bottom: 8,
                                  left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Thumbnail',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const XGap(gap: AppConstant.GAP_LARGE),
              ],

              buildTextField(
                controller: nameController,
                textFieldLabel: 'Name',
                hintText: '',
                validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                textType: TextInputType.text,
                textFormat: [FilteringTextInputFormatter.singleLineFormatter],
              ),

              buildTextField(
                controller: scientificNameController,
                textFieldLabel: 'Scientific name',
                hintText: '',
                validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                textType: TextInputType.text,
                textFormat: [FilteringTextInputFormatter.singleLineFormatter],
              ),

              buildTextField(
                controller: appearanceController,
                textFieldLabel: 'Appearance',
                hintText: '',
                validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                textType: TextInputType.text,
                textFormat: [FilteringTextInputFormatter.singleLineFormatter],
              ),

              Row(
                children: [
                  Expanded(
                    child: buildTextField(
                      controller: dayFromController,
                      textFieldLabel: 'Day from',
                      hintText: '',
                      validator: (v) =>
                          v?.trim().isEmpty ?? true ? 'Required' : null,
                      textType: TextInputType.number,
                      textFormat: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  Expanded(
                    child: buildTextField(
                      controller: dayToController,
                      textFieldLabel: 'Day to',
                      hintText: '',
                      validator: (v) =>
                          v?.trim().isEmpty ?? true ? 'Required' : null,
                      textType: TextInputType.number,
                      textFormat: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),

              buildTextField(
                controller: daysToRotController,
                textFieldLabel: 'Days to rot (Optional)',
                hintText: '',
                validator: null,
                textType: TextInputType.number,
                textFormat: [FilteringTextInputFormatter.digitsOnly],
              ),

              Text(
                'Description',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),

              XGap(gap: AppConstant.GAP_SMALL),

              XAutoSizeTextField(
                controller: descriptionController,
                hintText: '',
              ),

              const XGap(gap: AppConstant.GAP_LARGE),

              // Action button
              BlocBuilder<AdminDetectableBloc, AdminDetectableState>(
                builder: (context, state) {
                  final isLoading = state is AdminUploadingPostState;
                  return XButton(
                    label: 'Create Detectable',
                    isLoading: isLoading,
                    onTap: isLoading ? () {} : _createDetectable,
                  );
                },
              ),

              const XGap(gap: AppConstant.GAP_LARGE * 2),
            ],
          ),
        ),
      ),
    );
  }

  Column buildTextField({
    required String? textFieldLabel,
    required String? hintText,
    required TextEditingController? controller,
    required String? Function(String?)? validator,
    required TextInputType? textType,
    required List<TextInputFormatter>? textFormat,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          textFieldLabel!,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        XGap(gap: AppConstant.GAP_SMALL),

        XTextFormField(
          controller: controller!,
          hintText: hintText!,
          validator: validator,
          keyboardType: textType,
          inputFormatters: textFormat,
        ),

        XGap(gap: AppConstant.EDGE_GAP),
      ],
    );
  }
}
