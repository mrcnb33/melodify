import '../../domain/entities/song.dart';
import '../../domain/repositories/music_repository.dart';
import '../datasources/remote/jiosaavn_datasource.dart';
import '../datasources/local/local_storage_datasource.dart';

/// Concrete implementation of MusicRepository using JioSaavn API.
///
/// - Search, trending, and recommended data come from JioSaavn (real full songs).
/// - Recently played is stored locally via Hive.
/// - Lyrics fetched from JioSaavn when available, otherwise placeholder.
///
/// To swap to a different backend, create a new implementation of
/// [MusicRepository] and update the provider in app_providers.dart.
class MusicRepositoryImpl implements MusicRepository {
  final JioSaavnDataSource _remoteDataSource;
  final LocalStorageDataSource _localDataSource;

  MusicRepositoryImpl({
    required JioSaavnDataSource remoteDataSource,
    required LocalStorageDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<List<Song>> searchSongs(String query) {
    return _remoteDataSource.search(query);
  }

  @override
  Future<List<Song>> getTrendingSongs() {
    return _remoteDataSource.getTrending();
  }

  @override
  Future<List<Song>> getRecommendedSongs() {
    return _remoteDataSource.getRecommended();
  }

  @override
  Future<List<Song>> getRecentlyPlayed() {
    return _localDataSource.getRecentlyPlayed();
  }

  @override
  Future<void> addToRecentlyPlayed(Song song) {
    return _localDataSource.addToRecentlyPlayed(song);
  }

  @override
  Future<List<LyricLine>> getLyrics(String songId) {
    return _remoteDataSource.getLyrics(songId);
  }
}
