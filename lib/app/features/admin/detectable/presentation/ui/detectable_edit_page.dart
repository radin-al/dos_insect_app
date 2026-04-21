// ignore_for_file: deprecated_member_use, avoid_print, use_build_context_synchronously
import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dos_insect_app/app/components/button/back_button_widget.dart';
import 'package:dos_insect_app/app/components/button/icon_button.dart';
import 'package:dos_insect_app/app/components/button/primary_button_widget.dart';
import 'package:dos_insect_app/app/components/dropdown/custom_dropdown_widget.dart';
import 'package:dos_insect_app/app/components/gap/custom_gap_widget.dart';
import 'package:dos_insect_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:dos_insect_app/app/components/textfield/expandable_textfield_widget.dart';
import 'package:dos_insect_app/app/components/toast/toast_widget.dart';
import 'package:dos_insect_app/app/config/constant.dart';
import 'package:dos_insect_app/app/features/admin/detectable/domain/entities/detectable.dart';
import 'package:dos_insect_app/app/features/admin/detectable/presentation/bloc/detectable_bloc.dart';
import 'package:toastification/toastification.dart';

class AdminEditDetectablePage extends StatefulWidget {
  final Detectable detectable;
  const AdminEditDetectablePage({super.key, required this.detectable});

  @override
  State<AdminEditDetectablePage> createState() =>
      _AdminEditDetectablePageState();
}

class _AdminEditDetectablePageState extends State<AdminEditDetectablePage> {
  late final TextEditingController nameController;
  late final TextEditingController localNameController;
  late final TextEditingController behaviorController;
  late final TextEditingController specificLocationController;
  late final TextEditingController habitatController;
  late final TextEditingController slugController;
  late final TextEditingController appearanceController;
  late final TextEditingController scientificNameController;
  late final TextEditingController descriptionController;
  late bool _isActiveForDetection;
  final _formKey = GlobalKey<FormState>();

  late List<String> _existingImages;
  final List<XFile> _newImages = [];
  final List<String> _imagesToDelete = [];
  dynamic _selectedThumbnail;

  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _isActiveForDetection = widget.detectable.isActiveForDetection;
    nameController = TextEditingController(text: widget.detectable.name);
    behaviorController = TextEditingController(
      text: widget.detectable.behavior,
    );
    localNameController = TextEditingController(
      text: widget.detectable.localName,
    );
    habitatController = TextEditingController(text: widget.detectable.habitat);
    specificLocationController = TextEditingController(
      text: widget.detectable.specificLocation,
    );
    slugController = TextEditingController(text: widget.detectable.slug);
    appearanceController = TextEditingController(
      text: widget.detectable.appearance,
    );
    descriptionController = TextEditingController(
      text: widget.detectable.description,
    );
    scientificNameController = TextEditingController(
      text: widget.detectable.scientificName,
    );

    _existingImages = List.from(widget.detectable.imageUrls);
    _selectedThumbnail = widget.detectable.thumbnailUrl;
  }

  @override
  void dispose() {
    nameController.dispose();
    slugController.dispose();
    appearanceController.dispose();
    descriptionController.dispose();
    scientificNameController.dispose();
    localNameController.dispose();
    behaviorController.dispose();
    specificLocationController.dispose();
    habitatController.dispose();
    super.dispose();
  }

  List<dynamic> get _displayImages {
    final kept = _existingImages
        .where((url) => !_imagesToDelete.contains(url))
        .toList();
    return [...kept, ..._newImages];
  }

  Future<void> _pickMoreImages() async {
    try {
      final List<XFile> selected = await _picker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (selected.isNotEmpty) {
        setState(() {
          _newImages.addAll(selected);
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
    final images = _displayImages;
    final item = images[index];

    setState(() {
      if (item is String) {
        _imagesToDelete.add(item);
      } else {
        _newImages.remove(item);
      }

      // Reset thumbnail if removed
      if (_selectedThumbnail == item ||
          (_selectedThumbnail is int &&
              _selectedThumbnail ==
                  index - (_existingImages.length - _imagesToDelete.length))) {
        _selectedThumbnail = null;
      }
    });
  }

  void _setAsThumbnail(int index) {
    final item = _displayImages[index];
    setState(() {
      _selectedThumbnail = item is String
          ? item
          : index - (_existingImages.length - _imagesToDelete.length);
    });
  }

  Future<void> _updateDetectable() async {
    if (!_formKey.currentState!.validate()) return;

    final display = _displayImages;
    if (display.isEmpty) {
      XToast.show(
        context: context,
        message: 'At least one image is required',
        toastType: ToastificationType.warning,
        color: Theme.of(context).colorScheme.onError,
      );
      return;
    }

    if (_selectedThumbnail == null) {
      XToast.show(
        context: context,
        message: 'Please select a thumbnail',
        toastType: ToastificationType.warning,
        color: Theme.of(context).colorScheme.onError,
      );
      return;
    }

    context.read<AdminDetectableBloc>().add(
      AdminUpdateDetectable(
        detectable: Detectable(
          uid: widget.detectable.uid,
          userId: widget.detectable.userId,
          name: nameController.text.trim(),
          behavior: behaviorController.text.trim(),
          localName: localNameController.text.trim(),
          habitat: habitatController.text.trim(),
          specificLocation: specificLocationController.text.trim(),
          slug: slugController.text.trim(),
          appearance: appearanceController.text.trim(),
          scientificName: scientificNameController.text.trim(),
          description: descriptionController.text.trim(),
          createdAt: widget.detectable.createdAt,
          isActiveForDetection: _isActiveForDetection,
          imageUrls: _existingImages,
          thumbnailUrl: widget.detectable.thumbnailUrl,
        ),
        additionalImages: _newImages,
        imagesToRemove: _imagesToDelete,
        selectedThumbnail: _selectedThumbnail,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final displayImages = _displayImages;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Detectable'),
        leading: Padding(
          padding: const EdgeInsets.only(left: AppConstant.GAP_SMALL),
          child: XBackButton(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstant.EDGE_GAP),
            child: XIconButton(
              icon: CupertinoIcons.trash,
              color: Theme.of(context).colorScheme.onError,
              onTap: _showDeleteConfirmation,
              hasBackground: false,
              size: AppConstant.ICON_SIZE,
            ),
          ),
        ],
        elevation: 0,
        backgroundColor: colorScheme.surface,
      ),
      body: BlocListener<AdminDetectableBloc, AdminDetectableState>(
        listener: (context, state) {
          if (state is BookUpdatedState) {
            Navigator.pop(context);
            XToast.show(
              context: context,
              message: 'Detectable updated successfully',
              toastType: ToastificationType.success,
              color: Theme.of(context).colorScheme.primary,
            );
          } else if (state is AdminErrorActionState) {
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
              // Images section
              Text(
                'Images',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              GestureDetector(
                onTap: _pickMoreImages,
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

              // Image carousel
              if (displayImages.isNotEmpty)
                SizedBox(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: displayImages.length,
                    itemBuilder: (context, index) {
                      final item = displayImages[index];
                      final isSelected =
                          (item is String && _selectedThumbnail == item) ||
                          (item is XFile &&
                              _selectedThumbnail is int &&
                              _selectedThumbnail ==
                                  index -
                                      (_existingImages.length -
                                          _imagesToDelete.length));

                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () => _setAsThumbnail(index),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: item is String
                                    ? Image.network(
                                        item,
                                        width: 160,
                                        height: 160,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          color: colorScheme.surfaceVariant,
                                          child: const Icon(Icons.broken_image),
                                        ),
                                      )
                                    : Image.file(
                                        File(item.path),
                                        width: 160,
                                        height: 160,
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
                                    child: const Text(
                                      'Thumbnail',
                                      style: TextStyle(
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
                controller: localNameController,
                textFieldLabel: 'Local name',
                hintText: '',
                validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                textType: TextInputType.text,
                textFormat: [FilteringTextInputFormatter.singleLineFormatter],
              ),

              buildTextField(
                controller: habitatController,
                textFieldLabel: 'Habitat',
                hintText: '',
                validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                textType: TextInputType.text,
                textFormat: [FilteringTextInputFormatter.singleLineFormatter],
              ),

              buildTextField(
                controller: behaviorController,
                textFieldLabel: 'Behavior',
                hintText: '',
                validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                textType: TextInputType.text,
                textFormat: [FilteringTextInputFormatter.singleLineFormatter],
              ),

              buildTextField(
                controller: specificLocationController,
                textFieldLabel: 'Specific Location',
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

              const XGap(gap: AppConstant.EDGE_GAP),

              buildTextField(
                controller: slugController,
                textFieldLabel: 'Slug name',
                hintText: '',
                validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                textType: TextInputType.text,
                textFormat: [FilteringTextInputFormatter.singleLineFormatter],
              ),

              const XGap(gap: AppConstant.EDGE_GAP),

              XDropdownField<bool>(
                hintText: 'Active for Detection',
                initialItem: _isActiveForDetection,
                items: const [true, false],
                excludeSelected: true,
                itemToString: (v) => v == true ? 'Yes' : 'No',
                onChanged: (v) {
                  if (v != null) setState(() => _isActiveForDetection = v);
                },
              ),

              const XGap(gap: AppConstant.GAP_LARGE),

              BlocBuilder<AdminDetectableBloc, AdminDetectableState>(
                builder: (context, state) {
                  final isLoading = state is AdminUploadingPostState;
                  return XButton(
                    label: 'Save Changes',
                    isLoading: isLoading,
                    onTap: isLoading ? () {} : _updateDetectable,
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

  void _showDeleteConfirmation() {
    // Same implementation as before, just with better styling if desired
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete Detectable',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete "${widget.detectable.name}"?\nThis action cannot be undone.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: AppConstant.DISABLED_COLOR,
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              context.read<AdminDetectableBloc>().add(
                AdminDeleteDetectable(detectableUID: widget.detectable.uid!),
              );
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              'Delete',
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onError,
              ),
            ),
          ),
        ],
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
