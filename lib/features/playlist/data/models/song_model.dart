import '../../domain/entities/song.dart';

class SongModel extends Song {
  const SongModel({
    required super.id,
    required super.name,
    required super.artist,
    required super.createdAt,
    required super.preference,
  });

  SongModel copyWith({
    String? id,
    String? name,
    String? artist,
    DateTime? createdAt,
    SongPreference? preference,
  }) {
    return SongModel(
      id: id ?? this.id,
      name: name ?? this.name,
      artist: artist ?? this.artist,
      createdAt: createdAt ?? this.createdAt,
      preference: preference ?? this.preference,
    );
  }
}
