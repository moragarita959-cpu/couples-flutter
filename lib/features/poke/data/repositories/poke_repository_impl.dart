import '../../domain/entities/poke_event.dart';
import '../../domain/repositories/poke_repository.dart';
import '../datasources/poke_mock_data_source.dart';

class PokeRepositoryImpl implements PokeRepository {
  const PokeRepositoryImpl(this._dataSource);

  final PokeMockDataSource _dataSource;

  @override
  Future<PokeEvent> sendPoke() {
    return _dataSource.sendPoke();
  }

  @override
  Future<PokeEvent?> getLastPoke() {
    return _dataSource.getLastPoke();
  }

  @override
  Future<List<PokeEvent>> getPokeEvents() {
    return _dataSource.getPokeEvents();
  }
}
