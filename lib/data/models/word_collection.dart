import 'package:equatable/equatable.dart';
import 'user_word.dart';
import 'ai_suggestion.dart';

/// Represents a word collection (from /collections endpoint)
class WordCollection extends Equatable {
  final String id;
  final String name;
  final String? imageUrl;
  final int totalWords;
  final int learnedWords;
  final int currentStreakDays;
  final String createdAt;

  const WordCollection({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.totalWords,
    required this.learnedWords,
    required this.currentStreakDays,
    required this.createdAt,
  });

  factory WordCollection.fromJson(Map<String, dynamic> json) {
    return WordCollection(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: json['image_url'] as String?,
      totalWords: json['total_words'] as int,
      learnedWords: json['learned_words'] as int,
      currentStreakDays: json['current_streak_days'] as int,
      createdAt: json['created_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image_url': imageUrl,
      'total_words': totalWords,
      'learned_words': learnedWords,
      'current_streak_days': currentStreakDays,
      'created_at': createdAt,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        imageUrl,
        totalWords,
        learnedWords,
        currentStreakDays,
        createdAt,
      ];
}

/// Represents detailed word collection with words and AI suggestions
class WordCollectionDetail extends Equatable {
  final String id;
  final String name;
  final int totalWords;
  final List<UserWord> userWords;
  final List<AISuggestion> aiSuggestions;

  const WordCollectionDetail({
    required this.id,
    required this.name,
    required this.totalWords,
    required this.userWords,
    required this.aiSuggestions,
  });

  factory WordCollectionDetail.fromJson(Map<String, dynamic> json) {
    return WordCollectionDetail(
      id: json['id'] as String,
      name: json['name'] as String,
      totalWords: json['total_words'] as int,
      userWords: (json['user_words'] as List<dynamic>?)
              ?.map((e) => UserWord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      aiSuggestions: (json['ai_suggestions'] as List<dynamic>?)
              ?.map((e) => AISuggestion.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'total_words': totalWords,
      'user_words': userWords.map((e) => e.toJson()).toList(),
      'ai_suggestions': aiSuggestions.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [id, name, totalWords, userWords, aiSuggestions];
}

/// Represents review words for a collection
class WordCollectionReview extends Equatable {
  final String id;
  final String name;
  final int totalWordsForReview;
  final List<ReviewWord> reviewWords;

  const WordCollectionReview({
    required this.id,
    required this.name,
    required this.totalWordsForReview,
    required this.reviewWords,
  });

  factory WordCollectionReview.fromJson(Map<String, dynamic> json) {
    return WordCollectionReview(
      id: json['id'] as String,
      name: json['name'] as String,
      totalWordsForReview: json['total_words_for_review'] as int,
      reviewWords: (json['review_words'] as List<dynamic>?)
              ?.map((e) => ReviewWord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'total_words_for_review': totalWordsForReview,
      'review_words': reviewWords.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [id, name, totalWordsForReview, reviewWords];
}


