import 'dart:math';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../domain/entities/song.dart';

/// Repeat mode for the player.
enum RepeatMode { off, one, all }

/// Audio handler for background playback and notification controls.
/// Extends [BaseAudioHandler] to integrate with the OS media session,
/// enabling notification bar controls and lock screen playback.
class MelodifyAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();

  // --- Queue management ---
  List<Song> _queue = [];
  List<Song> _originalQueue = []; // For un-shuffling
  int _currentIndex = -1;
  Song? _currentSong;

  // --- Playback state ---
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _isShuffled = false;
  RepeatMode _repeatMode = RepeatMode.off;
  double _playbackSpeed = 1.0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _error;

  // --- Callback for UI updates ---
  VoidCallback? onStateChanged;

  // --- Getters ---
  AudioPlayer get player => _player;
  List<Song> get songQueue => _queue;
  int get currentIndex => _currentIndex;
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get isShuffled => _isShuffled;
  RepeatMode get repeatMode => _repeatMode;
  double get playbackSpeed => _playbackSpeed;
  Duration get position => _position;
  Duration get songDuration => _duration;
  String? get error => _error;
  bool get hasNext =>
      _currentIndex < _queue.length - 1 || _repeatMode == RepeatMode.all;
  bool get hasPrevious => _currentIndex > 0;

  MelodifyAudioHandler() {
    _initStreams();
  }

  /// Notify listeners (usually ChangeNotifier wrapper).
  void _notify() {
    onStateChanged?.call();
  }

  /// Update the media notification with current playback state.
  void _updatePlaybackState() {
    playbackState.add(PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        _isPlaying ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: _isLoading
          ? AudioProcessingState.loading
          : _isPlaying
              ? AudioProcessingState.ready
              : AudioProcessingState.idle,
      playing: _isPlaying,
      updatePosition: _position,
      speed: _playbackSpeed,
    ));
  }

  /// Update the media item in the notification (song info).
  void _updateMediaItem(Song song) {
    mediaItem.add(MediaItem(
      id: song.id,
      album: song.album,
      title: song.title,
      artist: song.artist,
      duration: song.duration,
      artUri: song.artworkUrl.isNotEmpty ? Uri.parse(song.artworkUrl) : null,
    ));
  }

  /// Listen to player state streams.
  void _initStreams() {
    // Position stream
    _player.positionStream.listen((pos) {
      _position = pos;
      _notify();
    });

    // Duration stream
    _player.durationStream.listen((dur) {
      if (dur != null) {
        _duration = dur;
        _notify();
      }
    });

    // Player state stream
    _player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isLoading = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      // Auto-advance to next track when current finishes
      if (state.processingState == ProcessingState.completed) {
        _handleTrackComplete();
      }
      _updatePlaybackState();
      _notify();
    });
  }

  /// Handle track completion based on repeat mode.
  void _handleTrackComplete() {
    switch (_repeatMode) {
      case RepeatMode.one:
        _player.seek(Duration.zero);
        _player.play();
        break;
      case RepeatMode.all:
        if (_currentIndex >= _queue.length - 1) {
          playSong(_queue[0], index: 0);
        } else {
          skipToNext();
        }
        break;
      case RepeatMode.off:
        if (_currentIndex < _queue.length - 1) {
          skipToNext();
        } else {
          _isPlaying = false;
          _updatePlaybackState();
          _notify();
        }
        break;
    }
  }

  /// Play a specific song, optionally setting a new queue.
  Future<void> playSong(Song song,
      {List<Song>? playlist, int? index}) async {
    try {
      _error = null;
      _isLoading = true;
      _notify();

      if (playlist != null) {
        _queue = List.from(playlist);
        _originalQueue = List.from(playlist);
        _currentIndex = index ?? playlist.indexOf(song);
      } else if (_queue.isEmpty) {
        _queue = [song];
        _originalQueue = [song];
        _currentIndex = 0;
      } else {
        _currentIndex = _queue.indexOf(song);
        if (_currentIndex == -1) {
          _queue.add(song);
          _originalQueue.add(song);
          _currentIndex = _queue.length - 1;
        }
      }

      _currentSong = song;
      _updateMediaItem(song);
      _notify();

      await _player.setUrl(song.audioUrl);
      await _player.setSpeed(_playbackSpeed);
      await _player.play();
    } catch (e) {
      _error = 'Failed to play: ${e.toString()}';
      _isLoading = false;
      _updatePlaybackState();
      _notify();
    }
  }

  /// Play song at an index in the current queue.
  Future<void> playAtIndex(int index) async {
    if (index >= 0 && index < _queue.length) {
      await playSong(_queue[index], index: index);
    }
  }

  // --- BaseAudioHandler overrides for notification controls ---

  @override
  Future<void> play() async {
    await _player.play();
  }

  @override
  Future<void> pause() async {
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    _currentSong = null;
    _currentIndex = -1;
    _isPlaying = false;
    _updatePlaybackState();
    _notify();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  @override
  Future<void> skipToNext() async {
    if (_currentIndex < _queue.length - 1) {
      await playAtIndex(_currentIndex + 1);
    } else if (_repeatMode == RepeatMode.all) {
      await playAtIndex(0);
    }
  }

  @override
  Future<void> skipToPrevious() async {
    // If more than 3 seconds in, restart current track
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    if (_currentIndex > 0) {
      await playAtIndex(_currentIndex - 1);
    }
  }

  /// Toggle play/pause.
  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  /// Toggle shuffle mode.
  void toggleShuffle() {
    _isShuffled = !_isShuffled;
    if (_isShuffled) {
      final currentSong = _queue[_currentIndex];
      _queue.shuffle(Random());
      // Move current song to front
      _queue.remove(currentSong);
      _queue.insert(0, currentSong);
      _currentIndex = 0;
    } else {
      // Restore original order
      final currentSong = _queue[_currentIndex];
      _queue = List.from(_originalQueue);
      _currentIndex = _queue.indexOf(currentSong);
    }
    _notify();
  }

  /// Cycle through repeat modes.
  void cycleRepeatMode() {
    switch (_repeatMode) {
      case RepeatMode.off:
        _repeatMode = RepeatMode.all;
        break;
      case RepeatMode.all:
        _repeatMode = RepeatMode.one;
        break;
      case RepeatMode.one:
        _repeatMode = RepeatMode.off;
        break;
    }
    _notify();
  }

  /// Set playback speed.
  @override
  Future<void> setSpeed(double speed) async {
    _playbackSpeed = speed;
    await _player.setSpeed(speed);
    _updatePlaybackState();
    _notify();
  }

  /// Stop playback and clear queue.
  Future<void> stopPlayback() async {
    await stop();
  }

  /// Clean up resources.
  Future<void> dispose() async {
    await _player.dispose();
  }
}

/// ChangeNotifier wrapper around [MelodifyAudioHandler] for Riverpod.
/// This allows the UI to react to state changes while the audio handler
/// manages background playback through the OS media session.
class AudioPlayerService extends ChangeNotifier {
  final MelodifyAudioHandler _handler;

  AudioPlayerService(this._handler) {
    _handler.onStateChanged = () => notifyListeners();
  }

  MelodifyAudioHandler get handler => _handler;

  // --- Delegated getters ---
  AudioPlayer get player => _handler.player;
  List<Song> get queue => _handler.songQueue;
  int get currentIndex => _handler.currentIndex;
  Song? get currentSong => _handler.currentSong;
  bool get isPlaying => _handler.isPlaying;
  bool get isLoading => _handler.isLoading;
  bool get isShuffled => _handler.isShuffled;
  RepeatMode get repeatMode => _handler.repeatMode;
  double get playbackSpeed => _handler.playbackSpeed;
  Duration get position => _handler.position;
  Duration get duration => _handler.songDuration;
  String? get error => _handler.error;
  bool get hasNext => _handler.hasNext;
  bool get hasPrevious => _handler.hasPrevious;

  // --- Delegated methods ---
  Future<void> play(Song song, {List<Song>? playlist, int? index}) =>
      _handler.playSong(song, playlist: playlist, index: index);

  Future<void> playAtIndex(int index) => _handler.playAtIndex(index);
  Future<void> togglePlayPause() => _handler.togglePlayPause();
  Future<void> next() => _handler.skipToNext();
  Future<void> previous() => _handler.skipToPrevious();
  Future<void> seek(Duration position) => _handler.seek(position);
  void toggleShuffle() => _handler.toggleShuffle();
  void cycleRepeatMode() => _handler.cycleRepeatMode();
  Future<void> setSpeed(double speed) => _handler.setSpeed(speed);
  Future<void> stop() => _handler.stopPlayback();

  @override
  void dispose() {
    _handler.dispose();
    super.dispose();
  }
}
