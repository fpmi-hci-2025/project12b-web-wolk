import 'package:equatable/equatable.dart';

/// Represents a vocabulary word from an article
class VocabularyWord extends Equatable {
  final int id;
  final String word;
  final String meaning;
  final String partOfSpeech;

  const VocabularyWord({
    required this.id,
    required this.word,
    required this.meaning,
    required this.partOfSpeech,
  });

  factory VocabularyWord.fromJson(Map<String, dynamic> json) {
    return VocabularyWord(
      id: json['id'] as int,
      word: json['word'] as String,
      meaning: json['meaning'] as String,
      partOfSpeech: json['part_of_speech'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'meaning': meaning,
      'part_of_speech': partOfSpeech,
    };
  }

  @override
  List<Object?> get props => [id, word, meaning, partOfSpeech];
}


