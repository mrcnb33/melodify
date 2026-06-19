import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../domain/entities/song.dart';
import '../../providers/app_providers.dart';
import '../../widgets/song_card.dart';
import '../../widgets/song_tile.dart';
import '../../widgets/shared_widgets.dart';

/// Home screen displaying recently played, trending, and recommended sections.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App bar with greeting
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: AppColors.background,
            expandedHeight: 100,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Text(
                    AppStrings.appName,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_rounded),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),

          // Recently played horizontal section
          SliverToBoxAdapter(
            child: _RecentlyPlayedSection(),
          ),

          // Trending section (horizontal cards)
          SliverToBoxAdapter(
            child: _TrendingSection(),
          ),

          // Recommended section (vertical list)
          const SliverToBoxAdapter(
            child: SectionHeader(title: AppStrings.recommended),
          ),
          _RecommendedList(),

          // Bottom padding for mini player
          const SliverToBoxAdapter(
            child: SizedBox(height: 120),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}

/// Recently played horizontal scrolling section.
class _RecentlyPlayedSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentlyPlayed = ref.watch(recentlyPlayedProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: AppStrings.recentlyPlayed),
        recentlyPlayed.when(
          data: (songs) {
            if (songs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Start listening to see your recently played songs',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                ),
              );
            }
            return SizedBox(
              height: 200,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: songs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, index) {
                  final song = songs[index];
                  return SongCard(
                    song: song,
                    onTap: () => _playSong(ref, song, songs),
                  );
                },
              ),
            );
          },
          loading: () => const SongCardShimmer(),
          error: (e, _) => ErrorDisplay(
            message: e.toString(),
            onRetry: () => ref.invalidate(recentlyPlayedProvider),
          ),
        ),
      ],
    );
  }

  void _playSong(WidgetRef ref, Song song, List<Song> songs) {
    final audioService = ref.read(audioPlayerProvider);
    audioService.play(song, playlist: songs);
    ref.read(musicRepositoryProvider).addToRecentlyPlayed(song);
    ref.invalidate(recentlyPlayedProvider);
  }
}

/// Trending horizontal scrolling section.
class _TrendingSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trending = ref.watch(trendingSongsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: AppStrings.trending),
        trending.when(
          data: (songs) => SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: songs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, index) {
                final song = songs[index];
                return SongCard(
                  song: song,
                  onTap: () => _playSong(ref, song, songs),
                );
              },
            ),
          ),
          loading: () => const SongCardShimmer(),
          error: (e, _) => ErrorDisplay(
            message: e.toString(),
            onRetry: () => ref.invalidate(trendingSongsProvider),
          ),
        ),
      ],
    );
  }

  void _playSong(WidgetRef ref, Song song, List<Song> songs) {
    final audioService = ref.read(audioPlayerProvider);
    audioService.play(song, playlist: songs);
    ref.read(musicRepositoryProvider).addToRecentlyPlayed(song);
    ref.invalidate(recentlyPlayedProvider);
  }
}

/// Recommended vertical song list.
class _RecommendedList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommended = ref.watch(recommendedSongsProvider);
    final audioService = ref.watch(audioPlayerProvider);

    return recommended.when(
      data: (songs) => SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final song = songs[index];
            return SongTile(
              song: song,
              isPlaying: audioService.currentSong?.id == song.id,
              onTap: () {
                audioService.play(song, playlist: songs);
                ref.read(musicRepositoryProvider).addToRecentlyPlayed(song);
                ref.invalidate(recentlyPlayedProvider);
              },
              onMoreTap: () => _showSongOptions(context, ref, song),
            );
          },
          childCount: songs.length,
        ),
      ),
      loading: () => const SliverToBoxAdapter(child: SongTileShimmer()),
      error: (e, _) => SliverToBoxAdapter(
        child: ErrorDisplay(
          message: e.toString(),
          onRetry: () => ref.invalidate(recommendedSongsProvider),
        ),
      ),
    );
  }

  void _showSongOptions(BuildContext context, WidgetRef ref, Song song) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SongOptionsSheet(song: song),
    );
  }
}

/// Bottom sheet with song action options.
class _SongOptionsSheet extends ConsumerWidget {
  final Song song;

  const _SongOptionsSheet({required this.song});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(isFavoriteProvider(song.id));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // Song info header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      song.artworkUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 48,
                        height: 48,
                        color: AppColors.cardBackground,
                        child: const Icon(Icons.music_note, color: AppColors.textMuted),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(song.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 15)),
                        Text(song.artist,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.cardBackground),

            // Actions
            isFav.when(
              data: (isFavorite) => ListTile(
                leading: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_outline,
                  color: isFavorite ? AppColors.primary : AppColors.textSecondary,
                ),
                title: Text(isFavorite ? 'Remove from Favorites' : 'Add to Favorites'),
                onTap: () async {
                  await ref.read(playlistRepositoryProvider).toggleFavorite(song);
                  ref.invalidate(isFavoriteProvider(song.id));
                  ref.invalidate(favoritesProvider);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              loading: () => const ListTile(
                leading: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2)),
                title: Text('Loading...'),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),

            ListTile(
              leading: const Icon(Icons.playlist_add, color: AppColors.textSecondary),
              title: const Text('Add to Playlist'),
              onTap: () {
                Navigator.pop(context);
                _showAddToPlaylistDialog(context, ref, song);
              },
            ),

            ListTile(
              leading: const Icon(Icons.queue_music, color: AppColors.textSecondary),
              title: const Text('Add to Queue'),
              onTap: () {
                final audioService = ref.read(audioPlayerProvider);
                audioService.play(song);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Added "${song.title}" to queue')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddToPlaylistDialog(BuildContext context, WidgetRef ref, Song song) {
    final playlists = ref.read(playlistsProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add to Playlist',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              playlists.when(
                data: (lists) {
                  if (lists.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No playlists yet. Create one from the Library tab.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    );
                  }
                  return Column(
                    children: lists.map((pl) => ListTile(
                      leading: const Icon(Icons.playlist_play, color: AppColors.primary),
                      title: Text(pl.name),
                      subtitle: Text('${pl.songs.length} songs'),
                      onTap: () async {
                        await ref.read(playlistRepositoryProvider)
                            .addSongToPlaylist(pl.id, song);
                        ref.invalidate(playlistsProvider);
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Added to "${pl.name}"')),
                          );
                        }
                      },
                    )).toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const Text('Failed to load playlists'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
