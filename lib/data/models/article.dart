import 'package:equatable/equatable.dart';
import 'vocabulary_word.dart';
import 'grammar_rule_item.dart';

/// Represents an article for reading practice
/// Supports both old format (for backward compatibility) and new API format
class Article extends Equatable {
  final String id;
  final String title;
  final String? author;
  final String? publishedDate;
  final int readingTime; // in minutes
  final String difficulty;
  final String? excerpt;
  final String content;
  final String? imageUrl;

  const Article({
    required this.id,
    required this.title,
    this.author,
    this.publishedDate,
    required this.readingTime,
    required this.difficulty,
    this.excerpt,
    required this.content,
    this.imageUrl,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    // Support both old format and new API format
    return Article(
      id: (json['id'] is int) ? (json['id'] as int).toString() : json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String?,
      publishedDate: json['publishedDate'] as String?,
      readingTime: json['readingTime'] as int? ?? json['minutes'] as int? ?? 0,
      difficulty: json['difficulty'] as String? ?? json['level'] as String? ?? 'intermediate',
      excerpt: json['excerpt'] as String?,
      content: json['content'] as String,
      imageUrl: json['image_url'] as String? ?? json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'publishedDate': publishedDate,
      'readingTime': readingTime,
      'difficulty': difficulty,
      'excerpt': excerpt,
      'content': content,
      'image_url': imageUrl,
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        author,
        publishedDate,
        readingTime,
        difficulty,
        excerpt,
        content,
        imageUrl,
      ];
}

/// Represents full article details from API (from /articles/{id} endpoint)
class ArticleDetails extends Equatable {
  final int id;
  final String title;
  final String? imageUrl;
  final String level;
  final int minutes;
  final String content;
  final List<VocabularyWord> vocabulary;
  final List<GrammarRuleItem> rules;

  const ArticleDetails({
    required this.id,
    required this.title,
    this.imageUrl,
    required this.level,
    required this.minutes,
    required this.content,
    required this.vocabulary,
    required this.rules,
  });

  factory ArticleDetails.fromJson(Map<String, dynamic> json) {
    return ArticleDetails(
      id: json['id'] as int,
      title: json['title'] as String,
      imageUrl: json['image_url'] as String?,
      level: json['level'] as String,
      minutes: json['minutes'] as int,
      content: json['content'] as String,
      vocabulary: (json['vocabulary'] as List<dynamic>?)
              ?.map((e) => VocabularyWord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      rules: (json['rules'] as List<dynamic>?)
              ?.map((e) => GrammarRuleItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image_url': imageUrl,
      'level': level,
      'minutes': minutes,
      'content': content,
      'vocabulary': vocabulary.map((e) => e.toJson()).toList(),
      'rules': rules.map((e) => e.toJson()).toList(),
    };
  }

  /// Convert to Article for backward compatibility
  Article toArticle() {
    return Article(
      id: id.toString(),
      title: title,
      readingTime: minutes,
      difficulty: level,
      content: content,
      imageUrl: imageUrl,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        imageUrl,
        level,
        minutes,
        content,
        vocabulary,
        rules,
      ];
}
