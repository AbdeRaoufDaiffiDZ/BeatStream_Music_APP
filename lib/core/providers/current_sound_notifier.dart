import 'package:client/features/home/models/song_model.dart';
import 'package:client/features/home/repositories/home_local_repository.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:just_audio/just_audio.dart';
part 'current_sound_notifier.g.dart';

@riverpod
class CurrentSoundNotifer extends _$CurrentSoundNotifer {
  late HomeLocalRepository _homeLocalRepository;
  AudioPlayer? audioPlayer;
  bool isPlaying = false;
  @override
  SongModel? build() {
    _homeLocalRepository = ref.watch(homeLocalRepositoryProvider);
    return null;
  }

  void update(SongModel song) async {
    await audioPlayer?.stop();
    audioPlayer = AudioPlayer();
    final audioSource = AudioSource.uri(
      Uri.parse(song.url),
      tag: MediaItem(
        // Specify a unique ID for each media item:
        id: song.id,
        // Metadata to display in the notification:
        artist: song.artist,
        title: song.name,
        artUri: Uri.parse(song.thumbnail),
      ),
    );
    await audioPlayer!.setAudioSource(audioSource);

    audioPlayer!.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        audioPlayer!.seek(Duration.zero);
        audioPlayer!.stop();
        isPlaying = false;

        this.state = this.state?.copyWith(color: this.state?.color);
      }
    });
    _homeLocalRepository.uploadLocaclSong(song);
    audioPlayer!.play();
    isPlaying = true;
    state = song;
  }

  void playPause() {
    if (isPlaying) {
      audioPlayer?.pause();
    } else {
      audioPlayer?.play();
    }
    isPlaying = !isPlaying;
    state = state?.copyWith(color: state?.color);
  }

  void repeteSong() {
    audioPlayer?.setLoopMode(LoopMode.all);
    state = state?.copyWith(color: state?.color);
  }

  void updateSongPosition(double position) {
    audioPlayer!.seek(
      Duration(
        milliseconds: (position * audioPlayer!.duration!.inMilliseconds)
            .floor(),
      ),
    );
    state = state?.copyWith(color: state?.color);
  }
}
