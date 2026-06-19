import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../../../domain/entities/song.dart';

/// Real data source using JioSaavn API for full-length song streaming.
///
/// Uses the unofficial JioSaavn API (https://saavn.sumit.co) which provides:
/// - **Full-length songs** at up to 320kbps quality
/// - Search by song title, artist, or album
/// - Song metadata (title, artist, album, artwork, duration)
/// - Download/streaming URLs at multiple quality levels
///
/// This is a free, no-auth API. Songs are real, full-length tracks.
class JioSaavnDataSource {
  static const String _baseUrl = 'https://saavn.sumit.co/api';

  final http.Client _client;
  final Random _random = Random();

  JioSaavnDataSource({http.Client? client}) : _client = client ?? http.Client();

  // ─── Search ───────────────────────────────────────────────────────────

  /// Search songs by query. Returns full-length playable songs.
  Future<List<Song>> search(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final uri = Uri.parse('$_baseUrl/search/songs').replace(
        queryParameters: {'query': query, 'limit': '20'},
      );

      final response = await _client.get(uri).timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;

        if (data['success'] != true) {
          throw Exception('API returned unsuccessful response');
        }

        final results =
            data['data']?['results'] as List<dynamic>? ?? [];

        return results
            .map((item) => _parseSaavnTrack(item as Map<String, dynamic>))
            .where((song) => song.audioUrl.isNotEmpty)
            .toList();
      } else {
        throw Exception('JioSaavn API returned status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Search failed: $e');
    }
  }

  // ─── Trending ─────────────────────────────────────────────────────────

  /// Fetches trending/popular songs by searching popular terms.
  Future<List<Song>> getTrending() async {
    try {
      final trendingQueries = [
        'arijit singh hits',
        'ap dhillon',
        'diljit dosanjh',
        'latest bollywood',
        'trending hindi songs',
        'top punjabi songs',
        'latest english hits',
        'the weeknd',
        'ed sheeran',
        'drake',
      ];

      // Pick 3 random queries for variety
      final shuffled = List<String>.from(trendingQueries)..shuffle(_random);
      final selectedQueries = shuffled.take(3);

      final allSongs = <Song>[];

      for (final query in selectedQueries) {
        try {
          final uri = Uri.parse('$_baseUrl/search/songs').replace(
            queryParameters: {'query': query, 'limit': '5'},
          );

          final response = await _client.get(uri).timeout(
            const Duration(seconds: 12),
          );

          if (response.statusCode == 200) {
            final data = json.decode(response.body) as Map<String, dynamic>;
            if (data['success'] == true) {
              final results =
                  data['data']?['results'] as List<dynamic>? ?? [];
              final songs = results
                  .map((item) =>
                      _parseSaavnTrack(item as Map<String, dynamic>))
                  .where((song) => song.audioUrl.isNotEmpty)
                  .toList();
              allSongs.addAll(songs);
            }
          }
        } catch (_) {
          // Skip failed queries, continue with others
        }
      }

      if (allSongs.isEmpty) {
        throw Exception('No trending songs found');
      }

      // Remove duplicates by song ID
      final seen = <String>{};
      final unique = allSongs.where((song) => seen.add(song.id)).toList();

      return unique.take(12).toList();
    } catch (e) {
      throw Exception('Failed to load trending: $e');
    }
  }

  // ─── Recommended ──────────────────────────────────────────────────────

  /// Returns recommended songs from various genre searches.
  Future<List<Song>> getRecommended() async {
    try {
      final queries = [
        'lofi chill',
        'romantic bollywood',
        'english pop hits',
        'hip hop rap',
        'classical indian',
        'party songs',
        'sad songs',
        'rock hits',
      ];

      // Pick 3 random queries for variety
      final shuffled = List<String>.from(queries)..shuffle(_random);
      final selectedQueries = shuffled.take(3);

      final allSongs = <Song>[];

      for (final query in selectedQueries) {
        try {
          final uri = Uri.parse('$_baseUrl/search/songs').replace(
            queryParameters: {'query': query, 'limit': '5'},
          );

          final response = await _client.get(uri).timeout(
            const Duration(seconds: 12),
          );

          if (response.statusCode == 200) {
            final data = json.decode(response.body) as Map<String, dynamic>;
            if (data['success'] == true) {
              final results =
                  data['data']?['results'] as List<dynamic>? ?? [];
              final songs = results
                  .map((item) =>
                      _parseSaavnTrack(item as Map<String, dynamic>))
                  .where((song) => song.audioUrl.isNotEmpty)
                  .toList();
              allSongs.addAll(songs);
            }
          }
        } catch (_) {
          // Skip failed queries
        }
      }

      if (allSongs.isEmpty) {
        throw Exception('No recommended songs found');
      }

      // Remove duplicates
      final seen = <String>{};
      final unique = allSongs.where((song) => seen.add(song.id)).toList();

      unique.shuffle(_random);
      return unique.take(15).toList();
    } catch (e) {
      throw Exception('Failed to load recommendations: $e');
    }
  }

  // ─── Lyrics ───────────────────────────────────────────────────────────

  /// Fetch lyrics for a song using JioSaavn lyrics endpoint.
  Future<List<LyricLine>> getLyrics(String songId) async {
    try {
      final uri = Uri.parse('$_baseUrl/songs/$songId/lyrics');

      final response = await _client.get(uri).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if (data['success'] == true && data['data'] != null) {
          final lyricsText = data['data']['lyrics'] as String? ?? '';
          if (lyricsText.isNotEmpty) {
            return _parseLyrics(lyricsText);
          }
        }
      }

      // Fallback placeholder
      return _placeholderLyrics();
    } catch (_) {
      return _placeholderLyrics();
    }
  }

  /// Parse plain text lyrics into LyricLine list with estimated timestamps.
  List<LyricLine> _parseLyrics(String lyricsText) {
    // Remove HTML tags if present
    final cleanText = lyricsText.replaceAll(RegExp(r'<[^>]*>'), '\n');
    final lines = cleanText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.isEmpty) return _placeholderLyrics();

    // Assign estimated timestamps (~3 seconds per line)
    return lines.asMap().entries.map((entry) {
      return LyricLine(
        text: entry.value,
        timestamp: Duration(seconds: entry.key * 3),
      );
    }).toList();
  }

  List<LyricLine> _placeholderLyrics() {
    return const [
      LyricLine(text: '♪ Instrumental ♪', timestamp: Duration.zero),
      LyricLine(
        text: 'Lyrics not available for this song.',
        timestamp: Duration(seconds: 5),
      ),
      LyricLine(text: '', timestamp: Duration(seconds: 10)),
      LyricLine(
        text: '♪ Enjoy the music ♪',
        timestamp: Duration(seconds: 15),
      ),
    ];
  }

  // ─── Parsing ──────────────────────────────────────────────────────────

  /// Parse a JioSaavn API track JSON into a [Song] entity.
  Song _parseSaavnTrack(Map<String, dynamic> item) {
    // Get the best quality audio URL (prefer 320kbps > 160kbps > 96kbps)
    final audioUrl = _getBestAudioUrl(item['downloadUrl'] as List<dynamic>?);

    // Get the highest quality artwork (500x500)
    final artworkUrl = _getBestArtwork(item['image'] as List<dynamic>?);

    // Get primary artist name
    final artists = item['artists'] as Map<String, dynamic>?;
    final primaryArtists = artists?['primary'] as List<dynamic>? ?? [];
    final artistName = primaryArtists.isNotEmpty
        ? (primaryArtists[0] as Map<String, dynamic>)['name'] as String? ??
            'Unknown Artist'
        : 'Unknown Artist';

    // Get album name
    final album = item['album'] as Map<String, dynamic>?;
    final albumName = album?['name'] as String? ?? '';

    // Duration is in seconds from JioSaavn
    final durationSeconds = item['duration'] as int? ?? 0;

    return Song(
      id: item['id'] as String? ?? '',
      title: item['name'] as String? ?? 'Unknown Title',
      artist: artistName,
      album: albumName,
      artworkUrl: artworkUrl,
      audioUrl: audioUrl,
      duration: Duration(seconds: durationSeconds),
    );
  }

  /// Get the best quality audio URL from the download URL list.
  /// Prefers 320kbps > 160kbps > 96kbps > 48kbps > 12kbps.
  String _getBestAudioUrl(List<dynamic>? downloadUrls) {
    if (downloadUrls == null || downloadUrls.isEmpty) return '';

    // Quality preference order
    const qualityOrder = ['320kbps', '160kbps', '96kbps', '48kbps', '12kbps'];

    for (final quality in qualityOrder) {
      for (final item in downloadUrls) {
        final map = item as Map<String, dynamic>;
        if (map['quality'] == quality && map['url'] != null) {
          return map['url'] as String;
        }
      }
    }

    // Fallback: return last item (highest quality is usually last)
    final last = downloadUrls.last as Map<String, dynamic>;
    return last['url'] as String? ?? '';
  }

  /// Get the best quality artwork URL from the image list.
  /// Prefers 500x500 > 150x150 > 50x50.
  String _getBestArtwork(List<dynamic>? images) {
    if (images == null || images.isEmpty) return '';

    // Return the last (highest quality) image
    final last = images.last as Map<String, dynamic>;
    return last['url'] as String? ?? '';
  }

  /// Clean up resources.
  void dispose() {
    _client.close();
  }
}
