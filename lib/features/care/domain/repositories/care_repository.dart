import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/care_log_entity.dart';

abstract class CareRepository {
  Future<Either<Failure, CareLog>> logCareAction(int plantId, CreateCareLogParams params);
  Future<Either<Failure, List<CareLog>>> getCareHistory(int plantId);
}
