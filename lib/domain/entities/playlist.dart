import 'package:equatable/equatable.dart';
import 'song.dart';

/// Playlist entity that holds a collection of songs.
class Playlist extends Equatable {
  final String id;
  final String name;
  final String? artworkUrl;
  final List<Song> songs;
  final DateTime createdAt;

  const Playlist({
    required this.id,
    required this.name,
    this.artworkUrl,
    this.songs = const [],
    required this.createdAt,
  });

  Playlist copyWith({
    String? id,
    String? name,
    String? artworkUrl,
    List<Song>? songs,
    DateTime? createdAt,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      songs: songs ?? this.songs,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name];
}
