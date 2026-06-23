import '../datasources/admin_remote_datasource.dart';
import '../models/admin_models.dart';
import '../models/consultation_models.dart';

class AdminRepository {
  final AdminRemoteDataSource _remoteDataSource;

  AdminRepository(this._remoteDataSource);

  Future<AdminDashboardModel> getStats() async {
    return await _remoteDataSource.getStats();
  }

  Future<List<UserModel>> getAllUsers() async {
    return await _remoteDataSource.getAllUsers();
  }

  Future<UserModel> getUserById(int id) async {
    return await _remoteDataSource.getUserById(id);
  }

  Future<void> deleteUser(int id) async {
    return await _remoteDataSource.deleteUser(id);
  }

  Future<UserModel> promoteToExpert(int id) async {
    return await _remoteDataSource.promoteToExpert(id);
  }

  Future<List<UserModel>> getAllExperts() async {
    return await _remoteDataSource.getAllExperts();
  }

  Future<List<ConsultationModel>> getAllConsultations() async {
    return await _remoteDataSource.getAllConsultations();
  }

  Future<int> getPendingConsultationsCount() async {
    return await _remoteDataSource.getPendingConsultationsCount();
  }
}
