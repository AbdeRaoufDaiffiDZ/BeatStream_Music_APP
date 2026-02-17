import 'dart:convert';
import 'dart:io';
import 'package:client/core/constants/server_constant.dart';
import 'package:client/core/failure/failure.dart';
import 'package:client/features/home/models/song_model.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_repository.g.dart';

@riverpod
HomeRepository homeRepository(HomeRepositoryRef ref) {
  return HomeRepository();
}

class HomeRepository {
  Future<Either<AppFailure, String>> uploadSong({
    required File song,
    required File image,
    required String artist,
    required String songName,
    required String hexCode,
    required String token,
  }) async {
    try {
      final req = http.MultipartRequest(
        'POST',
        Uri.parse('${ServerConstant.serverURL}/${ServerConstant.songUpload}'),
      );
      req
        ..files.addAll([
          await http.MultipartFile.fromPath('song', song.path),
          await http.MultipartFile.fromPath('thumbnail', image.path),
        ])
        ..fields.addAll({
          'artist': artist,
          'song_name': songName,
          'hex_code': hexCode,
        })
        ..headers.addAll({'x-auth-token': token});

      final res = await req.send();
      if (res.statusCode != 201) {
        return Left(AppFailure(await res.stream.bytesToString()));
      }
      return Right(await res.stream.bytesToString());
    } catch (e) {
      return Left(AppFailure(e.toString()));
    }
  }

  Future<Either<AppFailure, List<SongModel>>> getAllSongs({
    required String token,
  }) async {
    try {
      List<SongModel> songs = [];
      final response = await http.get(
        Uri.parse('${ServerConstant.serverURL}/${ServerConstant.songList}'),
        headers: {'Content-Type': 'application/json', 'x-auth-token': token},
      );
      var resBodyMap = jsonDecode(response.body);
      if (response.statusCode != 200) {
        resBodyMap = resBodyMap as Map<String, dynamic>;
        return Left(AppFailure(resBodyMap['detail']));
      }

      resBodyMap = resBodyMap as List;
      for (final map in resBodyMap) {
        songs.add(SongModel.fromMap(map));
      }
      return Right(songs);
      // ignore: empty_catches
    } catch (e) {
      return Left(AppFailure(e.toString()));
    }
  }

  Future<Either<AppFailure, bool>> favSong({
    required String songId,
    required String token,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ServerConstant.serverURL}/${ServerConstant.favSong}'),
        body: jsonEncode(
          {"song_id": songId}
        ),
        headers: {"Content-type": "application/json", "x-auth-token": token},
      );
      var resBodyMap = jsonDecode(response.body);

      if (response.statusCode != 200) {
        return Left(AppFailure(resBodyMap["detail"]));
      }
      return Right(resBodyMap["message"]);
    } catch (e) {
      return Left(AppFailure(e.toString()));
    }
  }

  Future<Either<AppFailure, List<SongModel>>> favList({
    required String token,
  }) async {
    try {
      List<SongModel> favSongs = [];
      final response = await http.get(
        Uri.parse('${ServerConstant.serverURL}/${ServerConstant.favList}'),
        headers: {"Content-type": "application/json", "x-auth-token": token},
      );
      var resBodyMap = jsonDecode(response.body);

      if (response.statusCode != 200) {
        return Left(AppFailure(resBodyMap["detail"]));
      }
      resBodyMap = resBodyMap as List;

      for (final map in resBodyMap) {
        favSongs.add(SongModel.fromMap(map['song']));
      }
      return Right(favSongs);
    } catch (e) {
      return Left(AppFailure(e.toString()));
    }
  }
}
