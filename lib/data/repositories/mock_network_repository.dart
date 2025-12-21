import 'dart:math';
import '../../domain/repositories/network_repository.dart';
import '../models/word_group.dart';
import '../models/flash_card.dart';
import '../models/grammar_topic.dart';
import '../models/question.dart';
import '../models/audio_record.dart';
import '../models/speaking_topic.dart';
import '../models/assessment_result.dart';
import '../models/article.dart';
import '../models/article_analysis.dart';
import '../models/article_preview.dart';
import '../models/word_collection.dart';
import '../models/user_word.dart';
import '../models/session.dart';
import '../mock_data/mock_flashcard_data.dart';
import '../mock_data/mock_grammar_data.dart';
import '../mock_data/mock_audio_data.dart';
import '../mock_data/mock_speaking_data.dart';
import '../models/article_analysis.dart' show ArticleAnalysis;
import '../mock_data/mock_articles_data.dart';

/// Mock implementation of NetworkRepository using in-memory data
class MockNetworkRepository implements NetworkRepository {
  // In-memory storage for flashcards (mutable copy)
  final List<WordGroup> _groups = List.from(mockFlashcardGroups);

  // In-memory storage for assessment history
  final List<AssessmentResult> _assessmentHistory = [];

  // Simulate network delay
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<List<WordGroup>> getFlashcardGroups() async {
    await _simulateDelay();
    return List.from(_groups);
  }

  @override
  Future<void> addFlashcardGroup(String name) async {
    await _simulateDelay();
    final newGroup = WordGroup(
      id: 'g-${DateTime.now().millisecondsSinceEpoch}',
      title: name,
      words: const [],
    );
    _groups.add(newGroup);
  }

  @override
  Future<void> addWord(String groupId, FlashCard word) async {
    await _simulateDelay();
    final groupIndex = _groups.indexWhere((g) => g.id == groupId);
    if (groupIndex != -1) {
      final group = _groups[groupIndex];
      final updatedWords = List<FlashCard>.from(group.words)..add(word);
      _groups[groupIndex] = group.copyWith(words: updatedWords);
    }
  }

  @override
  Future<List<FlashCard>> getWordsForGroup(String groupId) async {
    await _simulateDelay();
    final group = _groups.firstWhere(
      (g) => g.id == groupId,
      orElse: () => const WordGroup(id: '', title: '', words: []),
    );
    return group.words;
  }

  @override
  Future<void> deleteGroup(String groupId) async {
    await _simulateDelay();
    _groups.removeWhere((g) => g.id == groupId);
  }

  @override
  Future<void> deleteWord(String wordId) async {
    await _simulateDelay();
    for (var i = 0; i < _groups.length; i++) {
      final group = _groups[i];
      final updatedWords = group.words.where((w) => w.id != wordId).toList();
      if (updatedWords.length != group.words.length) {
        _groups[i] = group.copyWith(words: updatedWords);
        break;
      }
    }
  }

  @override
  Future<List<GrammarTopic>> getGrammarTopics() async {
    await _simulateDelay();
    return List.from(mockGrammarTopics);
  }

  @override
  Future<List<Question>> getQuestions(String topicId) async {
    await _simulateDelay();
    return List.from(mockQuestions[topicId] ?? []);
  }

  @override
  Future<List<AudioRecord>> getAudioRecords() async {
    await _simulateDelay();
    return List.from(mockAudioRecords);
  }

  @override
  Future<List<SpeakingTopic>> getSpeakingTopics() async {
    await _simulateDelay();
    return List.from(mockSpeakingTopics);
  }

  @override
  Future<AssessmentResult> assessRecording(String audioBlob, String topicId) async {
    await _simulateDelay();

    // Generate mock assessment scores
    final random = Random();
    final result = AssessmentResult(
      id: 'ar-${DateTime.now().millisecondsSinceEpoch}',
      topicId: topicId,
      overallScore: 70 + random.nextInt(25), // 70-95
      pronunciationScore: 65 + random.nextInt(30), // 65-95
      fluencyScore: 70 + random.nextInt(25), // 70-95
      accuracyScore: 75 + random.nextInt(20), // 75-95
      feedback: 'Good effort! Your pronunciation is clear, and your fluency shows improvement. '
          'Consider working on vocabulary range and grammatical accuracy.',
      timestamp: DateTime.now(),
    );

    _assessmentHistory.add(result);
    return result;
  }

  @override
  Future<List<AssessmentResult>> getAssessmentHistory() async {
    await _simulateDelay();
    return List.from(_assessmentHistory.reversed);
  }

  @override
  Future<List<Article>> getArticles() async {
    await _simulateDelay();
    return List.from(mockArticles);
  }

  @override
  Future<Article> getArticle(String id) async {
    await _simulateDelay();
    return mockArticles.firstWhere(
      (a) => a.id == id,
      orElse: () => throw Exception('Article not found'),
    );
  }

  @override
  Future<ArticleAnalysis> analyzeArticle(String id) async {
    await _simulateDelay();

    final analysis = mockArticleAnalyses[id];
    if (analysis != null) {
      return analysis;
    }

    throw Exception('Analysis not available for this article');
  }

  // ========== New API methods - Mock implementations ==========

  @override
  Future<List<ArticlePreview>> getArticlesPreview({
    int limit = 10,
    int offset = 0,
  }) async {
    await _simulateDelay();
    final articles = await getArticles();
    return articles
        .skip(offset)
        .take(limit)
        .map((article) => ArticlePreview(
              id: int.tryParse(article.id) ?? 0,
              title: article.title,
              imageUrl: article.imageUrl,
              level: article.difficulty,
              minutesToRead: article.readingTime,
            ))
        .toList();
  }

  @override
  Future<ArticleDetails> getArticleDetails(int id) async {
    await _simulateDelay();
    final article = await getArticle(id.toString());
    return ArticleDetails(
      id: int.tryParse(article.id) ?? 0,
      title: article.title,
      imageUrl: article.imageUrl,
      level: article.difficulty,
      minutes: article.readingTime,
      content: article.content,
      vocabulary: const [],
      rules: const [],
    );
  }

  @override
  Future<List<WordCollection>> getWordCollections() async {
    await _simulateDelay();
    final groups = await getFlashcardGroups();
    return groups.map((group) {
      return WordCollection(
        id: group.id,
        name: group.title,
        totalWords: group.wordCount, // Use wordCount which considers totalWords
        learnedWords: 0,
        currentStreakDays: 0,
        createdAt: DateTime.now().toIso8601String(),
      );
    }).toList();
  }

  @override
  Future<WordCollection> createWordCollection(
    String name, {
    String? imagePath,
  }) async {
    await _simulateDelay();
    await addFlashcardGroup(name);
    final groups = await getFlashcardGroups();
    final newGroup = groups.last;
    return WordCollection(
      id: newGroup.id,
      name: newGroup.title,
      totalWords: 0,
      learnedWords: 0,
      currentStreakDays: 0,
      createdAt: DateTime.now().toIso8601String(),
      imageUrl: imagePath,
    );
  }

  @override
  Future<WordCollectionDetail> getWordCollectionDetail(String collectionId) async {
    await _simulateDelay();
    final words = await getWordsForGroup(collectionId);
    final group = _groups.firstWhere(
      (g) => g.id == collectionId,
      orElse: () => const WordGroup(id: '', title: '', words: []),
    );
    return WordCollectionDetail(
      id: collectionId,
      name: group.title,
      totalWords: words.length,
      userWords: words.map((word) {
        return UserWord(
          id: word.id,
          word: word.word,
          translation: word.translation,
          example: word.transcription.isNotEmpty ? word.transcription : null,
          reviewCount: 0,
        );
      }).toList(),
      aiSuggestions: const [],
    );
  }

  @override
  Future<void> deleteWordCollection(String collectionId) async {
    await _simulateDelay();
    await deleteGroup(collectionId);
  }

  @override
  Future<WordCollectionReview> getWordCollectionReview(String collectionId) async {
    await _simulateDelay();
    final words = await getWordsForGroup(collectionId);
    final group = _groups.firstWhere(
      (g) => g.id == collectionId,
      orElse: () => const WordGroup(id: '', title: '', words: []),
    );
    return WordCollectionReview(
      id: collectionId,
      name: group.title,
      totalWordsForReview: words.length,
      reviewWords: words.map((word) {
        return ReviewWord(
          id: word.id,
          word: word.word,
          translation: word.translation,
          example: word.transcription.isNotEmpty ? word.transcription : null,
        );
      }).toList(),
    );
  }

  @override
  Future<UserWord> addWordToCollection(
    String collectionId, {
    required String word,
    required String translation,
    String? example,
  }) async {
    await _simulateDelay();
    final flashCard = FlashCard(
      id: 'w-${DateTime.now().millisecondsSinceEpoch}',
      word: word,
      transcription: example ?? '',
      translation: translation,
    );
    await addWord(collectionId, flashCard);
    return UserWord(
      id: flashCard.id,
      word: flashCard.word,
      translation: flashCard.translation,
      example: example,
      reviewCount: 0,
    );
  }

  @override
  Future<List<Question>> getTopicQuestions(int topicId) async {
    await _simulateDelay();
    return getQuestions(topicId.toString());
  }

  @override
  Future<Session> startSession(int topicId) async {
    await _simulateDelay();
    final questions = await getTopicQuestions(topicId);
    return Session(
      id: 'session-${DateTime.now().millisecondsSinceEpoch}',
      topic: SessionTopic(
        id: topicId,
        questions: questions.map((q) {
          return SessionQuestion(
            id: int.tryParse(q.id) ?? 0,
            text: q.text,
          );
        }).toList(),
      ),
    );
  }

  @override
  Future<String> attachAnswerToSession(
    String sessionId,
    int questionId,
    String audioFilePath,
  ) async {
    await _simulateDelay();
    return 'Answer attached successfully';
  }

  @override
  Future<SessionCompletionResult> completeSession(String sessionId) async {
    await _simulateDelay();
    final random = Random();
    return SessionCompletionResult(
      overallLevel: ['A1', 'A2', 'B1', 'B2', 'C1'][random.nextInt(5)],
      overallFeedback: 'Good effort! Your pronunciation is clear, and your fluency shows improvement.',
      grammarIssues: const [],
      rephraseSuggestions: const [],
      topWords: const [],
    );
  }
}
