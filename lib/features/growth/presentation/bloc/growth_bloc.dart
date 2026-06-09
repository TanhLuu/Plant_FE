import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/growth_log_entity.dart';
import '../../domain/usecases/growth_usecases.dart';

// Events
abstract class GrowthEvent extends Equatable {
  const GrowthEvent();

  @override
  List<Object?> get props => [];
}

class LogGrowthEvent extends GrowthEvent {
  final int plantId;
  final double? heightCm;
  final int? leafCount;
  final String? notes;

  const LogGrowthEvent({
    required this.plantId,
    this.heightCm,
    this.leafCount,
    this.notes,
  });

  @override
  List<Object?> get props => [plantId, heightCm, leafCount, notes];
}

class GetGrowthHistoryEvent extends GrowthEvent {
  final int plantId;

  const GetGrowthHistoryEvent(this.plantId);

  @override
  List<Object?> get props => [plantId];
}

class ClearGrowthMessagesEvent extends GrowthEvent {}

// States
enum GrowthStatus { initial, loading, success, error }

class GrowthState extends Equatable {
  final GrowthStatus status;
  final List<GrowthLog> growthLogs;
  final String? errorMessage;
  final bool logged;

  const GrowthState({
    this.status = GrowthStatus.initial,
    this.growthLogs = const [],
    this.errorMessage,
    this.logged = false,
  });

  GrowthState copyWith({
    GrowthStatus? status,
    List<GrowthLog>? growthLogs,
    String? errorMessage,
    bool? logged,
  }) {
    return GrowthState(
      status: status ?? this.status,
      growthLogs: growthLogs ?? this.growthLogs,
      errorMessage: errorMessage ?? this.errorMessage,
      logged: logged ?? this.logged,
    );
  }

  @override
  List<Object?> get props => [status, growthLogs, errorMessage, logged];
}

// BLoC
class GrowthBloc extends Bloc<GrowthEvent, GrowthState> {
  final LogGrowthUseCase logGrowthUseCase;
  final GetGrowthHistoryUseCase getGrowthHistoryUseCase;

  GrowthBloc({
    required this.logGrowthUseCase,
    required this.getGrowthHistoryUseCase,
  }) : super(const GrowthState()) {
    on<LogGrowthEvent>(_onLogGrowth);
    on<GetGrowthHistoryEvent>(_onGetGrowthHistory);
    on<ClearGrowthMessagesEvent>(_onClearMessages);
  }

  Future<void> _onLogGrowth(
    LogGrowthEvent event,
    Emitter<GrowthState> emit,
  ) async {
    emit(state.copyWith(status: GrowthStatus.loading, logged: false));

    final result = await logGrowthUseCase(
      event.plantId,
      CreateGrowthLogParams(
        heightCm: event.heightCm,
        leafCount: event.leafCount,
        notes: event.notes,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: GrowthStatus.error,
        errorMessage: failure.message,
      )),
      (growthLog) {
        final updated = [growthLog, ...state.growthLogs];
        emit(state.copyWith(
          status: GrowthStatus.success,
          logged: true,
          growthLogs: updated,
        ));
      },
    );
  }

  Future<void> _onGetGrowthHistory(
    GetGrowthHistoryEvent event,
    Emitter<GrowthState> emit,
  ) async {
    emit(state.copyWith(status: GrowthStatus.loading));

    final result = await getGrowthHistoryUseCase(event.plantId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: GrowthStatus.error,
        errorMessage: failure.message,
      )),
      (logs) => emit(state.copyWith(
        status: GrowthStatus.success,
        growthLogs: logs,
      )),
    );
  }

  void _onClearMessages(
    ClearGrowthMessagesEvent event,
    Emitter<GrowthState> emit,
  ) {
    emit(state.copyWith(
      logged: false,
      errorMessage: null,
    ));
  }
}
