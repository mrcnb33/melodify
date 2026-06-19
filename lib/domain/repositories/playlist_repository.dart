import '../entities/song.dart';
import '../entities/playlist.dart';

/// Abstract repository for playlist and favorites operations.
abstract class PlaylistRepository {
  /// Get all playlists (including favorites).
  Future<List<Playlist>> getPlaylists();

  /// Create a new playlist.
  Future<Playlist> createPlaylist(String name);

  /// Delete a playlist.
  Future<void> deletePlaylist(String playlistId);

  /// Add a song to a playlist.
  Future<void> addSongToPlaylist(String playlistId, Song song);

  /// Remove a song from a playlist.
  Future<void> removeSongFromPlaylist(String playlistId, String songId);

  /// Check if a song is in favorites.
  Future<bool> isFavorite(String songId);

  /// Toggle favorite status for a song.
  Future<bool> toggleFavorite(Song song);

  /// Get all favorite songs.
  Future<List<Song>> getFavorites();
}
