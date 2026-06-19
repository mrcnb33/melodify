import '../../../domain/entities/song.dart';

/// Mock data source providing sample songs for development.
/// Replace this with a real API data source when ready.
class MockMusicDataSource {
  // Free sample artwork from picsum
  static const _baseArtwork = 'https://picsum.photos/seed';

  /// All available mock songs with real playable audio URLs.
  static final List<Song> allSongs = [
    Song(
      id: '1',
      title: 'Summer Vibes',
      artist: 'SoundHelix',
      album: 'Electronic Dreams',
      artworkUrl: '$_baseArtwork/song1/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      duration: const Duration(minutes: 6, seconds: 12),
      lyrics: _summerVibesLyrics,
    ),
    Song(
      id: '2',
      title: 'Midnight Drive',
      artist: 'SoundHelix',
      album: 'Night Sessions',
      artworkUrl: '$_baseArtwork/song2/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      duration: const Duration(minutes: 7, seconds: 45),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '3',
      title: 'Ocean Breeze',
      artist: 'SoundHelix',
      album: 'Calm Waters',
      artworkUrl: '$_baseArtwork/song3/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      duration: const Duration(minutes: 5, seconds: 30),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '4',
      title: 'City Lights',
      artist: 'SoundHelix',
      album: 'Urban Tales',
      artworkUrl: '$_baseArtwork/song4/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
      duration: const Duration(minutes: 8, seconds: 10),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '5',
      title: 'Forest Walk',
      artist: 'SoundHelix',
      album: 'Nature Sounds',
      artworkUrl: '$_baseArtwork/song5/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
      duration: const Duration(minutes: 4, seconds: 45),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '6',
      title: 'Electric Dreams',
      artist: 'SoundHelix',
      album: 'Synthwave Collection',
      artworkUrl: '$_baseArtwork/song6/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3',
      duration: const Duration(minutes: 6, seconds: 55),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '7',
      title: 'Rainy Days',
      artist: 'SoundHelix',
      album: 'Acoustic Sessions',
      artworkUrl: '$_baseArtwork/song7/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-7.mp3',
      duration: const Duration(minutes: 4, seconds: 20),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '8',
      title: 'Stargazer',
      artist: 'SoundHelix',
      album: 'Cosmic Journey',
      artworkUrl: '$_baseArtwork/song8/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
      duration: const Duration(minutes: 5, seconds: 58),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '9',
      title: 'Neon Pulse',
      artist: 'SoundHelix',
      album: 'Retro Futurism',
      artworkUrl: '$_baseArtwork/song9/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3',
      duration: const Duration(minutes: 7, seconds: 15),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '10',
      title: 'Mountain Echo',
      artist: 'SoundHelix',
      album: 'Earth Tones',
      artworkUrl: '$_baseArtwork/song10/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-10.mp3',
      duration: const Duration(minutes: 5, seconds: 35),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '11',
      title: 'Velvet Night',
      artist: 'SoundHelix',
      album: 'Jazz Lounge',
      artworkUrl: '$_baseArtwork/song11/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-11.mp3',
      duration: const Duration(minutes: 6, seconds: 40),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '12',
      title: 'Dawn Chorus',
      artist: 'SoundHelix',
      album: 'Morning Light',
      artworkUrl: '$_baseArtwork/song12/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-12.mp3',
      duration: const Duration(minutes: 4, seconds: 55),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '13',
      title: 'Pixel Paradise',
      artist: 'SoundHelix',
      album: 'Digital World',
      artworkUrl: '$_baseArtwork/song13/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-13.mp3',
      duration: const Duration(minutes: 5, seconds: 10),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '14',
      title: 'Golden Hour',
      artist: 'SoundHelix',
      album: 'Sunset Collection',
      artworkUrl: '$_baseArtwork/song14/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-14.mp3',
      duration: const Duration(minutes: 6, seconds: 25),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '15',
      title: 'Crystal Caves',
      artist: 'SoundHelix',
      album: 'Underground',
      artworkUrl: '$_baseArtwork/song15/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-15.mp3',
      duration: const Duration(minutes: 7, seconds: 50),
      lyrics: _genericLyrics,
    ),
    Song(
      id: '16',
      title: 'Horizon Line',
      artist: 'SoundHelix',
      album: 'Endless Skies',
      artworkUrl: '$_baseArtwork/song16/400/400',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-16.mp3',
      duration: const Duration(minutes: 5, seconds: 5),
      lyrics: _genericLyrics,
    ),
  ];

  /// Simulated search with network delay.
  Future<List<Song>> search(String query) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (query.isEmpty) return [];
    final q = query.toLowerCase();
    return allSongs.where((s) =>
      s.title.toLowerCase().contains(q) ||
      s.artist.toLowerCase().contains(q) ||
      s.album.toLowerCase().contains(q)
    ).toList();
  }

  /// Returns trending songs (first 8).
  Future<List<Song>> getTrending() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return allSongs.sublist(0, 8);
  }

  /// Returns recommended songs (last 8).
  Future<List<Song>> getRecommended() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return allSongs.sublist(8);
  }

  /// Get lyrics for a given song ID.
  Future<List<LyricLine>> getLyrics(String songId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final song = allSongs.firstWhere(
      (s) => s.id == songId,
      orElse: () => allSongs.first,
    );
    return song.lyrics;
  }

  // --- Sample lyrics data ---

  static final List<LyricLine> _summerVibesLyrics = [
    const LyricLine(text: '♪ Instrumental Intro ♪', timestamp: Duration.zero),
    const LyricLine(text: 'Feel the sun upon my face', timestamp: Duration(seconds: 15)),
    const LyricLine(text: 'Summer breeze, a warm embrace', timestamp: Duration(seconds: 22)),
    const LyricLine(text: 'Dancing through the golden rays', timestamp: Duration(seconds: 30)),
    const LyricLine(text: 'Living for these summer days', timestamp: Duration(seconds: 38)),
    const LyricLine(text: '', timestamp: Duration(seconds: 45)),
    const LyricLine(text: 'Waves are crashing on the shore', timestamp: Duration(seconds: 50)),
    const LyricLine(text: 'Every moment wanting more', timestamp: Duration(seconds: 58)),
    const LyricLine(text: 'Stars will light the evening sky', timestamp: Duration(minutes: 1, seconds: 5)),
    const LyricLine(text: 'Summer never says goodbye', timestamp: Duration(minutes: 1, seconds: 13)),
    const LyricLine(text: '', timestamp: Duration(minutes: 1, seconds: 20)),
    const LyricLine(text: 'Oh oh oh, summer vibes', timestamp: Duration(minutes: 1, seconds: 25)),
    const LyricLine(text: 'Feel alive, feel alive', timestamp: Duration(minutes: 1, seconds: 33)),
    const LyricLine(text: 'Let the music take control', timestamp: Duration(minutes: 1, seconds: 40)),
    const LyricLine(text: 'Free your mind, free your soul', timestamp: Duration(minutes: 1, seconds: 48)),
    const LyricLine(text: '', timestamp: Duration(minutes: 2)),
    const LyricLine(text: '♪ Musical Interlude ♪', timestamp: Duration(minutes: 2, seconds: 5)),
    const LyricLine(text: '', timestamp: Duration(minutes: 2, seconds: 30)),
    const LyricLine(text: 'Colors blend across the sky', timestamp: Duration(minutes: 2, seconds: 35)),
    const LyricLine(text: 'Time goes by, we wonder why', timestamp: Duration(minutes: 2, seconds: 43)),
    const LyricLine(text: 'But in this moment nothing matters', timestamp: Duration(minutes: 2, seconds: 50)),
    const LyricLine(text: 'Hearts are full, the world gets better', timestamp: Duration(minutes: 2, seconds: 58)),
    const LyricLine(text: '', timestamp: Duration(minutes: 3, seconds: 10)),
    const LyricLine(text: 'Oh oh oh, summer vibes', timestamp: Duration(minutes: 3, seconds: 15)),
    const LyricLine(text: 'Feel alive, feel alive', timestamp: Duration(minutes: 3, seconds: 23)),
    const LyricLine(text: '', timestamp: Duration(minutes: 3, seconds: 30)),
    const LyricLine(text: '♪ Fade Out ♪', timestamp: Duration(minutes: 3, seconds: 45)),
  ];

  static final List<LyricLine> _genericLyrics = [
    const LyricLine(text: '♪ Instrumental ♪', timestamp: Duration.zero),
    const LyricLine(text: 'Lost in the rhythm of the night', timestamp: Duration(seconds: 20)),
    const LyricLine(text: 'Every beat feels so right', timestamp: Duration(seconds: 28)),
    const LyricLine(text: 'Moving through the sound and light', timestamp: Duration(seconds: 36)),
    const LyricLine(text: 'Everything is burning bright', timestamp: Duration(seconds: 44)),
    const LyricLine(text: '', timestamp: Duration(seconds: 52)),
    const LyricLine(text: 'Turn it up, let it play', timestamp: Duration(minutes: 1)),
    const LyricLine(text: 'Music takes the pain away', timestamp: Duration(minutes: 1, seconds: 8)),
    const LyricLine(text: 'Close your eyes and feel the sound', timestamp: Duration(minutes: 1, seconds: 16)),
    const LyricLine(text: 'Let your feet leave the ground', timestamp: Duration(minutes: 1, seconds: 24)),
    const LyricLine(text: '', timestamp: Duration(minutes: 1, seconds: 32)),
    const LyricLine(text: 'We are the dreamers of the night', timestamp: Duration(minutes: 1, seconds: 40)),
    const LyricLine(text: 'Chasing stars with all our might', timestamp: Duration(minutes: 1, seconds: 48)),
    const LyricLine(text: 'Hand in hand we find our way', timestamp: Duration(minutes: 2)),
    const LyricLine(text: 'Until the dawn of a new day', timestamp: Duration(minutes: 2, seconds: 8)),
    const LyricLine(text: '', timestamp: Duration(minutes: 2, seconds: 20)),
    const LyricLine(text: '♪ Instrumental Break ♪', timestamp: Duration(minutes: 2, seconds: 25)),
    const LyricLine(text: '', timestamp: Duration(minutes: 2, seconds: 50)),
    const LyricLine(text: 'The melody will never end', timestamp: Duration(minutes: 3)),
    const LyricLine(text: 'Around each corner, every bend', timestamp: Duration(minutes: 3, seconds: 8)),
    const LyricLine(text: 'This is where we all belong', timestamp: Duration(minutes: 3, seconds: 16)),
    const LyricLine(text: 'Together in this endless song', timestamp: Duration(minutes: 3, seconds: 24)),
    const LyricLine(text: '', timestamp: Duration(minutes: 3, seconds: 35)),
    const LyricLine(text: '♪ Fade Out ♪', timestamp: Duration(minutes: 3, seconds: 45)),
  ];
}
