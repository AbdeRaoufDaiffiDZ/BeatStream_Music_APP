import 'package:client/core/theme/app_pallete.dart';
import 'package:client/features/home/view/pages/library_page.dart';
import 'package:client/features/home/view/pages/song_page.dart';
import 'package:client/features/home/view/widgets/music_slab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int selectedIndex = 0;
  final List<Widget> pages = [const SongPage(), const LibraryPage()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          pages[selectedIndex],
          const Positioned(bottom: 0, child: MusicSlap()),
        ],
      ),
      bottomNavigationBar: bottomNavigationBar(),
    );
  }

  Widget bottomNavigationBar() {
    bool selectedTapHome = selectedIndex == 0;
    bool selectedTapLibrary = selectedIndex == 1;

    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: (index) {
        setState(() {
          selectedIndex = index;
        });
      },

      items: [
        BottomNavigationBarItem(
          icon: Image.asset(
            selectedTapHome
                ? 'assets/images/home_filled.png'
                : 'assets/images/home_unfilled.png',
            color: selectedTapHome
                ? Pallete.whiteColor
                : Pallete.inactiveBottomBarItemColor,
          ),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Image.asset(
            'assets/images/library.png',
            color: selectedTapLibrary
                ? Pallete.whiteColor
                : Pallete.inactiveBottomBarItemColor,
          ),
          label: 'Library',
        ),
      ],
    );
  }
}
