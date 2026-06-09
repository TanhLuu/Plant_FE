import 'package:equatable/equatable.dart';

abstract class AdminEvent extends Equatable {
  const AdminEvent();

  @override
  List<Object?> get props => [];
}

class LoadAdminStats extends AdminEvent {}

class LoadAllUsers extends AdminEvent {}

class LoadAllExperts extends AdminEvent {}

class DeleteUser extends AdminEvent {
  final int userId;

  const DeleteUser(this.userId);

  @override
  List<Object?> get props => [userId];
}

class PromoteToExpert extends AdminEvent {
  final int userId;

  const PromoteToExpert(this.userId);

  @override
  List<Object?> get props => [userId];
}

class LoadAllConsultations extends AdminEvent {}
