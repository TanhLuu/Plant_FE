import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/expert_profile_datasource.dart';
import 'expert_profile_event.dart';
import 'expert_profile_state.dart';

class ExpertProfileBloc extends Bloc<ExpertProfileEvent, ExpertProfileState> {
  final ExpertProfileRemoteDataSource _dataSource;

  ExpertProfileBloc(this._dataSource) : super(ExpertProfileInitial()) {
    on<LoadAllExperts>(_onLoadAllExperts);
    on<LoadExpertProfile>(_onLoadExpertProfile);
  }

  Future<void> _onLoadAllExperts(
    LoadAllExperts event,
    Emitter<ExpertProfileState> emit,
  ) async {
    emit(ExpertProfileLoading());
    try {
      final experts = await _dataSource.getAllExperts();
      emit(ExpertListLoaded(experts));
    } catch (e) {
      emit(ExpertProfileError(e.toString()));
    }
  }

  Future<void> _onLoadExpertProfile(
    LoadExpertProfile event,
    Emitter<ExpertProfileState> emit,
  ) async {
    emit(ExpertProfileLoading());
    try {
      final profile = await _dataSource.getExpertProfile(event.expertUserId);
      emit(ExpertProfileLoaded(profile));
    } catch (e) {
      emit(ExpertProfileError(e.toString()));
    }
  }
}
