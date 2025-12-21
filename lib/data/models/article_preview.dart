import 'package:equatable/equatable.dart';

/// Represents a preview of an article (from /articles endpoint)
class ArticlePreview extends Equatable {
  final int id;
  final String title;
  final String? imageUrl;
  final String level;
  final int minutesToRead;

  const ArticlePreview({
    required this.id,
    required this.title,
    this.imageUrl,
    required this.level,
    required this.minutesToRead,
  });

  factory ArticlePreview.fromJson(Map<String, dynamic> json) {
    return ArticlePreview(
      id: json['id'] as int,
      title: json['title'] as String,
      imageUrl: json['image_url'] as String?,
      level: json['level'] as String,
      minutesToRead: json['minutes_to_read'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image_url': imageUrl,
      'level': level,
      'minutes_to_read': minutesToRead,
    };
  }

  @override
  List<Object?> get props => [id, title, imageUrl, level, minutesToRead];
}


