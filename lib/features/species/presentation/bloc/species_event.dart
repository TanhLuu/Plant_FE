import 'package:equatable/equatable.dart';

abstract class SpeciesEvent extends Equatable {
  const SpeciesEvent();

  @override
  List<Object?> get props => [];
}

class GetAllSpeciesEvent extends SpeciesEvent {
  const GetAllSpeciesEvent();
}

class GetSpeciesByIdEvent extends SpeciesEvent {
  final int speciesId;

  const GetSpeciesByIdEvent(this.speciesId);

  @override
  List<Object?> get props => [speciesId];
}
