import 'package:equatable/equatable.dart';

/// Core song entity used across the application.
class Song extends Equatable {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String artworkUrl;
  final String audioUrl;
  final Duration duration;
  final List<LyricLine> lyrics;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    this.album = '',
    this.artworkUrl = '',
    required this.audioUrl,
    this.duration = Duration.zero,
    this.lyrics = const [],
  });

  Song copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    String? artworkUrl,
    String? audioUrl,
    Duration? duration,
    List<LyricLine>? lyrics,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      audioUrl: audioUrl ?? this.audioUrl,
      duration: duration ?? this.duration,
      lyrics: lyrics ?? this.lyrics,
    );
  }

  @override
  List<Object?> get props => [id, title, artist, audioUrl];
}

/// A single line of lyrics with optional timestamp for synced lyrics.
class LyricLine extends Equatable {
  final String text;
  final Duration? timestamp;

  const LyricLine({
    required this.text,
    this.timestamp,
  });

  @override
  List<Object?> get props => [text, timestamp];
}
