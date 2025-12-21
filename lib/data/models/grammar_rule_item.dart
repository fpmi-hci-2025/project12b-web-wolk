import 'package:equatable/equatable.dart';

/// Represents a grammar rule from an article
class GrammarRuleItem extends Equatable {
  final int id;
  final String name;
  final String? note;
  final String? example;

  const GrammarRuleItem({
    required this.id,
    required this.name,
    this.note,
    this.example,
  });

  factory GrammarRuleItem.fromJson(Map<String, dynamic> json) {
    return GrammarRuleItem(
      id: json['id'] as int,
      name: json['name'] as String,
      note: json['note'] as String?,
      example: json['example'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'note': note,
      'example': example,
    };
  }

  @override
  List<Object?> get props => [id, name, note, example];
}


