import '../../domain/entities/playlist.dart';
import '../../domain/entities/song.dart';
import 'song_model.dart';

/// Data model for Playlist serialization.
/// Used for Hive local storage and API response mapping.
class PlaylistModel {
  final String id;
  final String name;
  final String? artworkUrl;
  final List<SongModel> songs;
  final String createdAt;

  const PlaylistModel({
    required this.id,
    required this.name,
    this.artworkUrl,
    this.songs = const [],
    required this.createdAt,
  });

  /// Convert from domain entity.
  factory PlaylistModel.fromEntity(Playlist playlist) {
    return PlaylistModel(
      id: playlist.id,
      name: playlist.name,
      artworkUrl: playlist.artworkUrl,
      songs: playlist.songs.map((s) => SongModel.fromEntity(s)).toList(),
      createdAt: playlist.createdAt.toIso8601String(),
    );
  }

  /// Convert to domain entity.
  Playlist toEntity() {
    return Playlist(
      id: id,
      name: name,
      artworkUrl: artworkUrl,
      songs: songs.map((s) => s.toEntity()).toList(),
      createdAt: DateTime.parse(createdAt),
    );
  }

  /// Deserialize from Hive/JSON map.
  factory PlaylistModel.fromMap(Map<String, dynamic> map,
      {List<Song>? songEntities}) {
    return PlaylistModel(
      id: map['id'] as String,
      name: map['name'] as String,
      artworkUrl: map['artworkUrl'] as String?,
      songs: songEntities != null
          ? songEntities.map((s) => SongModel.fromEntity(s)).toList()
          : [],
      createdAt: map['createdAt'] as String,
    );
  }

  /// Serialize to Hive/JSON map (without songs, stored separately).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'artworkUrl': artworkUrl,
      'createdAt': createdAt,
    };
  }
}
