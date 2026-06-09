import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/growth_log_entity.dart';

abstract class GrowthRepository {
  Future<Either<Failure, GrowthLog>> logGrowth(int plantId, CreateGrowthLogParams params);
  Future<Either<Failure, List<GrowthLog>>> getGrowthHistory(int plantId);
}
