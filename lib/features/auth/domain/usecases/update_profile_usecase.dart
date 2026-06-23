import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

class UpdateProfileUseCase {
  final AuthRepository repository;

  UpdateProfileUseCase(this.repository);

  Future<Either<Failure, User>> call({
    required String fullName,
    String? avatarUrl,
  }) {
    return repository.updateProfile(
      fullName: fullName,
      avatarUrl: avatarUrl,
    );
  }
}
