import '../../domain/entities/song.dart';

/// Data model for Song serialization.
/// Used for Hive local storage and API response mapping.
/// Can be extended with JSON serialization via `json_serializable` later.
class SongModel {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String artworkUrl;
  final Stringg audioUrl;
  final int durationMs;

  const SongModel({
    required this.id,
    required this.title,
    required this.artist,
    this.album = '',
    this.artworkUrl = '',
    required this.audioUrl,
    this.durationMs = 0,
  });

  /// Convert from domain entity.
  factory SongModel.fromEntity(Song song) {
    return SongModel(
      id: song.id,
      title: song.title,
      artist: song.artist,
      album: song.album,
      artworkUrl: song.artworkUrl,
      audioUrl: song.audioUrl,
      durationMs: song.duration.inMilliseconds,
    );
  }

  /// Convert to domain entity.
  Song toEntity() {
    return Song(
      id: id,
      title: title,
      artist: artist,
      album: album,
      artworkUrl: artworkUrl,
      audioUrl: audioUrl,
      duration: Duration(milliseconds: durationMs),
    );
  }

  /// Deserialize from Hive/JSON map.
  factory SongModel.fromMap(Map<String, dynamic> map) {
    return SongModel(
      id: map['id'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String,
      album: (map['album'] as String?) ?? '',
      artworkUrl: (map['artworkUrl'] as String?) ?? '',
      audioUrl: map['audioUrl'] as String,
      durationMs: (map['durationMs'] as int?) ?? 0,
    );
  }

  /// Serialize to Hive/JSON map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'artworkUrl': artworkUrl,
      'audioUrl': audioUrl,
      'durationMs': durationMs,
    };
  }
}
