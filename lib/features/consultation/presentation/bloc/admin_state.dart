import 'package:equatable/equatable.dart';
import '../../data/models/admin_models.dart';
import '../../data/models/consultation_models.dart';

abstract class AdminState extends Equatable {
  const AdminState();

  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

class AdminStatsLoaded extends AdminState {
  final AdminDashboardModel stats;

  const AdminStatsLoaded(this.stats);

  @override
  List<Object?> get props => [stats];
}

class AdminUsersLoaded extends AdminState {
  final List<UserModel> users;

  const AdminUsersLoaded(this.users);

  @override
  List<Object?> get props => [users];
}

class AdminExpertsLoaded extends AdminState {
  final List<UserModel> experts;

  const AdminExpertsLoaded(this.experts);

  @override
  List<Object?> get props => [experts];
}

class AdminConsultationsLoaded extends AdminState {
  final List<ConsultationModel> consultations;

  const AdminConsultationsLoaded(this.consultations);

  @override
  List<Object?> get props => [consultations];
}

class AdminUserDeleted extends AdminState {}

class AdminUserPromoted extends AdminState {
  final UserModel user;

  const AdminUserPromoted(this.user);

  @override
  List<Object?> get props => [user];
}

class AdminError extends AdminState {
  final String message;

  const AdminError(this.message);

  @override
  List<Object?> get props => [message];
}
