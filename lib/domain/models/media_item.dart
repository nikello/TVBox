import 'package:flutter/foundation.dart';

/// Media content category.
enum MediaType { movie, series, anime, documentary, other }

/// Movie or series metadata item displayed in Catalog, Search, and Library.
@immutable
class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    this.originalTitle,
    this.year,
    this.posterUrl,
    this.backdropUrl,
    this.description,
    this.genres = const <String>[],
    this.rating,
    this.mediaType = MediaType.movie,
  });

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    final typeRaw = json['mediaType'] as String? ?? 'movie';
    final mediaType = MediaType.values.firstWhere(
      (value) => value.name == typeRaw,
      orElse: () => MediaType.movie,
    );
    final rawGenres = json['genres'] as List<dynamic>? ?? const <dynamic>[];

    return MediaItem(
      id: json['id'] as String,
      title: json['title'] as String,
      originalTitle: json['originalTitle'] as String?,
      year: json['year'] as int?,
      posterUrl: json['posterUrl'] as String?,
      backdropUrl: json['backdropUrl'] as String?,
      description: json['description'] as String?,
      genres: rawGenres.map((e) => e.toString()).toList(growable: false),
      rating: (json['rating'] as num?)?.toDouble(),
      mediaType: mediaType,
    );
  }

  final String id;
  final String title;
  final String? originalTitle;
  final int? year;
  final String? posterUrl;
  final String? backdropUrl;
  final String? description;
  final List<String> genres;
  final double? rating;
  final MediaType mediaType;

  MediaItem copyWith({
    String? id,
    String? title,
    String? originalTitle,
    int? year,
    String? posterUrl,
    String? backdropUrl,
    String? description,
    List<String>? genres,
    double? rating,
    MediaType? mediaType,
  }) {
    return MediaItem(
      id: id ?? this.id,
      title: title ?? this.title,
      originalTitle: originalTitle ?? this.originalTitle,
      year: year ?? this.year,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      description: description ?? this.description,
      genres: genres ?? this.genres,
      rating: rating ?? this.rating,
      mediaType: mediaType ?? this.mediaType,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    if (originalTitle != null) 'originalTitle': originalTitle,
    if (year != null) 'year': year,
    if (posterUrl != null) 'posterUrl': posterUrl,
    if (backdropUrl != null) 'backdropUrl': backdropUrl,
    if (description != null) 'description': description,
    'genres': genres,
    if (rating != null) 'rating': rating,
    'mediaType': mediaType.name,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          originalTitle == other.originalTitle &&
          year == other.year &&
          posterUrl == other.posterUrl &&
          backdropUrl == other.backdropUrl &&
          description == other.description &&
          listEquals(genres, other.genres) &&
          rating == other.rating &&
          mediaType == other.mediaType;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    originalTitle,
    year,
    posterUrl,
    backdropUrl,
    description,
    Object.hashAll(genres),
    rating,
    mediaType,
  );
}
