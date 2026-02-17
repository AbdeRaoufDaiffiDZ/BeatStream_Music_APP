// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class SongModel {
  final String id;
  final String name;
  final String url;
  final String artist;
  final String color;
  final String thumbnail;

  SongModel({
    required this.id,
    required this.name,
    required this.url,
    required this.artist,
    required this.color,
    required this.thumbnail,
  });

  SongModel copyWith({
    String? id,
    String? name,
    String? url,
    String? artist,
    String? color,
    String? thumbnail,
  }) {
    return SongModel(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      artist: artist ?? this.artist,
      color: color ?? this.color,
      thumbnail: thumbnail ?? this.thumbnail,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'url': url,
      'artist': artist,
      'color': color,
      'thumbnail': thumbnail,
    };
  }

  factory SongModel.fromMap(Map<String, dynamic> map) {
    return SongModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      url: map['url'] ?? '',
      artist: map['artist'] ?? '',
      color: map['color'] ?? '',
      thumbnail: map['thumbnail'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory SongModel.fromJson(String source) => SongModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'SongModel(id: $id, name: $name, url: $url, artist: $artist, color: $color, thumbnail: $thumbnail)';
  }

  @override
  bool operator ==(covariant SongModel other) {
    if (identical(this, other)) return true;
  
    return 
      other.id == id &&
      other.name == name &&
      other.url == url &&
      other.artist == artist &&
      other.color == color &&
      other.thumbnail == thumbnail;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      name.hashCode ^
      url.hashCode ^
      artist.hashCode ^
      color.hashCode ^
      thumbnail.hashCode;
  }
}
