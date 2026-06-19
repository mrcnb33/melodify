import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/app_providers.dart';
import '../../widgets/shared_widgets.dart';

/// Scrollable lyrics view with auto-scroll to current line.
class LyricsSheet extends ConsumerStatefulWidget {
  final String songId;

  const LyricsSheet({super.key, required this.songId});

  @override
  ConsumerState<LyricsSheet> createState() => _LyricsSheetState();
}

class _LyricsSheetState extends ConsumerState<LyricsSheet> {
  final ScrollController _scrollController = ScrollController();
  int _currentLineIndex = -1;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lyrics = ref.watch(lyricsProvider(widget.songId));
    final audioService = ref.watch(audioPlayerProvider);
    final position = audioService.position;

    return lyrics.when(
      data: (lines) {
        if (lines.isEmpty) {
          return const EmptyState(
            icon: Icons.lyrics_outlined,
            title: 'No lyrics available',
            subtitle: 'Lyrics for this song are not available yet',
          );
        }

        // Find current line based on position
        int newLineIndex = -1;
        for (int i = lines.length - 1; i >= 0; i--) {
          if (lines[i].timestamp != null &&
              position >= lines[i].timestamp!) {
            newLineIndex = i;
            break;
          }
        }

        // Auto-scroll when line changes
        if (newLineIndex != _currentLineIndex && newLineIndex >= 0) {
          _currentLineIndex = newLineIndex;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              final targetOffset = (newLineIndex * 48.0 - 100).clamp(
                0.0,
                _scrollController.position.maxScrollExtent,
              );
              _scrollController.animateTo(
                targetOffset,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
              );
            }
          });
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 12, top: 8),
                child: Text(
                  'LYRICS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              Expanded(
                child: ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.05, 0.9, 1.0],
                  ).createShader(bounds),
                  blendMode: BlendMode.dstIn,
                  child: ListView.builder(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: lines.length,
                    itemBuilder: (context, index) {
                      final line = lines[index];
                      final isCurrentLine = index == _currentLineIndex;
                      final isPastLine = index < _currentLineIndex;

                      if (line.text.isEmpty) {
                        return const SizedBox(height: 24);
                      }

                      return GestureDetector(
                        onTap: () {
                          if (line.timestamp != null) {
                            audioService.seek(line.timestamp!);
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 300),
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: isCurrentLine ? 22 : 18,
                              fontWeight: isCurrentLine
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: isCurrentLine
                                  ? AppColors.primary
                                  : isPastLine
                                      ? AppColors.textMuted
                                      : AppColors.textSecondary,
                              height: 1.4,
                            ),
                            child: Text(line.text),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, _) => ErrorDisplay(
        message: 'Failed to load lyrics',
        onRetry: () => ref.invalidate(lyricsProvider(widget.songId)),
      ),
    );
  }
}
