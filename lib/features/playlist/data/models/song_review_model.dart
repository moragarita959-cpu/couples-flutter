import '../../domain/entities/song_review.dart';

class SongReviewModel extends SongReview {
  const SongReviewModel({
    required super.id,
    required super.songId,
    required super.author,
    required super.content,
    required super.styleTags,
    required super.atmosphereScore,
    required super.resonanceScore,
    required super.shareScore,
    required super.createdAt,
  });

  SongReviewModel copyWith({
    String? id,
    String? songId,
    ReviewAuthor? author,
    String? content,
    List<String>? styleTags,
    int? atmosphereScore,
    int? resonanceScore,
    int? shareScore,
    DateTime? createdAt,
  }) {
    return SongReviewModel(
      id: id ?? this.id,
      songId: songId ?? this.songId,
      author: author ?? this.author,
      content: content ?? this.content,
      styleTags: styleTags ?? this.styleTags,
      atmosphereScore: atmosphereScore ?? this.atmosphereScore,
      resonanceScore: resonanceScore ?? this.resonanceScore,
      shareScore: shareScore ?? this.shareScore,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
