import '../../data/models/word_group.dart';
import '../../data/models/flash_card.dart';
import '../../data/models/grammar_topic.dart';
import '../../data/models/question.dart';
import '../../data/models/audio_record.dart';
import '../../data/models/speaking_topic.dart';
import '../../data/models/assessment_result.dart';
import '../../data/models/article.dart';
import '../../data/models/article_analysis.dart';
import '../../data/models/article_preview.dart';
import '../../data/models/word_collection.dart';
import '../../data/models/user_word.dart';
import '../../data/models/session.dart';

/// Interface for network operations
/// Mock implementation uses local data, real implementation will use HTTP
abstract class NetworkRepository {
  // FlashCards / Collections (legacy methods for backward compatibility)
  Future<List<WordGroup>> getFlashcardGroups();
  Future<void> addFlashcardGroup(String name);
  Future<void> addWord(String groupId, FlashCard word);
  Future<List<FlashCard>> getWordsForGroup(String groupId);
  Future<void> deleteGroup(String groupId);
  Future<void> deleteWord(String wordId);

  // Word Collections (new API methods)
  Future<List<WordCollection>> getWordCollections();
  Future<WordCollection> createWordCollection(String name, {String? imagePath});
  Future<WordCollectionDetail> getWordCollectionDetail(String collectionId);
  Future<void> deleteWordCollection(String collectionId);
  Future<WordCollectionReview> getWordCollectionReview(String collectionId);
  Future<UserWord> addWordToCollection(String collectionId, {
    required String word,
    required String translation,
    String? example,
  });

  // Grammar / Tests
  Future<List<GrammarTopic>> getGrammarTopics();
  Future<List<Question>> getQuestions(String topicId);

  // Listening
  Future<List<AudioRecord>> getAudioRecords();

  // Speaking / Topics
  Future<List<SpeakingTopic>> getSpeakingTopics();
  Future<List<Question>> getTopicQuestions(int topicId);
  
  // Session API
  Future<Session> startSession(int topicId);
  Future<String> attachAnswerToSession(String sessionId, int questionId, String audioFilePath);
  Future<SessionCompletionResult> completeSession(String sessionId);
  
  // Legacy Speaking methods (for backward compatibility)
  Future<AssessmentResult> assessRecording(String audioBlob, String topicId);
  Future<List<AssessmentResult>> getAssessmentHistory();

  // Articles
  Future<List<ArticlePreview>> getArticlesPreview({int limit = 10, int offset = 0});
  Future<ArticleDetails> getArticleDetails(int id);
  
  // Legacy Articles methods (for backward compatibility)
  Future<List<Article>> getArticles();
  Future<Article> getArticle(String id);
  Future<ArticleAnalysis> analyzeArticle(String id);
}
