part of 'detectable_bloc.dart';
abstract class AdminDetectableEvent {}

class AdminLoadDetectables extends AdminDetectableEvent {}

class LoadYearLevelsEvent extends AdminDetectableEvent {}

class AdminCreateDetectable extends AdminDetectableEvent {
  final Detectable detectable;
  final List<XFile> images;
  final int thumbnailIndex;
  AdminCreateDetectable({
    required this.detectable,
    required this.images,
    required this.thumbnailIndex,
  });
}

class AdminUpdateDetectable extends AdminDetectableEvent {
  final Detectable detectable;
  final List<XFile> additionalImages;
  final List<String> imagesToRemove;
  final dynamic selectedThumbnail;
  AdminUpdateDetectable({
    required this.detectable,
    required this.additionalImages,
    required this.imagesToRemove,
    required this.selectedThumbnail,
  });
}

class AdminDeleteDetectable extends AdminDetectableEvent {
  final String detectableUID;
  AdminDeleteDetectable({required this.detectableUID});
}

class NavigateToViewAdminDetectablePageEvent extends AdminDetectableEvent {
  final Detectable detectable;
  NavigateToViewAdminDetectablePageEvent({required this.detectable});
}

class NavigateToEditAdminDetectablePageEvent extends AdminDetectableEvent {
  final Detectable detectable;
  NavigateToEditAdminDetectablePageEvent({
    required this.detectable,
  });
}

class NavigateToCreateDetectablePageEvent extends AdminDetectableEvent {}
