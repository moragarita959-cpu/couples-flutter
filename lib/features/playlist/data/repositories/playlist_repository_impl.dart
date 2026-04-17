import '../../domain/entities/song.dart';
import '../../domain/entities/song_review.dart';
import '../../domain/repositories/playlist_repository.dart';
import '../datasources/playlist_mock_data_source.dart';

class PlaylistRepositoryImpl implements PlaylistRepository {
  const PlaylistRepositoryImpl(this._dataSource);

  final PlaylistMockDataSource _dataSource;

  @override
  Future<Song> addSong(String name, String artist) {
    return _dataSource.addSong(name, artist);
  }

  @override
  Future<List<Song>> getSongs() {
    return _dataSource.getSongs();
  }

  @override
  Future<void> toggleSongPreference(String songId, SongPreference value) {
    return _dataSource.toggleSongPreference(songId, value);
  }

  @override
  Future<SongReview> addOrUpdateReview(
    String songId,
    String content,
    List<String> styleTags,
    int atmosphereScore,
    int resonanceScore,
    int shareScore,
    ReviewAuthor author,
  ) {
    return _dataSource.addOrUpdateReview(
      songId,
      content,
      styleTags,
      atmosphereScore,
      resonanceScore,
      shareScore,
      author,
    );
  }

  @override
  Future<List<SongReview>> getReviews(String songId) {
    return _dataSource.getReviews(songId);
  }
}
