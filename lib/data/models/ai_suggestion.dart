import 'package:equatable/equatable.dart';

/// Represents an AI suggestion for a word collection
class AISuggestion extends Equatable {
  final String word;
  final String translation;
  final String? reason;

  const AISuggestion({
    required this.word,
    required this.translation,
    this.reason,
  });

  factory AISuggestion.fromJson(Map<String, dynamic> json) {
    return AISuggestion(
      word: json['word'] as String,
      translation: json['translation'] as String,
      reason: json['reason'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'translation': translation,
      'reason': reason,
    };
  }

  @override
  List<Object?> get props => [word, translation, reason];
}


