import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/services/audio_player_service.dart' as audio;
import '../../providers/app_providers.dart';
import 'lyrics_sheet.dart';

/// Full-screen music player with album art, controls, progress bar,
/// speed control, and lyrics toggle.
class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key});

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _artworkAnimController;

  @override
  void initState() {
    super.initState();
    _artworkAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _artworkAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audioService = ref.watch(audioPlayerProvider);
    final song = audioService.currentSong;
    final showLyrics = ref.watch(showLyricsProvider);

    if (song == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
          ),
        ),
        body: const Center(
          child: Text('No song playing',
              style: TextStyle(color: AppColors.textMuted)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.playerGradient(AppColors.primaryDark),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              _buildTopBar(context),

              // Album art or Lyrics
              Expanded(
                child: showLyrics
                    ? LyricsSheet(songId: song.id)
                    : _buildAlbumArt(audioService),
              ),

              // Song info
              _buildSongInfo(song),

              // Progress bar
              _buildProgressBar(audioService),

              // Controls
              _buildControls(audioService),

              // Bottom extras (speed, lyrics)
              _buildBottomExtras(audioService, ref),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
          ),
          const Text(
            'NOW PLAYING',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumArt(audio.AudioPlayerService audioService) {
    final song = audioService.currentSong!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: AnimatedBuilder(
        animation: _artworkAnimController,
        builder: (context, child) {
          // Subtle scale pulse effect synced with animation controller
          final scale = 1.0 + (0.02 * (0.5 + 0.5 * _artworkAnimController.value));
          return Transform.scale(
            scale: audioService.isPlaying ? scale : 1.0,
            child: child,
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 1,
              child: CachedNetworkImage(
                imageUrl: song.artworkUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: AppColors.surface,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.surface,
                  child: const Icon(Icons.music_note,
                      color: AppColors.textMuted, size: 80),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSongInfo(song) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  song.artist,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Favorite button
          Consumer(
            builder: (context, ref, _) {
              final isFav = ref.watch(isFavoriteProvider(song.id));
              return isFav.when(
                data: (fav) => IconButton(
                  onPressed: () async {
                    await ref.read(playlistRepositoryProvider).toggleFavorite(song);
                    ref.invalidate(isFavoriteProvider(song.id));
                    ref.invalidate(favoritesProvider);
                  },
                  icon: Icon(
                    fav ? Icons.favorite : Icons.favorite_outline,
                    color: fav ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
                loading: () => const SizedBox(width: 48, height: 48),
                error: (_, __) => const SizedBox(width: 48, height: 48),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(audio.AudioPlayerService audioService) {
    final position = audioService.position;
    final duration = audioService.duration;
    final posMs = position.inMilliseconds.toDouble();
    final durMs = duration.inMilliseconds.toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            ),
            child: Slider(
              value: durMs > 0 ? posMs.clamp(0, durMs) : 0,
              max: durMs > 0 ? durMs : 1,
              onChanged: (value) {
                audioService.seek(Duration(milliseconds: value.toInt()));
              },
              activeColor: AppColors.primary,
              inactiveColor: AppColors.textMuted.withValues(alpha: 0.3),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppUtils.formatDuration(position),
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMuted),
                ),
                Text(
                  AppUtils.formatDuration(duration),
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(audio.AudioPlayerService audioService) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Shuffle
          IconButton(
            onPressed: () => audioService.toggleShuffle(),
            icon: Icon(
              Icons.shuffle_rounded,
              color: audioService.isShuffled
                  ? AppColors.primary
                  : AppColors.textSecondary,
              size: 24,
            ),
          ),

          // Previous
          IconButton(
            onPressed: () => audioService.previous(),
            icon: const Icon(Icons.skip_previous_rounded,
                color: AppColors.textPrimary, size: 36),
          ),

          // Play/Pause (large)
          GestureDetector(
            onTap: () => audioService.togglePlayPause(),
            child: Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: audioService.isLoading
                    ? const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Icon(
                        audioService.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        key: ValueKey(audioService.isPlaying),
                        color: Colors.white,
                        size: 36,
                      ),
              ),
            ),
          ),

          // Next
          IconButton(
            onPressed: audioService.hasNext ? () => audioService.next() : null,
            icon: Icon(
              Icons.skip_next_rounded,
              color: audioService.hasNext
                  ? AppColors.textPrimary
                  : AppColors.textMuted,
              size: 36,
            ),
          ),

          // Repeat
          IconButton(
            onPressed: () => audioService.cycleRepeatMode(),
            icon: Icon(
              audioService.repeatMode == audio.RepeatMode.one
                  ? Icons.repeat_one_rounded
                  : Icons.repeat_rounded,
              color: audioService.repeatMode != audio.RepeatMode.off
                  ? AppColors.primary
                  : AppColors.textSecondary,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomExtras(audio.AudioPlayerService audioService, WidgetRef ref) {
    final showLyrics = ref.watch(showLyricsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Speed control
          GestureDetector(
            onTap: () => _showSpeedPicker(context, audioService),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(
                  color: audioService.playbackSpeed != 1.0
                      ? AppColors.primary
                      : AppColors.textMuted,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                AppUtils.speedLabel(audioService.playbackSpeed),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: audioService.playbackSpeed != 1.0
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ),

          // Lyrics toggle
          IconButton(
            onPressed: () {
              ref.read(showLyricsProvider.notifier).state = !showLyrics;
            },
            icon: Icon(
              Icons.lyrics_outlined,
              color: showLyrics ? AppColors.primary : AppColors.textSecondary,
            ),
          ),

          // Queue button
          IconButton(
            onPressed: () => _showQueue(context, audioService),
            icon: const Icon(Icons.queue_music_rounded,
                color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  void _showSpeedPicker(BuildContext context, audio.AudioPlayerService audioService) {
    final speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Playback Speed',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ...speeds.map((speed) => ListTile(
                    title: Text(
                      AppUtils.speedLabel(speed),
                      style: TextStyle(
                        color: audioService.playbackSpeed == speed
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: audioService.playbackSpeed == speed
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    trailing: audioService.playbackSpeed == speed
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                    onTap: () {
                      audioService.setSpeed(speed);
                      Navigator.pop(context);
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }

  void _showQueue(BuildContext context, audio.AudioPlayerService audioService) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (_, controller) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Queue',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: audioService.queue.length,
                itemBuilder: (context, index) {
                  final song = audioService.queue[index];
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        song.artworkUrl,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 40,
                          height: 40,
                          color: AppColors.cardBackground,
                          child: const Icon(Icons.music_note,
                              color: AppColors.textMuted, size: 18),
                        ),
                      ),
                    ),
                    title: Text(
                      song.title,
                      style: TextStyle(
                        color: index == audioService.currentIndex
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: index == audioService.currentIndex
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    subtitle: Text(
                      song.artist,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    trailing: index == audioService.currentIndex
                        ? const Icon(Icons.equalizer, color: AppColors.primary, size: 20)
                        : null,
                    onTap: () {
                      audioService.playAtIndex(index);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
