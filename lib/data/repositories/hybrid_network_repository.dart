import 'dart:developer' as developer;
import '../../domain/repositories/network_repository.dart';
import 'api_network_repository.dart';
import 'mock_network_repository.dart';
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

/// Hybrid repository that uses API for methods available in Swagger
/// and Mock repository for methods not available in API
class HybridNetworkRepository implements NetworkRepository {
  final ApiNetworkRepository _apiRepository;
  final MockNetworkRepository _mockRepository;

  HybridNetworkRepository({
    ApiNetworkRepository? apiRepository,
    MockNetworkRepository? mockRepository,
  })  : _apiRepository = apiRepository ?? ApiNetworkRepository(),
        _mockRepository = mockRepository ?? MockNetworkRepository() {
    developer.log(
      '🔀 HybridNetworkRepository initialized - using API for Swagger endpoints, Mock for others',
      name: 'HybridNetworkRepository',
    );
  }

  // ========== Methods available in Swagger API - use API ==========

  @override
  Future<List<ArticlePreview>> getArticlesPreview({
    int limit = 10,
    int offset = 0,
  }) {
    developer.log(
      '🔀 Hybrid: Delegating getArticlesPreview to API repository',
      name: 'HybridNetworkRepository',
    );
    return _apiRepository.getArticlesPreview(limit: limit, offset: offset);
  }

  @override
  Future<ArticleDetails> getArticleDetails(int id) {
    return _apiRepository.getArticleDetails(id);
  }

  @override
  Future<List<WordCollection>> getWordCollections() {
    return _apiRepository.getWordCollections();
  }

  @override
  Future<WordCollection> createWordCollection(
    String name, {
    String? imagePath,
  }) {
    return _apiRepository.createWordCollection(name, imagePath: imagePath);
  }

  @override
  Future<WordCollectionDetail> getWordCollectionDetail(String collectionId) {
    return _apiRepository.getWordCollectionDetail(collectionId);
  }

  @override
  Future<void> deleteWordCollection(String collectionId) {
    return _apiRepository.deleteWordCollection(collectionId);
  }

  @override
  Future<WordCollectionReview> getWordCollectionReview(String collectionId) {
    developer.log(
      '🔀 Hybrid: Delegating getWordCollectionReview to API repository',
      name: 'HybridNetworkRepository',
    );
    return _apiRepository.getWordCollectionReview(collectionId);
  }

  @override
  Future<UserWord> addWordToCollection(
    String collectionId, {
    required String word,
    required String translation,
    String? example,
  }) {
    return _apiRepository.addWordToCollection(
      collectionId,
      word: word,
      translation: translation,
      example: example,
    );
  }

  @override
  Future<List<SpeakingTopic>> getSpeakingTopics() {
    return _apiRepository.getSpeakingTopics();
  }

  @override
  Future<List<Question>> getTopicQuestions(int topicId) {
    return _apiRepository.getTopicQuestions(topicId);
  }

  @override
  Future<Session> startSession(int topicId) {
    return _apiRepository.startSession(topicId);
  }

  @override
  Future<String> attachAnswerToSession(
    String sessionId,
    int questionId,
    String audioFilePath,
  ) {
    return _apiRepository.attachAnswerToSession(
      sessionId,
      questionId,
      audioFilePath,
    );
  }

  @override
  Future<SessionCompletionResult> completeSession(String sessionId) {
    return _apiRepository.completeSession(sessionId);
  }

  // ========== Methods NOT available in Swagger API - use Mock ==========

  @override
  Future<List<GrammarTopic>> getGrammarTopics() {
    developer.log(
      '🔀 Hybrid: Delegating getGrammarTopics to Mock repository (not in Swagger)',
      name: 'HybridNetworkRepository',
    );
    return _mockRepository.getGrammarTopics();
  }

  @override
  Future<List<AudioRecord>> getAudioRecords() {
    return _mockRepository.getAudioRecords();
  }

  @override
  Future<List<AssessmentResult>> getAssessmentHistory() {
    return _mockRepository.getAssessmentHistory();
  }

  @override
  Future<ArticleAnalysis> analyzeArticle(String id) {
    return _mockRepository.analyzeArticle(id);
  }

  @override
  Future<void> deleteWord(String wordId) {
    return _mockRepository.deleteWord(wordId);
  }

  // ========== Legacy methods - delegate to appropriate repository ==========

  @override
  Future<List<WordGroup>> getFlashcardGroups() {
    // Use API to get collections and convert to WordGroup
    return _apiRepository.getFlashcardGroups();
  }

  @override
  Future<void> addFlashcardGroup(String name) {
    // Use API to create collection
    return _apiRepository.addFlashcardGroup(name);
  }

  @override
  Future<void> addWord(String groupId, FlashCard word) {
    // Use API to add word to collection
    return _apiRepository.addWord(groupId, word);
  }

  @override
  Future<List<FlashCard>> getWordsForGroup(String groupId) {
    // Use API to get words from collection
    return _apiRepository.getWordsForGroup(groupId);
  }

  @override
  Future<void> deleteGroup(String groupId) {
    // Use API to delete collection
    return _apiRepository.deleteGroup(groupId);
  }

  @override
  Future<List<Question>> getQuestions(String topicId) {
    // Use API to get questions by topic
    final topicIdInt = int.tryParse(topicId);
    if (topicIdInt != null) {
      return _apiRepository.getTopicQuestions(topicIdInt);
    }
    // Fallback to mock if topicId is not a number
    return _mockRepository.getQuestions(topicId);
  }

  @override
  Future<List<Article>> getArticles() {
    // Use API to get articles preview and convert to Article
    return _apiRepository.getArticles();
  }

  @override
  Future<Article> getArticle(String id) {
    // Use API to get article details and convert to Article
    return _apiRepository.getArticle(id);
  }

  @override
  Future<AssessmentResult> assessRecording(String audioBlob, String topicId) {
    // This method is replaced by session API, but for backward compatibility
    // we'll use mock implementation
    return _mockRepository.assessRecording(audioBlob, topicId);
  }
}

