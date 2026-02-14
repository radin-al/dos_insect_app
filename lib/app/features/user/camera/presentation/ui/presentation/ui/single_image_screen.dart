// Ultralytics 🚀 AGPL-3.0 License - https://ultralytics.com/license

import 'dart:io';
import 'dart:typed_data';
import 'package:fluentui_icons/fluentui_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ripeness_detection_app/app/components/button/icon_button.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/widgets/icon_widget.dart';
import 'package:ripeness_detection_app/app/features/user/dashboard/data/impl/dashboard_impl.dart';
import 'package:ultralytics_yolo/yolo.dart';
import 'package:ultralytics_yolo/utils/error_handler.dart';

/// A modern, minimalist screen for YOLO image classification with Firebase integration
///
/// Features:
/// - Gallery and Camera image selection
/// - Save detections to Firebase Firestore with options
/// - Clean, trend-focused UI design
/// - Smooth animations and transitions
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

  /// Initializes the YOLO model for inference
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
        // _showSnackBar('Model loaded.', isError: false);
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

  /// Picks an image from the specified source and runs inference
  Future<void> _pickAndPredict(ImageSource source) async {
    if (!_isModelReady || _yolo == null) {
      return _showSnackBar('Model is not ready. Please wait...', isError: true);
    }

    if (_isProcessing) {
      return _showSnackBar('Already processing...', isError: true);
    }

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
              if (item is Map<dynamic, dynamic>) {
                return Map<String, dynamic>.from(item);
              }
              return item as Map<String, dynamic>;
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
        } else {
          // final firstResult = _detections.first;
          // final className = firstResult['className'] ?? 'Unknown';
          // final confidence = firstResult['confidence'] ?? 0.0;
          // _showSnackBar(
          //   '$className (${(confidence * 100).toStringAsFixed(1)}%)',
          //   isError: false,
          // );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        final error = YOLOErrorHandler.handleError(e, 'Classification failed');
        _showSnackBar('Error: ${error.message}', isError: true);

        if (error.message.contains('delegate') ||
            error.message.contains('GPU')) {
          _isModelReady = false;
          await _initializeYOLO();
        }
      }
    }
  }

  /// Show save options dialog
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
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstant.BORDER_RADIUS_LARGE)),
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

            // Option 1: Save as single detection with all results
            _SaveOptionTile(
              icon: Icons.inventory_2_outlined,
              title: 'Save as Combined',
              subtitle: 'One detection with all ${_detections.length} results',
              recommended: true,
              onTap: () {
                Navigator.pop(context);
                _saveDetectionCombined();
              },
            ),

            const SizedBox(height: 12),

            // Option 2: Save each as separate detection
            if (_detections.length > 1)
              _SaveOptionTile(
                icon: Icons.splitscreen_outlined,
                title: 'Save Separately',
                subtitle: 'Create ${_detections.length} individual detections',
                recommended: false,
                onTap: () {
                  Navigator.pop(context);
                  _saveDetectionsSeparately();
                },
              ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Save as single detection with all results (RECOMMENDED)
  Future<void> _saveDetectionCombined() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final firstResult = _detections.first;
      final className = firstResult['className'] ?? 'Unknown';
      final confidence = (firstResult['confidence'] ?? 0.0).toDouble();

      // Save to Firebase with ALL results in one document
      await _detectionService.saveDetection(
        className: className,
        confidence: confidence,
        allResults: _detections,
        imageBytes: _imageBytes,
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
        _showSnackBar('Failed to save: ${e.toString()}', isError: true);
      }
    }
  }

  /// Save each detection as separate document
  Future<void> _saveDetectionsSeparately() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      int savedCount = 0;

      // Save each detection as a separate document
      for (int i = 0; i < _detections.length; i++) {
        final detection = _detections[i];
        final className = detection['className'] ?? 'Unknown';
        final confidence = (detection['confidence'] ?? 0.0).toDouble();

        // Create a single-result list for this detection
        final singleResult = [detection];

        await _detectionService.saveDetection(
          className: className,
          confidence: confidence,
          allResults: singleResult,
          imageBytes: _imageBytes, // Same image for all
          metadata: {
            'modelPath': _modelPath,
            'totalResults': 1,
            'platform': Platform.operatingSystem,
            'saveType': 'separate',
            'batchIndex': i + 1,
            'batchTotal': _detections.length,
          },
        );

        savedCount++;
      }

      if (mounted) {
        setState(() {
          _isSaving = false;
          _isSaved = true;
        });
        _showSnackBar('Saved $savedCount separate detections!', isError: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _showSnackBar('Failed to save: ${e.toString()}', isError: true);
      }
    }
  }

  void _showSnackBar(String msg, {required bool isError}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            msg,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          backgroundColor: isError
              ? Colors.red.shade400
              : Colors.green.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
            const XGap(gap: AppConstant.GAP_LARGE),
            Text(
              'Choose Image Source',
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)
            ),
            const XGap(gap: AppConstant.EDGE_GAP),
            Row(
              children: [
                Expanded(
                  child: _ImageSourceButton(
                    icon: Icons.photo_library_outlined,
                    label: 'Gallery',
                    onTap: () {
                      Navigator.pop(context);
                      _pickAndPredict(ImageSource.gallery);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ImageSourceButton(
                    icon: Icons.camera_alt_outlined,
                    label: 'Camera',
                    onTap: () {
                      Navigator.pop(context);
                      _pickAndPredict(ImageSource.camera);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            size: AppConstant.ICON_EXTRA_LARGE,
            color: AppConstant.DISABLED_COLOR
          ),
          const XGap(gap: AppConstant.EDGE_GAP),
          Text(
            'No image selected',
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)
          ),
          const XGap(gap: AppConstant.GAP_SMALL),
          Text(
            'Upload or capture an image to classify',
            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppConstant.DISABLED_COLOR)
          ),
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
                  Icons.analytics_outlined,
                  size: AppConstant.ICON_LARGE,
                  color: Colors.blue.shade700,
                ),
              ),
              const XGap(gap: AppConstant.EDGE_GAP),
              Text(
                'Classification Results',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold)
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
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppConstant.COLOR_WHITE)
                ),
              ),
            ],
          ),
          const XGap(gap: AppConstant.EDGE_GAP),
          ..._detections.asMap().entries.map((entry) {
            final result = entry.value;
            final className =
                result['className'] ?? result['label'] ?? 'Unknown';
            final confidence = result['confidence'] ?? 0.0;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppConstant.DISABLED_COLOR.withOpacity(0.4), width: 1),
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
                          className,
                          style: Theme.of(context).textTheme.bodyMedium
                        ),
                      ),
                      Text(
                        '${(confidence * 100).toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppConstant.DISABLED_COLOR)
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: confidence,
                      minHeight: 6,
                      backgroundColor: AppConstant.DISABLED_COLOR.withOpacity(0.4),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        confidence > 0.8
                            ? AppConstant.PRIMARY_COLOR
                            : confidence > 0.6
                            ? Colors.orange
                            : AppConstant.COLOR_ERROR
                      ),
                    ),
                  ),
                ],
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
        title: Text('Image Classification'),
        centerTitle: true,
        actions: [
          if (_detections.isNotEmpty && !_isSaved)
            Padding(
              padding: const EdgeInsets.only(right: AppConstant.EDGE_GAP),
              child: _isSaving ? SizedBox(width: AppConstant.ICON_SIZE_SMALL, height: AppConstant.ICON_SIZE_SMALL, child: XLoadingIndicator()) :
              XIconButton(
                icon: FluentSystemIcons.ic_fluent_save_regular,
                size: AppConstant.ICON_SIZE,
                color: Theme.of(context).colorScheme.onPrimary,
                onTap: () =>
                    _isSaving ? () {} : _showSaveOptions(),
              ),
            ),
          if (_isSaved)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(Icons.check_circle, color: Colors.green.shade600),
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
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.blue.shade600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Loading model...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Platform.isIOS ? 'Preparing local model' : 'Please wait',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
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
                              margin: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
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
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          if (_isModelReady)
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: SafeArea(
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(16),
                  shadowColor: Colors.blue.withOpacity(0.3),
                  child: InkWell(
                    onTap: _isProcessing ? null : _showImageSourceDialog,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _isProcessing
                              ? [
                                  Theme.of(context).colorScheme.primary,
                                  Theme.of(context).colorScheme.primary,
                                ]
                              : [
                                  Theme.of(context).colorScheme.primary,
                                  Theme.of(context).colorScheme.primary,
                                ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: _isProcessing
                            ? XLoadingIndicator()
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.add_photo_alternate_outlined,
                                    color: AppConstant.COLOR_WHITE,
                                    size: AppConstant.ICON_SIZE,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _imageBytes == null
                                        ? 'Select Image'
                                        : 'Change Image',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          color: AppConstant.COLOR_WHITE,
                                        ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ImageSourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ImageSourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppConstant.EDGE_GAP),
          decoration: BoxDecoration(
            color: AppConstant.DISABLED_COLOR.withOpacity(0.8),
            borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
            border: Border.all(color: AppConstant.DISABLED_COLOR.withOpacity(0.4), width: 1),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSecondary,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: Theme.of(context).colorScheme.onPrimary),
              ),
              const XGap(gap: AppConstant.EDGE_GAP),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall
              ),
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
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: recommended
                ? Theme.of(context).colorScheme.onSecondary
                : Theme.of(context).colorScheme.onSecondary,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: recommended
                  ? AppConstant.PRIMARY_COLOR.withOpacity(0.2)
                  : AppConstant.DISABLED_COLOR.withOpacity(0.4),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSecondary,
                  borderRadius: BorderRadius.circular(12),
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
