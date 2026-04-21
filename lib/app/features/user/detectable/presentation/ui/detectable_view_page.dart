// ignore_for_file: deprecated_member_use, avoid_print, use_build_context_synchronously, unnecessary_underscores
import 'package:dos_insect_app/app/features/admin/detectable/domain/entities/detectable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:insta_image_viewer/insta_image_viewer.dart';
import 'package:dos_insect_app/app/components/button/back_button_widget.dart';
import 'package:dos_insect_app/app/components/gap/custom_gap_widget.dart';
import 'package:dos_insect_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:dos_insect_app/app/components/toast/toast_widget.dart';
import 'package:dos_insect_app/app/config/constant.dart';
import 'package:dos_insect_app/app/features/user/detectable/presentation/bloc/detectable_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:toastification/toastification.dart';

class UserViewDetectablePage extends StatefulWidget {
  final Detectable detectable;
  const UserViewDetectablePage({super.key, required this.detectable});

  @override
  State<UserViewDetectablePage> createState() => _UserViewDetectablePageState();
}

class _UserViewDetectablePageState extends State<UserViewDetectablePage> {
  final bool isEditMode = false;
  late TextEditingController nameController;
  late TextEditingController scientificNameController;
  late final TextEditingController localNameController;
  late final TextEditingController behaviorController;
  late final TextEditingController specificLocationController;
  late final TextEditingController habitatController;
  late TextEditingController appearanceController;
  late TextEditingController descriptionController;
  late List<String> imageUrls;

  final controller = PageController();

  @override
  void initState() {
    super.initState();
    imageUrls = List.from(widget.detectable.imageUrls);

    nameController = TextEditingController(text: widget.detectable.name);
    localNameController = TextEditingController(text: widget.detectable.localName);
    behaviorController = TextEditingController(text: widget.detectable.behavior);
    specificLocationController = TextEditingController(text: widget.detectable.specificLocation);
    habitatController = TextEditingController(text: widget.detectable.habitat);
    scientificNameController = TextEditingController(
      text: widget.detectable.scientificName,
    );
    appearanceController = TextEditingController(
      text: widget.detectable.appearance ?? '',
    );
    descriptionController = TextEditingController(
      text: widget.detectable.description,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    scientificNameController.dispose();
    appearanceController.dispose();
    descriptionController.dispose();
    localNameController.dispose();
    behaviorController.dispose();
    specificLocationController.dispose();
    habitatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text(widget.detectable.name),
        leading: Padding(
          padding: const EdgeInsets.only(left: AppConstant.GAP_SMALL),
          child: XBackButton(),
        ),
      ),
      body: BlocListener<UserDetectableBloc, UserDetectableState>(
        listener: (context, state) {
          if (state is UserDetectableErrorState) {
            XToast.show(
              context: context,
              message: state.message,
              toastType: ToastificationType.error,
              color: Theme.of(context).colorScheme.onError,
            );
          }
        },
        child: CustomScrollView(
          slivers: [
            // Hero Image + Carousel
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const XGap(gap: AppConstant.EDGE_GAP),
                  if (imageUrls.isNotEmpty)
                    SizedBox(
                      height: 300,
                      child: PageView.builder(
                        controller: controller,
                        itemCount: imageUrls.length,
                        itemBuilder: (context, index) {
                          final url = imageUrls[index];
                          return InstaImageViewer(
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: colorScheme.surfaceVariant,
                                child: const Icon(
                                  Icons.broken_image_rounded,
                                  size: 80,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const XGap(gap: AppConstant.GAP_LARGE),
                  SmoothPageIndicator(
                    controller: controller,
                    count: imageUrls.length,
                    effect: ExpandingDotsEffect(
                      dotHeight: AppConstant.GAP_SMALL,
                      dotWidth: AppConstant.GAP_SMALL,
                      activeDotColor: AppConstant.TERTIARY_COLOR.withOpacity(
                        0.6,
                      ),
                      dotColor: AppConstant.DISABLED_COLOR.withOpacity(0.4),
                    ),
                  ),
                ],
              ),
            ),

            // Info Section
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstant.EDGE_GAP,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildInfoCard(
                    icon: Icons.grass_rounded,
                    title: 'Name',
                    value: widget.detectable.name,
                    controller: nameController,
                    isEditMode: isEditMode,
                    validator: (v) =>
                        v?.trim().isEmpty ?? true ? 'Required' : null,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildInfoCard(
                    icon: Icons.science_rounded,
                    title: 'Scientific Name',
                    value: widget.detectable.scientificName,
                    controller: scientificNameController,
                    isEditMode: isEditMode,
                    validator: (v) =>
                        v?.trim().isEmpty ?? true ? 'Required' : null,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildInfoCard(
                    icon: Icons.translate_rounded,
                    title: 'Local Name',
                    value: widget.detectable.localName,
                    controller: localNameController,
                    isEditMode: isEditMode,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildInfoCard(
                    icon: Icons.visibility_rounded,
                    title: 'Appearance',
                    value: widget.detectable.appearance ?? 'Not specified',
                    controller: appearanceController,
                    isEditMode: isEditMode,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildInfoCard(
                    icon: Icons.forest_rounded,
                    title: 'Habitat',
                    value: widget.detectable.habitat,
                    controller: habitatController,
                    isEditMode: isEditMode,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildInfoCard(
                    icon: Icons.location_on_rounded,
                    title: 'Specific Location',
                    value: widget.detectable.specificLocation,
                    controller: specificLocationController,
                    isEditMode: isEditMode,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildInfoCard(
                    icon: Icons.psychology_rounded,
                    title: 'Behavior',
                    value: widget.detectable.behavior,
                    controller: behaviorController,
                    isEditMode: isEditMode,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildInfoCard(
                    icon: Icons.description_rounded,
                    title: 'Description',
                    value: widget.detectable.description,
                    controller: descriptionController,
                    isEditMode: isEditMode,
                  ),
                  const XGap(gap: AppConstant.GAP_LARGE * 4),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required TextEditingController controller,
    required bool isEditMode,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
            const XGap(gap: AppConstant.EDGE_GAP),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodySmall),
                  const XGap(gap: AppConstant.GAP_SMALL),
                  if (isEditMode)
                    XTextFormField(
                      controller: controller,
                      hintText: 'Enter $title',
                      keyboardType: keyboardType,
                      inputFormatters: inputFormatters,
                      validator: validator,
                    )
                  else
                    Text(
                      value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
