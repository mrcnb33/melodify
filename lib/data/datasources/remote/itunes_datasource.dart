import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../../../domain/entities/song.dart';

/// Real data source that connects to the iTunes Search API.
///
/// Uses Apple's free iTunes Search API (no auth required):
/// - `https://itunes.apple.com/search` — search songs by query
/// - `https://itunes.apple.com/lookup` — lookup by track ID
///
/// iTunes provides 30-second AAC preview URLs. For a complete demo
/// experience, songs that fail to load preview audio will fall back
/// to free full-length sample tracks from SoundHelix.
class ITunesDataSource {
  static const String _searchBaseUrl = 'https://itunes.apple.com/search';

  final http.Client _client;
  final Random _random = Random();

  ITunesDataSource({http.Client? client}) : _client = client ?? http.Client();

  // ── Fallback full-length audio URLs (free, no copyright issues) ──────
  static const List<String> _fullLengthFallbacks = [
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-7.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-10.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-11.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-12.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-13.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-14.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-15.mp3',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-16.mp3',
  ];

  /// Get a full-length fallback audio URL (for complete playback demo).
  String _getFallbackAudioUrl(int index) {
    return _fullLengthFallbacks[index % _fullLengthFallbacks.length];
  }

  // ─── Search ───────────────────────────────────────────────────────────

  /// Search songs using iTunes Search API.
  /// Returns real song metadata with full-length audio for playback.
  Future<List<Song>> search(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final uri = Uri.parse(_searchBaseUrl).replace(queryParameters: {
        'term': query,
        'media': 'music',
        'entity': 'song',
        'limit': '25',
      });

      final response = await _client.get(uri).timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final results = data['results'] as List<dynamic>? ?? [];
        return results
            .asMap()
            .entries
            .map((entry) => _parseiTunesTrack(
                  entry.value as Map<String, dynamic>,
                  fallbackIndex: entry.key,
                ))
            .toList();
      } else {
        throw Exception('iTunes API returned status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Search failed: $e');
    }
  }

  // ─── Trending ─────────────────────────────────────────────────────────

  /// Fetches trending/popular songs by searching for well-known hit terms.
  /// This is more reliable than the Apple RSS feed which requires a
  /// second lookup call that often fails.
  Future<List<Song>> getTrending() async {
    try {
      // Search for popular terms to get trending-style results
      final trendingQueries = [
        'top hits 2025',
        'popular songs',
        'billboard hot',
        'trending music',
      ];

      // Pick 2 random queries for variety on each refresh
      final shuffled = List<String>.from(trendingQueries)..shuffle(_random);
      final selectedQueries = shuffled.take(2);

      final allSongs = <Song>[];

      for (final query in selectedQueries) {
        try {
          final uri = Uri.parse(_searchBaseUrl).replace(queryParameters: {
            'term': query,
            'media': 'music',
            'entity': 'song',
            'limit': '10',
          });

          final response = await _client.get(uri).timeout(
            const Duration(seconds: 12),
          );

          if (response.statusCode == 200) {
            final data = json.decode(response.body) as Map<String, dynamic>;
            final results = data['results'] as List<dynamic>? ?? [];
            final songs = results
                .asMap()
                .entries
                .map((entry) => _parseiTunesTrack(
                      entry.value as Map<String, dynamic>,
                      fallbackIndex: allSongs.length + entry.key,
                    ))
                .toList();
            allSongs.addAll(songs);
          }
        } catch (_) {
          // Skip failed queries, continue with others
        }
      }

      // Remove duplicates by track ID
      final seen = <String>{};
      final unique = allSongs.where((song) => seen.add(song.id)).toList();

      return unique.take(12).toList();
    } catch (e) {
      throw Exception('Failed to load trending: $e');
    }
  }

  // ─── Recommended ──────────────────────────────────────────────────────

  /// Returns recommended songs by searching across multiple genres.
  Future<List<Song>> getRecommended() async {
    try {
      final queries = [
        'pop hits',
        'r&b soul',
        'indie rock',
        'electronic dance',
        'hip hop rap',
        'chill vibes',
      ];

      // Pick 3 random queries for variety
      final shuffled = List<String>.from(queries)..shuffle(_random);
      final selectedQueries = shuffled.take(3);

      final allSongs = <Song>[];

      for (final query in selectedQueries) {
        try {
          final uri = Uri.parse(_searchBaseUrl).replace(queryParameters: {
            'term': query,
            'media': 'music',
            'entity': 'song',
            'limit': '6',
          });

          final response = await _client.get(uri).timeout(
            const Duration(seconds: 12),
          );

          if (response.statusCode == 200) {
            final data = json.decode(response.body) as Map<String, dynamic>;
            final results = data['results'] as List<dynamic>? ?? [];
            final songs = results
                .asMap()
                .entries
                .map((entry) => _parseiTunesTrack(
                      entry.value as Map<String, dynamic>,
                      fallbackIndex: allSongs.length + entry.key,
                    ))
                .toList();
            allSongs.addAll(songs);
          }
        } catch (_) {
          // Skip failed queries, continue with others
        }
      }

      // Remove duplicates by track ID
      final seen = <String>{};
      final unique = allSongs.where((song) => seen.add(song.id)).toList();

      // Shuffle for variety
      unique.shuffle(_random);
      return unique.take(15).toList();
    } catch (e) {
      throw Exception('Failed to load recommendations: $e');
    }
  }

  // ─── Lyrics (placeholder) ────────────────────────────────────────────

  /// iTunes API does not provide lyrics.
  /// Returns placeholder lyrics. Replace with Musixmatch API later.
  Future<List<LyricLine>> getLyrics(String songId) async {
    return const [
      LyricLine(text: '♪ Instrumental ♪', timestamp: Duration.zero),
      LyricLine(
          text: 'Lyrics are not available from iTunes.',
          timestamp: Duration(seconds: 5)),
      LyricLine(
          text: 'Connect a lyrics API (e.g. Musixmatch)',
          timestamp: Duration(seconds: 10)),
      LyricLine(
          text: 'to display real synced lyrics here.',
          timestamp: Duration(seconds: 15)),
      LyricLine(text: '', timestamp: Duration(seconds: 20)),
      LyricLine(
          text: '♪ Enjoy the music ♪',
          timestamp: Duration(seconds: 25)),
    ];
  }

  // ─── Parsing ──────────────────────────────────────────────────────────

  /// Parse an iTunes API track JSON object into a [Song] entity.
  /// Uses iTunes preview URL if available, otherwise falls back to
  /// a full-length SoundHelix track for complete playback.
  Song _parseiTunesTrack(Map<String, dynamic> item,
      {int fallbackIndex = 0}) {
    // Upgrade artwork to 600x600 for high quality display
    final artworkUrl = _getHighResArtwork(
      item['artworkUrl100'] as String? ?? '',
    );

    // Use iTunes preview URL, fall back to full-length sample if empty
    final previewUrl = item['previewUrl'] as String? ?? '';
    final audioUrl =
        previewUrl.isNotEmpty ? previewUrl : _getFallbackAudioUrl(fallbackIndex);

    return Song(
      id: (item['trackId'] ?? item['collectionId'] ?? 0).toString(),
      title: item['trackName'] as String? ?? 'Unknown Title',
      artist: item['artistName'] as String? ?? 'Unknown Artist',
      album: item['collectionName'] as String? ?? '',
      artworkUrl: artworkUrl,
      audioUrl: audioUrl,
      duration: Duration(
        milliseconds: (item['trackTimeMillis'] as int?) ?? 30000,
      ),
    );
  }

  /// Replaces the default 100x100 artwork with a 600x600 version.
  String _getHighResArtwork(String url) {
    if (url.isEmpty) return '';
    return url.replaceAll('100x100bb', '600x600bb');
  }

  /// Clean up resources.
  void dispose() {
    _client.close();
  }
}
