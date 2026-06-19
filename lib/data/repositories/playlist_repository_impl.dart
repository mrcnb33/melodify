import '../../domain/entities/song.dart';
import '../../domain/entities/playlist.dart';
import '../../domain/repositories/playlist_repository.dart';
import '../datasources/local/local_storage_datasource.dart';

/// Concrete implementation of PlaylistRepository using local storage.
class PlaylistRepositoryImpl implements PlaylistRepository {
  final LocalStorageDataSource _localDataSource;

  PlaylistRepositoryImpl({required LocalStorageDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<List<Playlist>> getPlaylists() {
    return _localDataSource.getPlaylists();
  }

  @override
  Future<Playlist> createPlaylist(String name) {
    return _localDataSource.createPlaylist(name);
  }

  @override
  Future<void> deletePlaylist(String playlistId) {
    return _localDataSource.deletePlaylist(playlistId);
  }

  @override
  Future<void> addSongToPlaylist(String playlistId, Song song) {
    return _localDataSource.addSongToPlaylist(playlistId, song);
  }

  @override
  Future<void> removeSongFromPlaylist(String playlistId, String songId) {
    return _localDataSource.removeSongFromPlaylist(playlistId, songId);
  }

  @override
  Future<bool> isFavorite(String songId) {
    return _localDataSource.isFavorite(songId);
  }

  @override
  Future<bool> toggleFavorite(Song song) {
    return _localDataSource.toggleFavorite(song);
  }

  @override
  Future<List<Song>> getFavorites() {
    return _localDataSource.getFavorites();
  }
}
