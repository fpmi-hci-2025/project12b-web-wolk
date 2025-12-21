import 'package:equatable/equatable.dart';

/// Represents a test question
/// Supports both old format (with options) and new API format (text only)
class Question extends Equatable {
  final String id;
  final String text;
  final List<String>? options;
  final int? correctIndex;
  final String? explanation;

  const Question({
    required this.id,
    required this.text,
    this.options,
    this.correctIndex,
    this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    // Support both old format (with options) and new API format (text only)
    final idValue = json['id'];
    final idString = idValue is int ? idValue.toString() : idValue as String;

    return Question(
      id: idString,
      text: json['text'] as String,
      options: json['options'] != null
          ? (json['options'] as List<dynamic>).map((e) => e as String).toList()
          : null,
      correctIndex: json['correctIndex'] as int?,
      explanation: json['explanation'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      if (options != null) 'options': options,
      if (correctIndex != null) 'correctIndex': correctIndex,
      if (explanation != null) 'explanation': explanation,
    };
  }

  String? get correctAnswer => 
      (options != null && correctIndex != null && correctIndex! < options!.length)
          ? options![correctIndex!]
          : null;

  @override
  List<Object?> get props => [id, text, options, correctIndex, explanation];
}
