import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:client/core/providers/current_sound_notifier.dart';
import 'package:client/core/providers/current_user_notifier.dart';
import 'package:client/core/theme/app_pallete.dart';
import 'package:client/features/home/viewmodel/home_viewmodel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/core/utils.dart';

class MusicPlayer extends ConsumerWidget {
  const MusicPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final music = ref.watch(currentSoundNotiferProvider);
    final musicNotifer = ref.read(currentSoundNotiferProvider.notifier);
    final userFavorites = ref.watch(
      currentUserNotifierProvider.select((user) => user!.favorites),
    );

    final musicColor = hextToColor(music!.color);

    final fav = userFavorites
        .where((favSong) => favSong.song_id == music.id)
        .toList()
        .isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [musicColor, const Color(0xff121212)],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Scaffold(
        backgroundColor: Pallete.transparentColor,
        appBar: AppBar(
          backgroundColor: Pallete.transparentColor,
          leading: Transform.translate(
            offset: const Offset(-15, 0),
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Image.asset('assets/images/pull-down-arrow.png'),
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 30),
                child: Hero(
                  tag: 'music-image',
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(
                        image: NetworkImage(music.thumbnail),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            music.name,
                            style: const TextStyle(
                              color: Pallete.whiteColor,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            music.artist,
                            style: const TextStyle(
                              color: Pallete.subtitleText,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      IconButton(
                        onPressed: () async {
                          await ref
                              .read(homeViewModelProvider.notifier)
                              .favSong(songId: music.id);
                        },
                        icon:  Icon(
                          fav
                              ? CupertinoIcons.heart_fill
                              : CupertinoIcons.heart,
                          color: Pallete.whiteColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  StreamBuilder(
                    stream: musicNotifer.audioPlayer!.positionStream,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox();
                      }
                      final duration = musicNotifer.audioPlayer!.duration!;
                      final position = snapshot.data!;
                      final passedDurationString = position.inSeconds.toMMSS();
                      final durationString = duration.inSeconds.toMMSS();
                      double sliderValue = 0.0;
                      sliderValue =
                          position.inMilliseconds / duration.inMilliseconds;

                      return Column(
                        children: [
                          StatefulBuilder(
                            builder: (context, StateSetter builderState) {
                              return SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: Pallete.whiteColor,
                                  inactiveTickMarkColor: Pallete.whiteColor
                                      .withValues(alpha: 0.117),
                                  thumbColor: Pallete.whiteColor,
                                  trackHeight: 4,
                                  overlayShape: SliderComponentShape.noOverlay,
                                ),
                                child: Slider(
                                  activeColor: Pallete.whiteColor,
                                  value: sliderValue,
                                  onChanged: (value) {
                                    builderState(() {
                                      sliderValue = value;
                                    });
                                  },

                                  onChangeEnd: musicNotifer.updateSongPosition,
                                ),
                              );
                            },
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                passedDurationString,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w300,
                                  color: Pallete.whiteColor,
                                ),
                              ),
                              Text(
                                durationString,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w300,
                                  color: Pallete.whiteColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset('assets/images/shuffle.png'),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset('assets/images/previus-song.png'),
                      ),
                      IconButton(
                        onPressed: musicNotifer.playPause,
                        icon: Icon(
                          musicNotifer.isPlaying
                              ? CupertinoIcons.pause_solid
                              : CupertinoIcons.play_circle_fill,
                          size: 80,
                          color: Pallete.whiteColor,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset('assets/images/next-song.png'),
                      ),
                      GestureDetector(
                        onTap: () async {
                          musicNotifer.repeteSong();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Image.asset('assets/images/repeat.png'),
                        ),
                      ),
                    ],
                  ),
                  const Expanded(child: SizedBox()),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset('assets/images/connect-device.png'),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset('assets/images/playlist.png'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
