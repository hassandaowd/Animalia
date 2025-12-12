import '../../domain/entities/animal.dart';
import '../../domain/repositories/animal_repository.dart';
import '../datasources/animal_remote_data_source.dart';

class AnimalRepositoryImpl implements AnimalRepository {
  final AnimalRemoteDataSource remoteDataSource;
  AnimalRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Animal>> getAnimals() async {
    final models = await remoteDataSource.fetchAnimals();
    return models.map((m) => m.toEntity()).toList();
  }
}