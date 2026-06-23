import 'package:equatable/equatable.dart';
import '../../data/models/chat_models.dart';

abstract class ExpertProfileState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ExpertProfileInitial extends ExpertProfileState {}

class ExpertProfileLoading extends ExpertProfileState {}

class ExpertListLoaded extends ExpertProfileState {
  final List<ExpertProfileModel> experts;
  ExpertListLoaded(this.experts);
  @override
  List<Object?> get props => [experts];
}

class ExpertProfileLoaded extends ExpertProfileState {
  final ExpertProfileModel profile;
  ExpertProfileLoaded(this.profile);
  @override
  List<Object?> get props => [profile];
}

class ExpertProfileError extends ExpertProfileState {
  final String message;
  ExpertProfileError(this.message);
  @override
  List<Object?> get props => [message];
}
