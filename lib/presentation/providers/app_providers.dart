import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/jiosaavn_datasource.dart';
import '../../data/datasources/local/local_storage_datasource.dart';
import '../../data/repositories/music_repository_impl.dart';
import '../../data/repositories/playlist_repository_impl.dart';
import '../../data/services/audio_player_service.dart';
import '../../domain/repositories/music_repository.dart';
import '../../domain/repositories/playlist_repository.dart';
import '../../domain/entities/song.dart';
import '../../domain/entities/playlist.dart';
import '../../main.dart' show audioHandler;

// --- Core service providers ---

/// Audio player service – shared singleton wrapping the global audio handler.
final audioPlayerProvider = ChangeNotifierProvider<AudioPlayerService>((ref) {
  return AudioPlayerService(audioHandler);
});

/// Local storage data source.
final localStorageProvider = Provider<LocalStorageDataSource>((ref) {
  return LocalStorageDataSource();
});

/// JioSaavn API data source – full-length song streaming, no auth needed.
final jioSaavnDataSourceProvider = Provider<JioSaavnDataSource>((ref) {
  return JioSaavnDataSource();
});

// --- Repository providers ---

/// Music repository using JioSaavn for remote data and Hive for local data.
final musicRepositoryProvider = Provider<MusicRepository>((ref) {
  return MusicRepositoryImpl(
    remoteDataSource: ref.read(jioSaavnDataSourceProvider),
    localDataSource: ref.read(localStorageProvider),
  );
});

final playlistRepositoryProvider = Provider<PlaylistRepository>((ref) {
  return PlaylistRepositoryImpl(
    localDataSource: ref.read(localStorageProvider),
  );
});

// --- Data providers ---

/// Trending songs from JioSaavn.
final trendingSongsProvider = FutureProvider<List<Song>>((ref) {
  return ref.read(musicRepositoryProvider).getTrendingSongs();
});

/// Recommended songs (curated mix from JioSaavn search).
final recommendedSongsProvider = FutureProvider<List<Song>>((ref) {
  return ref.read(musicRepositoryProvider).getRecommendedSongs();
});

/// Recently played songs (stored locally via Hive).
final recentlyPlayedProvider = FutureProvider<List<Song>>((ref) {
  return ref.read(musicRepositoryProvider).getRecentlyPlayed();
});

/// Search results from JioSaavn API.
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<Song>>((ref) {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return Future.value([]);
  return ref.read(musicRepositoryProvider).searchSongs(query);
});

/// Playlists list.
final playlistsProvider = FutureProvider<List<Playlist>>((ref) {
  return ref.read(playlistRepositoryProvider).getPlaylists();
});

/// Favorites list.
final favoritesProvider = FutureProvider<List<Song>>((ref) {
  return ref.read(playlistRepositoryProvider).getFavorites();
});

/// Check if specific song is favorited.
final isFavoriteProvider = FutureProvider.family<bool, String>((ref, songId) {
  return ref.read(playlistRepositoryProvider).isFavorite(songId);
});

/// Lyrics for a song.
final lyricsProvider = FutureProvider.family<List<LyricLine>, String>((ref, songId) {
  return ref.read(musicRepositoryProvider).getLyrics(songId);
});

// --- Navigation state ---
final currentNavIndexProvider = StateProvider<int>((ref) => 0);

/// Lyrics sheet visibility toggle.
final showLyricsProvider = StateProvider<bool>((ref) => false);
