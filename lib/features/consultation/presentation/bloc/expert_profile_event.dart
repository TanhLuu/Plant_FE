import 'package:equatable/equatable.dart';

abstract class ExpertProfileEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadAllExperts extends ExpertProfileEvent {}

class LoadExpertProfile extends ExpertProfileEvent {
  final int expertUserId;
  LoadExpertProfile(this.expertUserId);
  @override
  List<Object?> get props => [expertUserId];
}
