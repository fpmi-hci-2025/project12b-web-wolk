import 'package:equatable/equatable.dart';

/// Represents a speaking session
class Session extends Equatable {
  final String id;
  final SessionTopic topic;

  const Session({
    required this.id,
    required this.topic,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'] as String,
      topic: SessionTopic.fromJson(json['topic'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topic': topic.toJson(),
    };
  }

  @override
  List<Object?> get props => [id, topic];
}

/// Represents topic with questions in a session
class SessionTopic extends Equatable {
  final int id;
  final List<SessionQuestion> questions;

  const SessionTopic({
    required this.id,
    required this.questions,
  });

  factory SessionTopic.fromJson(Map<String, dynamic> json) {
    return SessionTopic(
      id: json['id'] as int,
      questions: (json['questions'] as List<dynamic>?)
              ?.map((e) => SessionQuestion.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'questions': questions.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [id, questions];
}

/// Represents a question in a session
class SessionQuestion extends Equatable {
  final int id;
  final String text;

  const SessionQuestion({
    required this.id,
    required this.text,
  });

  factory SessionQuestion.fromJson(Map<String, dynamic> json) {
    return SessionQuestion(
      id: json['id'] as int,
      text: json['text'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
    };
  }

  @override
  List<Object?> get props => [id, text];
}

/// Represents session completion result
class SessionCompletionResult extends Equatable {
  final String overallLevel;
  final String overallFeedback;
  final List<GrammarIssue> grammarIssues;
  final List<RephraseSuggestion> rephraseSuggestions;
  final List<TopWord> topWords;

  const SessionCompletionResult({
    required this.overallLevel,
    required this.overallFeedback,
    required this.grammarIssues,
    required this.rephraseSuggestions,
    required this.topWords,
  });

  factory SessionCompletionResult.fromJson(Map<String, dynamic> json) {
    return SessionCompletionResult(
      overallLevel: json['overall_level'] as String,
      overallFeedback: json['overall_feedback'] as String,
      grammarIssues: (json['grammar_issues'] as List<dynamic>?)
              ?.map((e) => GrammarIssue.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      rephraseSuggestions: (json['rephrase_suggestions'] as List<dynamic>?)
              ?.map((e) =>
                  RephraseSuggestion.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      topWords: (json['top_words'] as List<dynamic>?)
              ?.map((e) => TopWord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'overall_level': overallLevel,
      'overall_feedback': overallFeedback,
      'grammar_issues': grammarIssues.map((e) => e.toJson()).toList(),
      'rephrase_suggestions':
          rephraseSuggestions.map((e) => e.toJson()).toList(),
      'top_words': topWords.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
        overallLevel,
        overallFeedback,
        grammarIssues,
        rephraseSuggestions,
        topWords,
      ];
}

/// Represents a grammar issue
class GrammarIssue extends Equatable {
  final String sentence;
  final String correctedSentence;
  final String explanation;

  const GrammarIssue({
    required this.sentence,
    required this.correctedSentence,
    required this.explanation,
  });

  factory GrammarIssue.fromJson(Map<String, dynamic> json) {
    return GrammarIssue(
      sentence: json['sentence'] as String,
      correctedSentence: json['corrected_sentence'] as String,
      explanation: json['explanation'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sentence': sentence,
      'corrected_sentence': correctedSentence,
      'explanation': explanation,
    };
  }

  @override
  List<Object?> get props => [sentence, correctedSentence, explanation];
}

/// Represents a rephrase suggestion
class RephraseSuggestion extends Equatable {
  final String original;
  final String suggestion;

  const RephraseSuggestion({
    required this.original,
    required this.suggestion,
  });

  factory RephraseSuggestion.fromJson(Map<String, dynamic> json) {
    return RephraseSuggestion(
      original: json['original'] as String,
      suggestion: json['suggestion'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'original': original,
      'suggestion': suggestion,
    };
  }

  @override
  List<Object?> get props => [original, suggestion];
}

/// Represents a top word
class TopWord extends Equatable {
  final String word;
  final String level;

  const TopWord({
    required this.word,
    required this.level,
  });

  factory TopWord.fromJson(Map<String, dynamic> json) {
    return TopWord(
      word: json['word'] as String,
      level: json['level'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'level': level,
    };
  }

  @override
  List<Object?> get props => [word, level];
}

