import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../domain/entities/song.dart';
import '../../providers/app_providers.dart';
import '../../widgets/song_tile.dart';
import '../../widgets/shared_widgets.dart';

/// Search screen with dynamic search and results display.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(searchQueryProvider.notifier).state = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = ref.watch(searchResultsProvider);
    final query = ref.watch(searchQueryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search header
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                AppStrings.search,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: AppStrings.searchHint,
                    hintStyle: const TextStyle(color: AppColors.textMuted),
                    prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _controller.clear();
                              ref.read(searchQueryProvider.notifier).state = '';
                            },
                            icon: const Icon(Icons.close, color: AppColors.textMuted),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),

            // Results
            Expanded(
              child: query.isEmpty
                  ? _buildBrowseSection()
                  : searchResults.when(
                      data: (songs) {
                        if (songs.isEmpty) {
                          return const EmptyState(
                            icon: Icons.search_off,
                            title: AppStrings.noResults,
                            subtitle: 'Try searching for something else',
                          );
                        }
                        return _buildResultsList(songs);
                      },
                      loading: () => const SongTileShimmer(count: 8),
                      error: (e, _) => ErrorDisplay(
                        message: e.toString(),
                        onRetry: () => ref.invalidate(searchResultsProvider),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// Browse section shown when no search is active.
  Widget _buildBrowseSection() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Text(
              'Browse Categories',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildCategoryChip('Pop', const Color(0xFF8B5CF6)),
                _buildCategoryChip('Rock', const Color(0xFFEF4444)),
                _buildCategoryChip('Jazz', const Color(0xFFF59E0B)),
                _buildCategoryChip('Classical', const Color(0xFF3B82F6)),
                _buildCategoryChip('Hip Hop', const Color(0xFF10B981)),
                _buildCategoryChip('Electronic', const Color(0xFFEC4899)),
                _buildCategoryChip('R&B', const Color(0xFF6366F1)),
                _buildCategoryChip('Country', const Color(0xFFF97316)),
                _buildCategoryChip('Acoustic', const Color(0xFF14B8A6)),
                _buildCategoryChip('Indie', const Color(0xFFA855F7)),
                _buildCategoryChip('Lo-Fi', const Color(0xFF06B6D4)),
                _buildCategoryChip('Ambient', const Color(0xFF84CC16)),
              ],
            ),
          ),
          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, Color color) {
    return GestureDetector(
      onTap: () {
        _controller.text = label;
        ref.read(searchQueryProvider.notifier).state = label;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withValues(alpha: 0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildResultsList(List<Song> songs) {
    final audioService = ref.watch(audioPlayerProvider);

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 120),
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
          onMoreTap: () {},
        );
      },
    );
  }
}
