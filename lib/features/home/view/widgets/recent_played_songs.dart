import 'package:client/core/providers/current_sound_notifier.dart';
import 'package:client/core/theme/app_pallete.dart';
import 'package:client/features/home/viewmodel/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecentPlayedSongs extends ConsumerWidget {
  const RecentPlayedSongs({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentSongs = ref
        .watch(homeViewModelProvider.notifier)
        .getRecentlyPlayedSongs();

    return SizedBox(
      height: 200,
      child: GridView.builder(
        itemCount: recentSongs.length,

        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          childAspectRatio: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemBuilder: (context, index) {
          final recent = recentSongs[index];
          return GestureDetector(
            onTap: () =>
                ref.read(currentSoundNotiferProvider.notifier).update(recent),
            child: Container(
              decoration: BoxDecoration(
                color: Pallete.borderColor,
                borderRadius: BorderRadius.circular(5),
              ),
              padding: const EdgeInsets.only(right: 20),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(5),
                        bottomLeft: Radius.circular(5),
                      ),
                      image: DecorationImage(
                        image: NetworkImage(recent.thumbnail),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      recent.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        overflow: TextOverflow.ellipsis,
                      ),
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
