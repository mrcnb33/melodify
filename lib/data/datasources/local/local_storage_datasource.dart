import 'package:hive/hive.dart';
import '../../../domain/entities/song.dart';
import '../../../domain/entities/playlist.dart';

/// Local data source using Hive for persistent storage.
/// Manages recently played, favorites, and playlists.
class LocalStorageDataSource {
  static const String _recentlyPlayedBox = 'recently_played';
  static const String _favoritesBox = 'favorites';
  static const String _playlistsBox = 'playlists';
  static const String _playlistSongsBox = 'playlist_songs';
  static const int _maxRecentlyPlayed = 20;

  /// Initialize all Hive boxes.
  static Future<void> initialize() async {
    await Hive.openBox<Map>(_recentlyPlayedBox);
    await Hive.openBox<Map>(_favoritesBox);
    await Hive.openBox<Map>(_playlistsBox);
    await Hive.openBox<List>(_playlistSongsBox);
  }

  // --- Recently Played ---

  Future<List<Song>> getRecentlyPlayed() async {
    final box = Hive.box<Map>(_recentlyPlayedBox);
    final songs = <Song>[];
    // Keys are stored in reverse order (newest first)
    for (final key in box.keys.toList().reversed) {
      final data = box.get(key);
      if (data != null) {
        songs.add(_songFromMap(Map<String, dynamic>.from(data)));
      }
    }
    return songs.take(_maxRecentlyPlayed).toList();
  }

  Future<void> addToRecentlyPlayed(Song song) async {
    final box = Hive.box<Map>(_recentlyPlayedBox);
    // Remove if already exists to avoid duplicates
    await box.delete(song.id);
    // Add with timestamp key for ordering
    await box.put(song.id, _songToMap(song));
    // Trim to max size
    if (box.length > _maxRecentlyPlayed) {
      final firstKey = box.keys.first;
      await box.delete(firstKey);
    }
  }

  // --- Favorites ---

  Future<List<Song>> getFavorites() async {
    final box = Hive.box<Map>(_favoritesBox);
    return box.values
        .map((data) => _songFromMap(Map<String, dynamic>.from(data)))
        .toList();
  }

  Future<bool> isFavorite(String songId) async {
    final box = Hive.box<Map>(_favoritesBox);
    return box.containsKey(songId);
  }

  Future<bool> toggleFavorite(Song song) async {
    final box = Hive.box<Map>(_favoritesBox);
    if (box.containsKey(song.id)) {
      await box.delete(song.id);
      return false;
    } else {
      await box.put(song.id, _songToMap(song));
      return true;
    }
  }

  // --- Playlists ---

  Future<List<Playlist>> getPlaylists() async {
    final box = Hive.box<Map>(_playlistsBox);
    final songsBox = Hive.box<List>(_playlistSongsBox);
    final playlists = <Playlist>[];

    for (final key in box.keys) {
      final data = Map<String, dynamic>.from(box.get(key)!);
      final songsList = songsBox.get(key);
      final songs = songsList != null
          ? songsList
              .map((s) => _songFromMap(Map<String, dynamic>.from(s as Map)))
              .toList()
          : <Song>[];
      playlists.add(Playlist(
        id: data['id'] as String,
        name: data['name'] as String,
        artworkUrl: data['artworkUrl'] as String?,
        songs: songs,
        createdAt: DateTime.parse(data['createdAt'] as String),
      ));
    }
    return playlists;
  }

  Future<Playlist> createPlaylist(String name) async {
    final box = Hive.box<Map>(_playlistsBox);
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final playlist = Playlist(
      id: id,
      name: name,
      createdAt: DateTime.now(),
    );
    await box.put(id, {
      'id': id,
      'name': name,
      'artworkUrl': null,
      'createdAt': playlist.createdAt.toIso8601String(),
    });
    return playlist;
  }

  Future<void> deletePlaylist(String playlistId) async {
    final box = Hive.box<Map>(_playlistsBox);
    final songsBox = Hive.box<List>(_playlistSongsBox);
    await box.delete(playlistId);
    await songsBox.delete(playlistId);
  }

  Future<void> addSongToPlaylist(String playlistId, Song song) async {
    final songsBox = Hive.box<List>(_playlistSongsBox);
    final existing = songsBox.get(playlistId)?.cast<Map>() ?? <Map>[];
    // Check for duplicates
    if (existing.any((s) => s['id'] == song.id)) return;
    existing.add(_songToMap(song));
    await songsBox.put(playlistId, existing);
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    final songsBox = Hive.box<List>(_playlistSongsBox);
    final existing = songsBox.get(playlistId)?.cast<Map>() ?? <Map>[];
    existing.removeWhere((s) => s['id'] == songId);
    await songsBox.put(playlistId, existing);
  }

  // --- Serialization helpers ---

  Map<String, dynamic> _songToMap(Song song) {
    return {
      'id': song.id,
      'title': song.title,
      'artist': song.artist,
      'album': song.album,
      'artworkUrl': song.artworkUrl,
      'audioUrl': song.audioUrl,
      'durationMs': song.duration.inMilliseconds,
    };
  }

  Song _songFromMap(Map<String, dynamic> map) {
    return Song(
      id: map['id'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String,
      album: (map['album'] as String?) ?? '',
      artworkUrl: (map['artworkUrl'] as String?) ?? '',
      audioUrl: map['audioUrl'] as String,
      duration: Duration(milliseconds: (map['durationMs'] as int?) ?? 0),
    );
  }
}
