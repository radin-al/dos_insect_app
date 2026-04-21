// ignore_for_file: sort_child_properties_last
import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluentui_icons/fluentui_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:dos_insect_app/app/components/gap/custom_gap_widget.dart';
import 'package:dos_insect_app/app/config/constant.dart';
import 'package:dos_insect_app/app/features/user/dashboard/data/impl/dashboard_impl.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:ultralytics_yolo/yolo.dart';
import 'package:ultralytics_yolo/utils/error_handler.dart';

class SingleImageScreen extends StatefulWidget {
  const SingleImageScreen({super.key});

  @override
  State<SingleImageScreen> createState() => _SingleImageScreenState();
}

class _SingleImageScreenState extends State<SingleImageScreen>
    with SingleTickerProviderStateMixin {
  final _picker = ImagePicker();
  final _detectionService = DetectionService();
  List<Map<String, dynamic>> _detections = [];
  Uint8List? _imageBytes;
  Uint8List? _annotatedImage;
  YOLO? _yolo;
  String? _modelPath;
  bool _isModelReady = false;
  bool _isProcessing = false;
  bool _isSaving = false;
  bool _isSaved = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final RoundedLoadingButtonController saveBtnController =
      RoundedLoadingButtonController();

  @override
  void initState() {
    super.initState();
    _initializeYOLO();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _yolo = null;
    super.dispose();
  }

  String _getModelPath() {
    if (Platform.isIOS) {
      return 'yolo11n';
    } else {
      return 'yolo11n.tflite';
    }
  }

  Future<void> _initializeYOLO() async {
    try {
      _modelPath = _getModelPath();
      _yolo = YOLO(
        modelPath: _modelPath!,
        task: YOLOTask.detect,
        useGpu: false,
      );
      await _yolo!.loadModel();
      if (mounted) {
        setState(() => _isModelReady = true);
        debugPrint('Model loaded.');
      }
    } catch (e) {
      if (mounted) {
        final error = YOLOErrorHandler.handleError(
          e,
          'Failed to load classification model $_modelPath',
        );
        _showSnackBar('Error: ${error.message}', isError: true);
        setState(() => _isModelReady = false);
      }
    }
  }

  Future<void> _pickAndPredict(ImageSource source) async {
    if (!_isModelReady || _yolo == null) {
      return _showSnackBar('Model is not ready. Please wait...', isError: true);
    }
    if (_isProcessing) return;

    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (file == null) return;

      setState(() {
        _isProcessing = true;
        _isSaved = false;
      });

      final bytes = await file.readAsBytes();
      final result = await _yolo!.predict(bytes);

      if (mounted) {
        setState(() {
          if (result['detections'] is List) {
            _detections = (result['detections'] as List).map((item) {
              return Map<String, dynamic>.from(item as Map);
            }).toList();
          } else {
            _detections = [];
          }
          _annotatedImage = result['annotatedImage'] as Uint8List?;
          _imageBytes = bytes;
          _isProcessing = false;
        });

        _animationController.forward(from: 0);

        if (_detections.isEmpty) {
          _showSnackBar('No results found', isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        final error = YOLOErrorHandler.handleError(e, 'Classification failed');
        _showSnackBar('Error: ${error.message}', isError: true);
      }
    }
  }

  Future<void> _showDetailBottomSheet(String slug) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: FutureBuilder<QuerySnapshot>(
                future: FirebaseFirestore.instance
                    .collection('detectables')
                    .where('slug', isEqualTo: slug)
                    .limit(1)
                    .get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'Error loading details',
                          style: TextStyle(color: Colors.red[700]),
                        ),
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 64,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No details found for "$slug"',
                              style: Theme.of(context).textTheme.titleLarge,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final doc = snapshot.data!.docs.first;
                  final data = doc.data() as Map<String, dynamic>;

                  // Extract fields safely
                  final name = data['name'] as String? ?? 'Unknown';
                  final scientificName =
                      data['scientificName'] as String? ?? '';
                  final localName =
                      data['localName'] as String? ?? '';
                  final habitat =
                      data['habitat'] as String? ?? '';

                      final behavior =
                      data['behavior'] as String? ?? '';

                      final specificLocation =
                      data['specificLocation'] as String? ?? '';
                  final description =
                      data['description'] as String? ??
                      'No description available.';
                  final appearance =
                      data['appearance'] as String? ?? 'Not specified';
                  final imageUrls =
                      (data['imageUrls'] as List<dynamic>?)?.cast<String>() ??
                      [];
                  // final isActive =
                      // data['isActiveForDetection'] as bool? ?? false;

                  final pageController = PageController();

                  return Column(
                    children: [
                      // Drag handle
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),

                      Expanded(
                        child: CustomScrollView(
                          controller: scrollController,
                          slivers: [
                            // Image Carousel + Indicator
                            SliverToBoxAdapter(
                              child: Column(
                                children: [
                                  if (imageUrls.isNotEmpty)
                                    SizedBox(
                                      height: 280,
                                      child: PageView.builder(
                                        controller: pageController,
                                        itemCount: imageUrls.length,
                                        itemBuilder: (context, index) {
                                          final url = imageUrls[index];
                                          return ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              0,
                                            ),
                                            child: Image.network(
                                              url,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  Container(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .surfaceVariant,
                                                    child: const Icon(
                                                      Icons
                                                          .broken_image_rounded,
                                                      size: 80,
                                                    ),
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  if (imageUrls.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    SmoothPageIndicator(
                                      controller: pageController,
                                      count: imageUrls.length,
                                      effect: ExpandingDotsEffect(
                                        dotHeight: 10,
                                        dotWidth: 10,
                                        spacing: 12,
                                        activeDotColor: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        dotColor: Colors.grey[300]!,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                  ],
                                ],
                              ),
                            ),

                            // Content cards
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppConstant.EDGE_GAP,
                              ),
                              sliver: SliverList(
                                delegate: SliverChildListDelegate([
                                  _buildViewInfoCard(
                                    icon: Icons.grass_rounded,
                                    title: 'Name',
                                    value: name,
                                  ),
                                  const XGap(gap: AppConstant.EDGE_GAP),
                                  _buildViewInfoCard(
                                    icon: Icons.science_rounded,
                                    title: 'Scientific Name',
                                    value: scientificName,
                                  ),
                                  const XGap(gap: AppConstant.EDGE_GAP),
                                  _buildViewInfoCard(
                                    icon: Icons.translate_rounded,
                                    title: 'Local Name',
                                    value: localName,
                                  ),
                                  const XGap(gap: AppConstant.EDGE_GAP),
                                  _buildViewInfoCard(
                                    icon: Icons.remove_red_eye_rounded,
                                    title: 'Appearance',
                                    value: appearance,
                                  ),
                                  const XGap(gap: AppConstant.EDGE_GAP),
                                  _buildViewInfoCard(
                                    icon: Icons.forest_rounded,
                                    title: 'Habitat',
                                    value: habitat,
                                  ),
                                  const XGap(gap: AppConstant.EDGE_GAP),
                                  _buildViewInfoCard(
                                    icon: Icons.location_on_rounded,
                                    title: 'Specific Location',
                                    value: specificLocation,
                                  ),
                                  const XGap(gap: AppConstant.EDGE_GAP),
                                  _buildViewInfoCard(
                                    icon: Icons.psychology_rounded,
                                    title: 'Behavior',
                                    value: behavior,
                                  ),
                                  const XGap(gap: AppConstant.EDGE_GAP),
                                  _buildViewInfoCard(
                                    icon: Icons.description_rounded,
                                    title: 'Description',
                                    value: description,
                                  ),
                                  const SizedBox(height: 40),
                                ]),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Optional bottom chip
                    //   if (isActive)
                    //     Padding(
                    //       padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    //       child: Align(
                    //         alignment: Alignment.centerLeft,
                    //         child: Chip(
                    //           label: const Text('Active for Detection'),
                    //           backgroundColor: Colors.green[100],
                    //           labelStyle: const TextStyle(
                    //             color: Colors.green,
                    //             fontWeight: FontWeight.w600,
                    //           ),
                    //           padding: const EdgeInsets.symmetric(
                    //             horizontal: 12,
                    //           ),
                    //         ),
                    //       ),
                    //     ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  // ────────────────────────────────────────────────
  // View-only version of the info card (no editing)
  // ────────────────────────────────────────────────
  Widget _buildViewInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
                  ),
                  const XGap(gap: AppConstant.GAP_SMALL),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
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

  void _showSaveOptions() {
    if (_detections.isEmpty) {
      _showSnackBar('No detection to save', isError: true);
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstant.BORDER_RADIUS_LARGE),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const XGap(gap: AppConstant.EDGE_GAP),
            Text(
              'Save Detection',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold),
            ),
            const XGap(gap: AppConstant.GAP_SMALL),
            Text(
              'Choose how to save your ${_detections.length} detection${_detections.length > 1 ? 's' : ''}',
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: AppConstant.DISABLED_COLOR,
              ),
            ),
            const XGap(gap: AppConstant.EDGE_GAP),
            _SaveOptionTile(
              icon: Icons.inventory_2_outlined,
              title: 'Save as Combined',
              subtitle: 'One detection with all ${_detections.length} results',
              recommended: true,
              onTap: () async {
                Navigator.pop(context);
                await Future.delayed(const Duration(milliseconds: 800));
                _saveDetectionCombined();
                saveBtnController.success();
                Future.delayed(
                  const Duration(seconds: 1),
                  saveBtnController.reset,
                );
              },
            ),
            const SizedBox(height: 12),
            if (_detections.length > 1)
              _SaveOptionTile(
                icon: Icons.splitscreen_outlined,
                title: 'Save Separately',
                subtitle: 'Create ${_detections.length} individual detections',
                recommended: false,
                onTap: () async {
                  Navigator.pop(context);
                  await Future.delayed(const Duration(milliseconds: 800));
                  _saveDetectionsSeparately();
                  saveBtnController.success();
                  Future.delayed(
                    const Duration(seconds: 1),
                    saveBtnController.reset,
                  );
                },
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _saveDetectionCombined() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final first = _detections.first;
      final className = first['className'] ?? 'Unknown';
      final confidence = (first['confidence'] ?? 0.0) as double;

      await _detectionService.saveDetection(
        className: className,
        confidence: confidence,
        allResults: _detections,
        imageBytes: _annotatedImage ?? _imageBytes,
        metadata: {
          'modelPath': _modelPath,
          'totalResults': _detections.length,
          'platform': Platform.operatingSystem,
          'saveType': 'combined',
        },
      );

      if (mounted) {
        setState(() {
          _isSaving = false;
          _isSaved = true;
        });
        _showSnackBar(
          'Saved 1 detection with ${_detections.length} result${_detections.length > 1 ? 's' : ''}!',
          isError: false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _showSnackBar('Failed to save: $e', isError: true);
      }
    }
  }

  Future<void> _saveDetectionsSeparately() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      int count = 0;
      for (int i = 0; i < _detections.length; i++) {
        final det = _detections[i];
        final className = det['className'] ?? 'Unknown';
        final confidence = (det['confidence'] ?? 0.0) as double;

        await _detectionService.saveDetection(
          className: className,
          confidence: confidence,
          allResults: [det],
          imageBytes: _annotatedImage ?? _imageBytes,
          metadata: {
            'modelPath': _modelPath,
            'totalResults': 1,
            'platform': Platform.operatingSystem,
            'saveType': 'separate',
            'batchIndex': i + 1,
            'batchTotal': _detections.length,
          },
        );
        count++;
      }

      if (mounted) {
        setState(() {
          _isSaving = false;
          _isSaved = true;
        });
        _showSnackBar('Saved $count separate detections!', isError: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _showSnackBar('Failed to save: $e', isError: true);
      }
    }
  }

  void _showSnackBar(String msg, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppConstant.COLOR_WHITE),
        ),
        backgroundColor: isError ? Colors.red.shade400 : Colors.green.shade400,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Classify insects with ${AppConstant.APP_NAME}',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold),
          ),
          const XGap(gap: AppConstant.EDGE_GAP),
        ],
      ),
    );
  }

  Widget _buildResultsSection() {
    if (_detections.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSecondary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSecondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  LucideIcons.barChartHorizontal,
                  size: AppConstant.ICON_SIZE,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              const XGap(gap: AppConstant.EDGE_GAP),
              Text(
                'Classification Results',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_detections.length}',
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: AppConstant.COLOR_WHITE,
                  ),
                ),
              ),
            ],
          ),
          const XGap(gap: AppConstant.EDGE_GAP),

          // ──── Dynamic tappable list ────
          ..._detections.asMap().entries.map((entry) {
            final idx = entry.key;
            final result = entry.value;
            final className =
                result['className']?.toString().trim() ?? 'Unknown';
            final confidence =
                (result['confidence'] as num?)?.toDouble() ?? 0.0;

            return GestureDetector(
              onTap: () {
                if (className != 'Unknown') {
                  _showDetailBottomSheet(className);
                } else {
                  _showSnackBar(
                    'Cannot load details for unknown class',
                    isError: true,
                  );
                }
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppConstant.DISABLED_COLOR.withOpacity(0.4),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: confidence > 0.8
                                ? AppConstant.PRIMARY_COLOR
                                : confidence > 0.6
                                ? Colors.orange
                                : AppConstant.COLOR_ERROR,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const XGap(gap: AppConstant.GAP_SMALL),
                        Expanded(
                          child: Text(
                            '${idx + 1}. $className',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          '${(confidence * 100).toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.bodySmall!
                              .copyWith(color: AppConstant.DISABLED_COLOR),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: confidence,
                        minHeight: 6,
                        backgroundColor: AppConstant.DISABLED_COLOR.withOpacity(
                          0.4,
                        ),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          confidence > 0.8
                              ? AppConstant.PRIMARY_COLOR
                              : confidence > 0.6
                              ? Colors.orange
                              : AppConstant.COLOR_ERROR,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onSecondary,
      appBar: AppBar(
        title: const Text('Classify'),
        centerTitle: true,
        actions: [
          if (_detections.isNotEmpty && !_isSaved)
            Padding(
              padding: const EdgeInsets.only(right: AppConstant.GAP_SMALL),
              child: RoundedLoadingButton(
                width: 80,
                color: AppConstant.PRIMARY_COLOR,
                successColor: AppConstant.PRIMARY_COLOR,
                loaderSize: AppConstant.GAP_SMALL,
                borderRadius: AppConstant.BORDER_RADIUS_LARGE,
                child: Text(
                  'Save',
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: AppConstant.COLOR_WHITE,
                  ),
                ),
                controller: saveBtnController,
                onPressed: _isSaving ? null : _showSaveOptions,
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          if (!_isModelReady)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Loading model...',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        if (_annotatedImage != null || _imageBytes != null)
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: Container(
                              margin: const EdgeInsets.all(
                                AppConstant.EDGE_GAP,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppConstant.BORDER_RADIUS_LARGE,
                                ),
                                boxShadow: AppConstant.appShadow,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppConstant.BORDER_RADIUS_LARGE,
                                ),
                                child: Image.memory(
                                  _annotatedImage ?? _imageBytes!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          )
                        else
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: _buildEmptyState(),
                          ),
                        if (_detections.isNotEmpty)
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: _buildResultsSection(),
                          ),
                        const SizedBox(height: 140),
                      ],
                    ),
                  ),
                ),
              ],
            ),

          // Bottom buttons
          if (_isModelReady)
            Positioned(
              left: 16,
              right: 16,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.only(top: AppConstant.EDGE_GAP),
                color: Theme.of(context).colorScheme.surface,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ImageSourceButton(
                          icon: FluentSystemIcons.ic_fluent_image_regular,
                          label: 'Gallery',
                          onTap: () => _pickAndPredict(ImageSource.gallery),
                        ),
                        ImageSourceButton(
                          icon: FluentSystemIcons.ic_fluent_camera_regular,
                          label: 'Camera',
                          onTap: () => _pickAndPredict(ImageSource.camera),
                        ),
                      ],
                    ),
                    const XGap(gap: AppConstant.GAP_LARGE),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: AppConstant.ICON_SIZE_SMALL,
                          color: AppConstant.DISABLED_COLOR,
                        ),
                        const XGap(gap: AppConstant.GAP_SMALL),
                        Text(
                          '${AppConstant.APP_NAME} can make mistake, Check important info.',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall!
                              .copyWith(
                                fontSize: 11,
                                color: AppConstant.DISABLED_COLOR,
                              ),
                        ),

                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────
// Keep your existing helper widgets unchanged
// ────────────────────────────────────────────────

class ImageSourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const ImageSourceButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppConstant.EDGE_GAP,
            horizontal: AppConstant.EDGE_GAP,
          ),
          decoration: BoxDecoration(
            color: AppConstant.DISABLED_COLOR.withOpacity(0.2),
            borderRadius: BorderRadius.circular(
              AppConstant.BORDER_RADIUS_MEDIUM,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: AppConstant.ICON_SIZE,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              const XGap(gap: AppConstant.GAP_SMALL),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaveOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool recommended;
  final VoidCallback onTap;

  const _SaveOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.recommended,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        child: Container(
          padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onSecondary,
            borderRadius: BorderRadius.circular(
              AppConstant.BORDER_RADIUS_LARGE,
            ),
            border: Border.all(
              color: recommended
                  ? AppConstant.PRIMARY_COLOR.withOpacity(0.3)
                  : AppConstant.DISABLED_COLOR.withOpacity(0.4),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstant.GAP_SMALL),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSecondary,
                  borderRadius: BorderRadius.circular(
                    AppConstant.BORDER_RADIUS_LARGE,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: recommended
                      ? AppConstant.PRIMARY_COLOR.withOpacity(0.8)
                      : AppConstant.DISABLED_COLOR,
                ),
              ),
              const XGap(gap: AppConstant.EDGE_GAP),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.bodySmall!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (recommended) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppConstant.PRIMARY_COLOR,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Recommended',
                              style: Theme.of(context).textTheme.bodySmall!
                                  .copyWith(
                                    color: AppConstant.COLOR_WHITE,
                                    fontSize: 9,
                                  ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: AppConstant.DISABLED_COLOR,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: AppConstant.DISABLED_COLOR,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
