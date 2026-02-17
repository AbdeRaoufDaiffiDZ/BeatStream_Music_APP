import 'package:client/core/providers/current_sound_notifier.dart';
import 'package:client/core/providers/current_user_notifier.dart';
import 'package:client/core/theme/app_pallete.dart';
import 'package:client/core/utils.dart';
import 'package:client/features/home/view/widgets/music_player.dart';
import 'package:client/features/home/viewmodel/home_viewmodel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MusicSlap extends ConsumerWidget {
  const MusicSlap({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final music = ref.watch(currentSoundNotiferProvider);
    final musicNotifer = ref.read(currentSoundNotiferProvider.notifier);
    final userFavorites = ref.watch(currentUserNotifierProvider.select((user) => user!.favorites));
    if (music == null) {
      return const SizedBox();
    }
    final fav = userFavorites.where((favSong) => favSong.song_id == music.id).toList().isNotEmpty;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  final tween = Tween(
                    begin: const Offset(0, 1),
                    end: const Offset(0, 0),
                  ).chain(CurveTween(curve: Curves.easeIn));

                  final offsetAnimation = animation.drive(tween);
                  return SlideTransition(
                    position: offsetAnimation,
                    child: child,
                  );
                },
            pageBuilder: (context, animation, seconderyAnimation) {
              return const MusicPlayer();
            },
          ),
        );
      },
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),

            padding: const EdgeInsets.all(10),

            decoration: BoxDecoration(
              color: hextToColor(music.color),
              borderRadius: BorderRadius.circular(4),
            ),
            width: MediaQuery.of(context).size.width - 16,
            height: 66,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Hero(
                      tag: 'music-image',
                      child: Container(
                        width: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          image: DecorationImage(
                            image: NetworkImage(music.thumbnail),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          music.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        Text(
                          music.artist,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Pallete.subtitleText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                Row(
                  children: [
                    IconButton(
                      onPressed: () async {
                        await ref
                            .read(homeViewModelProvider.notifier)
                            .favSong(songId: music.id);
                      },
                      icon:  Icon(
                     fav ?   CupertinoIcons.heart_fill :  CupertinoIcons.heart,
                        color: Pallete.whiteColor,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        musicNotifer.playPause();
                      },
                      icon: Icon(
                        musicNotifer.isPlaying
                            ? CupertinoIcons.pause_solid
                            : CupertinoIcons.play_fill,
                        color: Pallete.whiteColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 0,
            left: 8,
            child: Container(
              padding: const EdgeInsets.all(10),

              decoration: BoxDecoration(
                color: Pallete.inactiveBottomBarItemColor,
                borderRadius: BorderRadius.circular(4),
              ),
              width: MediaQuery.of(context).size.width - 16,
              height: 2,
            ),
          ),
          StreamBuilder(
            stream: musicNotifer.audioPlayer?.positionStream,
            builder: (context, snapchot) {
              if (snapchot.connectionState == ConnectionState.waiting) {
                return const SizedBox();
              }
              final position = snapchot.data;
              final duration = musicNotifer.audioPlayer?.duration;
              double sliderValue = 0.0;
              if (position != null && duration != null) {
                sliderValue = position.inMilliseconds / duration.inMilliseconds;
              }
              return Positioned(
                bottom: 0,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.all(10),

                  decoration: BoxDecoration(
                    color: Pallete.whiteColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  width: sliderValue * (MediaQuery.of(context).size.width - 16),
                  height: 2,
                ),
              );
            },
          ),
        ],
      ),
    );
    //   Container(
    //     height: 20,
    //     decoration: BoxDecoration(
    //       color: hextToColor(music.color),
    //       borderRadius: BorderRadius.circular(10),
    //     ),
    //     width: double.infinity,
    //     // child: Row(
    //     //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //     //   children: [
    //     //     Row(
    //     //       children: [
    //     //         Container(
    //     //           width: 50,
    //     //           height: 50,
    //     //           decoration: BoxDecoration(
    //     //             image: DecorationImage(image: NetworkImage(music.thumbnail)),
    //     //             borderRadius: BorderRadius.circular(10),
    //     //           ),
    //     //         ),
    //     //         const SizedBox(width: 10),
    //     //         Column(
    //     //           children: [
    //     //             Text(
    //     //               music.name,
    //     //               style: const TextStyle(
    //     //                 fontSize: 11,
    //     //                 fontWeight: FontWeight.w700,
    //     //               ),
    //     //             ),
    //     //             Text(
    //     //               music.name,
    //     //               style: const TextStyle(
    //     //                 fontSize: 9,
    //     //                 fontWeight: FontWeight.w700,
    //     //                 color: Pallete.subtitleText,
    //     //               ),
    //     //             ),
    //     //           ],
    //     //         ),
    //     //       ],
    //     //     ),
    //     //     const Row(children: [

    //     //   ],),
    //     //   ],
    //     // ),
    //   );
  }
}
