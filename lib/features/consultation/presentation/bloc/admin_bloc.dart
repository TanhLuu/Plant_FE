import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/admin_repository.dart';
import 'admin_event.dart';
import 'admin_state.dart';

class AdminBloc extends Bloc<AdminEvent, AdminState> {
  final AdminRepository _repository;

  AdminBloc(this._repository) : super(AdminInitial()) {
    on<LoadAdminStats>(_onLoadAdminStats);
    on<LoadAllUsers>(_onLoadAllUsers);
    on<LoadAllExperts>(_onLoadAllExperts);
    on<DeleteUser>(_onDeleteUser);
    on<PromoteToExpert>(_onPromoteToExpert);
    on<LoadAllConsultations>(_onLoadAllConsultations);
  }

  Future<void> _onLoadAdminStats(
    LoadAdminStats event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());
    try {
      final stats = await _repository.getStats();
      emit(AdminStatsLoaded(stats));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onLoadAllUsers(
    LoadAllUsers event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());
    try {
      final users = await _repository.getAllUsers();
      emit(AdminUsersLoaded(users));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onLoadAllExperts(
    LoadAllExperts event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());
    try {
      final experts = await _repository.getAllExperts();
      emit(AdminExpertsLoaded(experts));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onDeleteUser(
    DeleteUser event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());
    try {
      await _repository.deleteUser(event.userId);
      emit(AdminUserDeleted());
      add(LoadAllUsers());
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onPromoteToExpert(
    PromoteToExpert event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());
    try {
      final user = await _repository.promoteToExpert(event.userId);
      emit(AdminUserPromoted(user));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onLoadAllConsultations(
    LoadAllConsultations event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());
    try {
      final consultations = await _repository.getAllConsultations();
      emit(AdminConsultationsLoaded(consultations));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }
}
