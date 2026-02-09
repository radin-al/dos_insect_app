import 'package:bloc/bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/domain/entities/detectable.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/domain/repositories/detectable_repository.dart';
part 'detectable_event.dart';
part 'detectable_state.dart';

class AdminDetectableBloc extends Bloc<AdminDetectableEvent, AdminDetectableState> {
  final AdminDetectableRepository repository;
  AdminDetectableBloc(this.repository) : super(AdminBookInitial()) {
    on<AdminLoadDetectables>((event, emit) async {
      emit(AdminBookLoading());
      await emit.forEach<List<Detectable>>(
        repository.getDetectablesData(),
        onData: (detectables) => AdminBookLoaded(detectables: detectables),
        onError: (e, _) => AdminBookError("Failed to load detectables"),
      );
    });
    on<AdminCreateDetectable>((event, emit) async {
      emit(AdminUploadingPostState());
      try {
        await repository.createDetectable(
          event.detectable,
          event.images,
          event.thumbnailIndex,
        );
        emit(BookCreatedState());
      } catch (e) {
        emit(BookErrorActionState(e.toString()));
      }
    });
    on<AdminUpdateDetectable>((event, emit) async {
      emit(AdminUploadingPostState());
      try {
        await repository.updateDetectable(
          event.detectable,
          event.additionalImages,
          event.imagesToRemove,
          event.selectedThumbnail,
        );
        emit(BookUpdatedState());
      } catch (e) {
        emit(AdminErrorActionState(e.toString()));
      }
    });
    on<AdminDeleteDetectable>((event, emit) async {
      try {
        await repository.deleteDetectable(event.detectableUID);
        emit(BookDeletedState());
      } catch (e) {
        emit(BookErrorActionState(e.toString()));
      }
    });
    on<NavigateToViewAdminDetectablePageEvent>((event, emit) {
      emit(NavigateToAdminViewBookPageState(detectable: event.detectable));
    });
    on<NavigateToEditAdminDetectablePageEvent>((event, emit) async {
      try {
        emit(NavigateToEditBookPageState(
          detectable: event.detectable,
        ));
      } catch (e) {
        emit(BookErrorActionState("Failed to load data: ${e.toString()}"));
      }
    });
    on<NavigateToCreateDetectablePageEvent>((event, emit) async {
      try {
        emit(NavigateToCreateBookPageState());
      } catch (e) {
        emit(BookErrorActionState("Failed to load data: ${e.toString()}"));
      }
    });
  }
}
