import 'package:client/features/home/models/song_model.dart';
import 'package:hive/hive.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_local_repository.g.dart';

@riverpod
HomeLocalRepository homeLocalRepository(HomeLocalRepositoryRef ref){
  return HomeLocalRepository();
}

class HomeLocalRepository {
  final box = Hive.box();

  void uploadLocaclSong(SongModel song) {
    box.put(song.id, song.toJson());
  }
  List<SongModel> loadLoaclSongs() {
    List<SongModel> songs = [];

    for (var key in box.keys){
      songs.add(SongModel.fromJson(box.get(key)));
    }
    return songs;
  }
}
