import 'package:bloc/bloc.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/domain/entities/detectable.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/domain/repositories/detectable_repository.dart';
part 'detectable_event.dart';
part 'detectable_state.dart';

class UserDetectableBloc extends Bloc<UserDetectableEvent, UserDetectableState> {
  final UserDetectableRepository repository;
  UserDetectableBloc(this.repository) : super(UserDetectableInitialState()) {
    on<UserLoadDetectableEvent>((event, emit) async {
      emit(UserDetectableLoadingState());
      await emit.forEach<List<UserDetectable>>(
        repository.getDetectablesData(),
        onData: (detectables) => UserDetectableLoadedState(detectables: detectables),
        onError: (e, _) => UserDetectableErrorState("Failed to load detectables"),
      );
    });

    on<NavigateToViewDetectableEvent>((event, emit) {
      emit(NavigateToViewDetectableState(detectable: event.detectable));
    });
  }
}
