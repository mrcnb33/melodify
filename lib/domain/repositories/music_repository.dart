import '../entities/song.dart';

/// Abstract repository for music data operations.
/// Easily replaceable with any backend implementation.
abstract class MusicRepository {
  /// Search songs by query string.
  Future<List<Song>> searchSongs(String query);

  /// Get trending songs.
  Future<List<Song>> getTrendingSongs();

  /// Get recommended songs.
  Future<List<Song>> getRecommendedSongs();

  /// Get recently played songs.
  Future<List<Song>> getRecentlyPlayed();

  /// Add a song to recently played.
  Future<void> addToRecentlyPlayed(Song song);

  /// Get lyrics for a song by its ID.
  Future<List<LyricLine>> getLyrics(String songId);
}
