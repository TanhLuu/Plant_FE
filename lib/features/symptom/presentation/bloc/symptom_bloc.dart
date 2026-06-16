import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/symptom_entity.dart';
import '../../domain/usecases/symptom_usecases.dart';

// Events
abstract class SymptomEvent extends Equatable {
  const SymptomEvent();

  @override
  List<Object?> get props => [];
}

class GetAllSymptomsEvent extends SymptomEvent {}

class RecordSymptomEvent extends SymptomEvent {
  final int plantId;
  final int symptomId;
  final SeverityLevel? severityLevel;
  final String? notes;

  const RecordSymptomEvent({
    required this.plantId,
    required this.symptomId,
    this.severityLevel,
    this.notes,
  });

  @override
  List<Object?> get props => [plantId, symptomId, severityLevel, notes];
}

class GetPlantSymptomsEvent extends SymptomEvent {
  final int plantId;

  const GetPlantSymptomsEvent(this.plantId);

  @override
  List<Object?> get props => [plantId];
}

class UpdateSymptomRecordEvent extends SymptomEvent {
  final int plantId;
  final int symptomRecordId;
  final int symptomId;
  final SeverityLevel? severityLevel;
  final String? notes;

  const UpdateSymptomRecordEvent({
    required this.plantId,
    required this.symptomRecordId,
    required this.symptomId,
    this.severityLevel,
    this.notes,
  });

  @override
  List<Object?> get props => [plantId, symptomRecordId, symptomId, severityLevel, notes];
}

class DeleteSymptomRecordEvent extends SymptomEvent {
  final int plantId;
  final int symptomRecordId;

  const DeleteSymptomRecordEvent({required this.plantId, required this.symptomRecordId});

  @override
  List<Object?> get props => [plantId, symptomRecordId];
}

class ClearSymptomMessagesEvent extends SymptomEvent {}

// States
enum SymptomStatus { initial, loading, success, error }

class SymptomState extends Equatable {
  final SymptomStatus status;
  final List<Symptom> symptoms;
  final List<PlantSymptom> plantSymptoms;
  final String? errorMessage;
  final bool recorded;
  final bool updated;
  final bool deleted;

  const SymptomState({
    this.status = SymptomStatus.initial,
    this.symptoms = const [],
    this.plantSymptoms = const [],
    this.errorMessage,
    this.recorded = false,
    this.updated = false,
    this.deleted = false,
  });

  SymptomState copyWith({
    SymptomStatus? status,
    List<Symptom>? symptoms,
    List<PlantSymptom>? plantSymptoms,
    String? errorMessage,
    bool? recorded,
    bool? updated,
    bool? deleted,
  }) {
    return SymptomState(
      status: status ?? this.status,
      symptoms: symptoms ?? this.symptoms,
      plantSymptoms: plantSymptoms ?? this.plantSymptoms,
      errorMessage: errorMessage,
      recorded: recorded ?? this.recorded,
      updated: updated ?? this.updated,
      deleted: deleted ?? this.deleted,
    );
  }

  @override
  List<Object?> get props => [status, symptoms, plantSymptoms, errorMessage, recorded, updated, deleted];
}

// BLoC
class SymptomBloc extends Bloc<SymptomEvent, SymptomState> {
  final GetAllSymptomsUseCase getAllSymptomsUseCase;
  final RecordSymptomUseCase recordSymptomUseCase;
  final GetPlantSymptomsUseCase getPlantSymptomsUseCase;
  final UpdateSymptomRecordUseCase updateSymptomRecordUseCase;
  final DeleteSymptomRecordUseCase deleteSymptomRecordUseCase;

  SymptomBloc({
    required this.getAllSymptomsUseCase,
    required this.recordSymptomUseCase,
    required this.getPlantSymptomsUseCase,
    required this.updateSymptomRecordUseCase,
    required this.deleteSymptomRecordUseCase,
  }) : super(const SymptomState()) {
    on<GetAllSymptomsEvent>(_onGetAllSymptoms);
    on<RecordSymptomEvent>(_onRecordSymptom);
    on<GetPlantSymptomsEvent>(_onGetPlantSymptoms);
    on<UpdateSymptomRecordEvent>(_onUpdateSymptomRecord);
    on<DeleteSymptomRecordEvent>(_onDeleteSymptomRecord);
    on<ClearSymptomMessagesEvent>(_onClearMessages);
  }

  Future<void> _onGetAllSymptoms(
    GetAllSymptomsEvent event,
    Emitter<SymptomState> emit,
  ) async {
    emit(state.copyWith(status: SymptomStatus.loading));

    final result = await getAllSymptomsUseCase();

    result.fold(
      (failure) => emit(state.copyWith(
        status: SymptomStatus.error,
        errorMessage: failure.message,
      )),
      (symptoms) => emit(state.copyWith(
        status: SymptomStatus.success,
        symptoms: symptoms,
      )),
    );
  }

  Future<void> _onRecordSymptom(
    RecordSymptomEvent event,
    Emitter<SymptomState> emit,
  ) async {
    emit(state.copyWith(status: SymptomStatus.loading, recorded: false));

    final result = await recordSymptomUseCase(
      plantId: event.plantId,
      symptomId: event.symptomId,
      severityLevel: event.severityLevel,
      notes: event.notes,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: SymptomStatus.error,
        errorMessage: failure.message,
      )),
      (plantSymptom) {
        final updated = [plantSymptom, ...state.plantSymptoms];
        updated.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
        emit(state.copyWith(
          status: SymptomStatus.success,
          recorded: true,
          plantSymptoms: updated,
        ));
      },
    );
  }

  Future<void> _onGetPlantSymptoms(
    GetPlantSymptomsEvent event,
    Emitter<SymptomState> emit,
  ) async {
    emit(state.copyWith(status: SymptomStatus.loading));

    final result = await getPlantSymptomsUseCase(event.plantId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: SymptomStatus.error,
        errorMessage: failure.message,
      )),
      (symptoms) => emit(state.copyWith(
        status: SymptomStatus.success,
        plantSymptoms: symptoms,
      )),
    );
  }

  Future<void> _onUpdateSymptomRecord(
    UpdateSymptomRecordEvent event,
    Emitter<SymptomState> emit,
  ) async {
    emit(state.copyWith(status: SymptomStatus.loading, updated: false));

    final result = await updateSymptomRecordUseCase(
      plantId: event.plantId,
      symptomRecordId: event.symptomRecordId,
      symptomId: event.symptomId,
      severityLevel: event.severityLevel,
      notes: event.notes,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: SymptomStatus.error,
        errorMessage: failure.message,
      )),
      (updatedSymptom) {
        final list = state.plantSymptoms
            .map((s) => s.id == updatedSymptom.id ? updatedSymptom : s)
            .toList();
        list.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
        emit(state.copyWith(
          status: SymptomStatus.success,
          updated: true,
          plantSymptoms: list,
        ));
      },
    );
  }

  Future<void> _onDeleteSymptomRecord(
    DeleteSymptomRecordEvent event,
    Emitter<SymptomState> emit,
  ) async {
    emit(state.copyWith(status: SymptomStatus.loading, deleted: false));

    final result = await deleteSymptomRecordUseCase(
      plantId: event.plantId,
      symptomRecordId: event.symptomRecordId,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: SymptomStatus.error,
        errorMessage: failure.message,
      )),
      (_) {
        final list = state.plantSymptoms
            .where((s) => s.id != event.symptomRecordId)
            .toList();
        emit(state.copyWith(
          status: SymptomStatus.success,
          deleted: true,
          plantSymptoms: list,
        ));
      },
    );
  }

  void _onClearMessages(
    ClearSymptomMessagesEvent event,
    Emitter<SymptomState> emit,
  ) {
    emit(state.copyWith(
      recorded: false,
      updated: false,
      deleted: false,
      errorMessage: null,
    ));
  }
}
