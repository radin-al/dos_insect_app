// ignore_for_file: deprecated_member_use, avoid_print, use_build_context_synchronously, unnecessary_underscores
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:insta_image_viewer/insta_image_viewer.dart';
import 'package:ripeness_detection_app/app/components/button/back_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:ripeness_detection_app/app/components/textfield/expandable_textfield_widget.dart';
import 'package:ripeness_detection_app/app/components/toast/toast_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/domain/entities/detectable.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/presentation/bloc/detectable_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:toastification/toastification.dart';

class UserViewDetectablePage extends StatefulWidget {
  final UserDetectable detectable;
  const UserViewDetectablePage({super.key, required this.detectable});

  @override
  State<UserViewDetectablePage> createState() => _UserViewDetectablePageState();
}

class _UserViewDetectablePageState extends State<UserViewDetectablePage> {
  final bool _isEditMode = false;
  late TextEditingController _nameController;
  late TextEditingController _scientificNameController;
  late TextEditingController _appearanceController;
  late TextEditingController _descriptionController;
  late TextEditingController _dayFromController;
  late TextEditingController _dayToController;
  late TextEditingController _daysToRotController;
  late List<String> _imageUrls;

  final controller = PageController();

  @override
  void initState() {
    super.initState();
    _imageUrls = List.from(widget.detectable.imageUrls);

    _nameController = TextEditingController(text: widget.detectable.name);
    _scientificNameController = TextEditingController(
      text: widget.detectable.scientificName,
    );
    _appearanceController = TextEditingController(
      text: widget.detectable.appearance ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.detectable.description,
    );
    _dayFromController = TextEditingController(
      text: widget.detectable.dayFrom.toString(),
    );
    _dayToController = TextEditingController(
      text: widget.detectable.dayTo.toString(),
    );
    _daysToRotController = TextEditingController(
      text: widget.detectable.daysToRot?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _scientificNameController.dispose();
    _appearanceController.dispose();
    _descriptionController.dispose();
    _dayFromController.dispose();
    _dayToController.dispose();
    _daysToRotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text(
          widget.detectable.name,
        ),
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
                  if (_imageUrls.isNotEmpty)
                    SizedBox(
                      height: 300,
                      child: PageView.builder(
                        controller: controller,
                        itemCount: _imageUrls.length,
                        itemBuilder: (context, index) {
                          final url = _imageUrls[index];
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
                    count: _imageUrls.length,

                    effect: ExpandingDotsEffect(
                      dotHeight: 12,
                      dotWidth: 12,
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
                    controller: _nameController,
                    isEditMode: _isEditMode,
                    validator: (v) =>
                        v?.trim().isEmpty ?? true ? 'Required' : null,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildInfoCard(
                    icon: Icons.science_rounded,
                    title: 'Scientific Name',
                    value: widget.detectable.scientificName,
                    controller: _scientificNameController,
                    isEditMode: _isEditMode,
                    validator: (v) =>
                        v?.trim().isEmpty ?? true ? 'Required' : null,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildInfoCard(
                    icon: Icons.remove_red_eye_rounded,
                    title: 'Appearance',
                    value: widget.detectable.appearance ?? 'Not specified',
                    controller: _appearanceController,
                    isEditMode: _isEditMode,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.calendar_today_rounded,
                          title: 'Day From',
                          value: widget.detectable.dayFrom.toString(),
                          controller: _dayFromController,
                          isEditMode: _isEditMode,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (v) =>
                              v?.trim().isEmpty ?? true ? 'Required' : null,
                        ),
                      ),
                      const XGap(gap: AppConstant.EDGE_GAP),
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.calendar_month_rounded,
                          title: 'Day To',
                          value: widget.detectable.dayTo.toString(),
                          controller: _dayToController,
                          isEditMode: _isEditMode,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (v) =>
                              v?.trim().isEmpty ?? true ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildInfoCard(
                    icon: Icons.timer_rounded,
                    title: 'Days to Rot',
                    value:
                        widget.detectable.daysToRot?.toString() ??
                        'Not specified',
                    controller: _daysToRotController,
                    isEditMode: _isEditMode,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const XGap(gap: AppConstant.GAP_LARGE),
                  Text(
                    'Description',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const XGap(gap: AppConstant.GAP_SMALL),
                  if (_isEditMode)
                    XAutoSizeTextField(
                      controller: _descriptionController,
                      hintText: 'Enter description...',
                      maxLines: 6,
                    )
                  else
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
                        child: Text(
                          widget.detectable.description.isEmpty
                              ? 'No description'
                              : widget.detectable.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  const XGap(gap: AppConstant.GAP_LARGE * 2),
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
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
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
