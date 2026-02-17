import 'dart:io';

import 'package:client/core/models/fav_song_model.dart';
import 'package:client/core/providers/current_user_notifier.dart';
import 'package:client/core/utils.dart';
import 'package:client/features/home/models/song_model.dart';
import 'package:client/features/home/repositories/home_local_repository.dart';
import 'package:client/features/home/repositories/home_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_viewmodel.g.dart';

@riverpod
Future<List<SongModel>> getAllSongs(GetAllSongsRef ref) async {
  final token = ref.read(currentUserNotifierProvider)!.token;
  final res = await ref.watch(homeRepositoryProvider).getAllSongs(token: token);

  return switch (res) {
    Left(value: final l) => throw l.message,
    Right(value: final songs) => songs,
  };
}

@riverpod
Future<List<SongModel>> getAllFavSongs(GetAllFavSongsRef ref) async {
final token =
      ref.watch(currentUserNotifierProvider.select((user) => user!.token));
        final res = await ref.watch(homeRepositoryProvider).favList(token: token);
  return switch (res) {
    Left(value: final l) => throw l.message,
    Right(value: final r) => r,
  };
}

@riverpod
class HomeViewModel extends _$HomeViewModel {
  late HomeRepository _homeRepository;
  late HomeLocalRepository _homeLocalRepository;

  @override
  AsyncValue? build() {
    _homeLocalRepository = ref.watch(homeLocalRepositoryProvider);
    _homeRepository = ref.watch(homeRepositoryProvider);
    return null;
  }

  Future<void> uploadSong({
    required File song,
    required File image,
    required String artist,
    required String songName,
    required Color color,
  }) async {
    state = const AsyncValue.loading();
    final res = await _homeRepository.uploadSong(
      song: song,
      image: image,
      artist: artist,
      songName: songName,
      hexCode: colorToHex(color),
      token: ref.read(currentUserNotifierProvider)!.token,
    );

    final val = switch (res) {
      Left(value: final l) => state = AsyncValue.error(
        l.message,
        StackTrace.current,
      ),
      Right(value: final r) => state = AsyncValue.data(r),
    };

    if (kDebugMode) {
      print(val);
    }
  }

  List<SongModel> getRecentlyPlayedSongs() {
    return _homeLocalRepository.loadLoaclSongs();
  }

  Future<void> favSong({required String songId}) async {
    final res = await _homeRepository.favSong(
      songId: songId,
      token: ref.watch(currentUserNotifierProvider)!.token,
    );
    final val = switch (res) {
      Left(value: final l) => state = AsyncValue.error(
        l.message,
        StackTrace.current,
      ),
      Right(value: final r) => _favSongSuccess(isFav: r, songId: songId),
    };
    if (kDebugMode) {
      print(val);
    }
  }

  AsyncValue _favSongSuccess({required bool isFav, required String songId}) {
    final userNotifier = ref.read(currentUserNotifierProvider.notifier);
    if (isFav) {
      userNotifier.addUser(
        ref
            .read(currentUserNotifierProvider)!
            .copyWith(
              favorites: [
                ...ref.read(currentUserNotifierProvider)!.favorites,
                FavSongModel(id: "", song_id: songId, user_id: ""),
              ],
            ),
      );
    } else {
      userNotifier.addUser(
        ref
            .read(currentUserNotifierProvider)!
            .copyWith(
              favorites: ref
                  .read(currentUserNotifierProvider)!
                  .favorites
                  .where((fav) => fav.song_id != songId)
                  .toList(),
            ),
      );
    }
    ref.invalidate(getAllFavSongsProvider);
    return state = AsyncValue.data(isFav);
  }

}
