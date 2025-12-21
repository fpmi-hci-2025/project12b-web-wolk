import 'package:equatable/equatable.dart';

/// Represents a user word in a collection
class UserWord extends Equatable {
  final String id;
  final String word;
  final String translation;
  final String? example;
  final int reviewCount;
  final String? nextReviewDate;

  const UserWord({
    required this.id,
    required this.word,
    required this.translation,
    this.example,
    required this.reviewCount,
    this.nextReviewDate,
  });

  factory UserWord.fromJson(Map<String, dynamic> json) {
    return UserWord(
      id: json['id'] as String,
      word: json['word'] as String,
      translation: json['translation'] as String,
      example: json['example'] as String?,
      reviewCount: json['review_count'] as int? ?? 0,
      nextReviewDate: json['next_review_date'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'translation': translation,
      'example': example,
      'review_count': reviewCount,
      'next_review_date': nextReviewDate,
    };
  }

  @override
  List<Object?> get props => [
        id,
        word,
        translation,
        example,
        reviewCount,
        nextReviewDate,
      ];
}

/// Represents a word for review
class ReviewWord extends Equatable {
  final String id;
  final String word;
  final String translation;
  final String? example;

  const ReviewWord({
    required this.id,
    required this.word,
    required this.translation,
    this.example,
  });

  factory ReviewWord.fromJson(Map<String, dynamic> json) {
    return ReviewWord(
      id: json['id'] as String,
      word: json['word'] as String,
      translation: json['translation'] as String,
      example: json['example'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'translation': translation,
      'example': example,
    };
  }

  @override
  List<Object?> get props => [id, word, translation, example];
}


