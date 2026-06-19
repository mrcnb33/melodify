import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../domain/entities/playlist.dart';
import '../../providers/app_providers.dart';
import '../../widgets/song_tile.dart';
import '../../widgets/shared_widgets.dart';

/// Library screen showing Favorites and Playlists.
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  AppStrings.library,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
              ),

              // Tabs
              const TabBar(
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textMuted,
                indicatorColor: AppColors.primary,
                indicatorSize: TabBarIndicatorSize.label,
                labelStyle: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
                unselectedLabelStyle: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w400,
                  fontSize: 15,
                ),
                tabs: [
                  Tab(text: AppStrings.favorites),
                  Tab(text: AppStrings.playlists),
                ],
              ),

              // Tab views
              Expanded(
                child: TabBarView(
                  children: [
                    _FavoritesTab(),
                    _PlaylistsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Favorites tab displaying all favorited songs.
class _FavoritesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final audioService = ref.watch(audioPlayerProvider);

    return favorites.when(
      data: (songs) {
        if (songs.isEmpty) {
          return const EmptyState(
            icon: Icons.favorite_outline,
            title: 'No favorites yet',
            subtitle: 'Tap the heart icon on any song to add it here',
          );
        }
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 120),
          itemCount: songs.length,
          itemBuilder: (context, index) {
            final song = songs[index];
            return SongTile(
              song: song,
              isPlaying: audioService.currentSong?.id == song.id,
              onTap: () {
                audioService.play(song, playlist: songs);
                ref.read(musicRepositoryProvider).addToRecentlyPlayed(song);
                ref.invalidate(recentlyPlayedProvider);
              },
              trailing: IconButton(
                onPressed: () async {
                  await ref.read(playlistRepositoryProvider).toggleFavorite(song);
                  ref.invalidate(favoritesProvider);
                  ref.invalidate(isFavoriteProvider(song.id));
                },
                icon: const Icon(Icons.favorite, color: AppColors.primary, size: 20),
                splashRadius: 20,
              ),
            );
          },
        );
      },
      loading: () => const SongTileShimmer(count: 6),
      error: (e, _) => ErrorDisplay(
        message: e.toString(),
        onRetry: () => ref.invalidate(favoritesProvider),
      ),
    );
  }
}

/// Playlists tab with create, view, delete functionality.
class _PlaylistsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);

    return playlists.when(
      data: (lists) => Column(
        children: [
          // Create playlist button
          Padding(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: () => _showCreatePlaylistDialog(context, ref),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text(
                      AppStrings.createPlaylist,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Playlist list
          Expanded(
            child: lists.isEmpty
                ? const EmptyState(
                    icon: Icons.library_music_outlined,
                    title: 'No playlists yet',
                    subtitle: 'Create your first playlist',
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 120),
                    itemCount: lists.length,
                    itemBuilder: (context, index) {
                      final playlist = lists[index];
                      return _PlaylistTile(playlist: playlist);
                    },
                  ),
          ),
        ],
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorDisplay(
        message: e.toString(),
        onRetry: () => ref.invalidate(playlistsProvider),
      ),
    );
  }

  void _showCreatePlaylistDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(AppStrings.createPlaylist),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: AppStrings.playlistName,
            hintStyle: const TextStyle(color: AppColors.textMuted),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.textMuted),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel,
                style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                await ref.read(playlistRepositoryProvider).createPlaylist(name);
                ref.invalidate(playlistsProvider);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(AppStrings.create,
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _PlaylistTile extends ConsumerWidget {
  final Playlist playlist;

  const _PlaylistTile({required this.playlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openPlaylist(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              // Playlist icon
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.playlist_play,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playlist.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${playlist.songs.length} songs',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Delete button
              IconButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      title: const Text('Delete Playlist?'),
                      content: Text('Are you sure you want to delete "${playlist.name}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text(AppStrings.cancel,
                              style: TextStyle(color: AppColors.textMuted)),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                          ),
                          child: const Text(AppStrings.delete,
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await ref
                        .read(playlistRepositoryProvider)
                        .deletePlaylist(playlist.id);
                    ref.invalidate(playlistsProvider);
                  }
                },
                icon: const Icon(Icons.delete_outline,
                    color: AppColors.textMuted, size: 20),
                splashRadius: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPlaylist(BuildContext context, WidgetRef ref) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _PlaylistDetailScreen(playlist: playlist),
      ),
    );
  }
}

/// Detail screen showing songs in a playlist.
class _PlaylistDetailScreen extends ConsumerWidget {
  final Playlist playlist;

  const _PlaylistDetailScreen({required this.playlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioService = ref.watch(audioPlayerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(playlist.name),
        backgroundColor: AppColors.background,
      ),
      body: playlist.songs.isEmpty
          ? const EmptyState(
              icon: Icons.music_note_outlined,
              title: 'No songs yet',
              subtitle: 'Add songs from the home or search screen',
            )
          : Column(
              children: [
                // Play all button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (playlist.songs.isNotEmpty) {
                          audioService.play(
                            playlist.songs.first,
                            playlist: playlist.songs,
                          );
                        }
                      },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Play All'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 120),
                    itemCount: playlist.songs.length,
                    itemBuilder: (context, index) {
                      final song = playlist.songs[index];
                      return SongTile(
                        song: song,
                        isPlaying: audioService.currentSong?.id == song.id,
                        onTap: () {
                          audioService.play(song, playlist: playlist.songs);
                        },
                        trailing: IconButton(
                          onPressed: () async {
                            await ref
                                .read(playlistRepositoryProvider)
                                .removeSongFromPlaylist(playlist.id, song.id);
                            ref.invalidate(playlistsProvider);
                          },
                          icon: const Icon(Icons.remove_circle_outline,
                              color: AppColors.textMuted, size: 20),
                          splashRadius: 20,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
