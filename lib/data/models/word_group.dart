import 'package:equatable/equatable.dart';
import 'flash_card.dart';

/// Represents a group of flashcards (e.g., Travel, Cafe, Education)
class WordGroup extends Equatable {
  final String id;
  final String title;
  final List<FlashCard> words;
  final int? totalWords; // Optional: total words count from API (when words list is not loaded)

  const WordGroup({
    required this.id,
    required this.title,
    required this.words,
    this.totalWords,
  });

  factory WordGroup.fromJson(Map<String, dynamic> json) {
    return WordGroup(
      id: json['id'] as String,
      title: json['title'] as String,
      words: (json['words'] as List<dynamic>?)
              ?.map((e) => FlashCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalWords: json['totalWords'] as int? ?? json['total_words'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'words': words.map((e) => e.toJson()).toList(),
      if (totalWords != null) 'total_words': totalWords,
    };
  }

  WordGroup copyWith({
    String? id,
    String? title,
    List<FlashCard>? words,
    int? totalWords,
  }) {
    return WordGroup(
      id: id ?? this.id,
      title: title ?? this.title,
      words: words ?? this.words,
      totalWords: totalWords ?? this.totalWords,
    );
  }

  /// Get word count - use totalWords from API if available, otherwise use words.length
  int get wordCount => totalWords ?? words.length;

  @override
  List<Object?> get props => [id, title, words, totalWords];
}
