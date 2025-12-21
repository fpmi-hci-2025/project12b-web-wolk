import 'package:equatable/equatable.dart';

/// Represents a speaking practice topic
/// Supports both old format (String id) and new API format (int id)
class SpeakingTopic extends Equatable {
  final String id;
  final String title;
  final String description;
  final String? difficulty;
  final int? timeLimit; // in seconds
  final String? photoUrl;

  const SpeakingTopic({
    required this.id,
    required this.title,
    required this.description,
    this.difficulty,
    this.timeLimit,
    this.photoUrl,
  });

  factory SpeakingTopic.fromJson(Map<String, dynamic> json) {
    // Support both old format (String id) and new API format (int id)
    final idValue = json['id'];
    final idString = idValue is int ? idValue.toString() : idValue as String;

    return SpeakingTopic(
      id: idString,
      title: json['title'] as String,
      description: json['description'] as String,
      difficulty: json['difficulty'] as String?,
      timeLimit: json['timeLimit'] as int?,
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'difficulty': difficulty,
      'timeLimit': timeLimit,
      'photo_url': photoUrl,
    };
  }

  @override
  List<Object?> get props => [id, title, description, difficulty, timeLimit, photoUrl];
}
