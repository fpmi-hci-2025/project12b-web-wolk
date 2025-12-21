import 'dart:developer' as developer;
import 'dart:html' as html;
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../core/api/api_client.dart';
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

/// Real implementation of NetworkRepository using HTTP API
class ApiNetworkRepository implements NetworkRepository {
  final Dio _dio;

  ApiNetworkRepository({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  // Helper method to handle API responses
  T _handleResponse<T>(Response response, T Function(dynamic) fromJson) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        final dataValue = data['data'];
        // Handle null data - return null if T is nullable, otherwise throw
        if (dataValue == null) {
          if (T.toString().endsWith('?')) {
            return null as T;
          }
          // For non-nullable types, try to use the whole response or return default
          return fromJson(data);
        }
        return fromJson(dataValue);
      }
      return fromJson(data);
    }
    throw Exception('Unexpected status code: ${response.statusCode}');
  }

  // Helper method to handle errors
  void _handleError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final errorData = error.response!.data;
      
      String message;
      if (errorData is Map && errorData.containsKey('error')) {
        final errorObj = errorData['error'];
        if (errorObj is Map) {
          message = errorObj['message'] ?? 'Unknown error';
          // Extract more user-friendly message from database errors
          if (message.contains('duplicate key value violates unique constraint')) {
            message = 'This recording has already been submitted. Please record a new answer.';
          } else if (message.contains('query execution error')) {
            message = 'Server error while processing your recording. Please try again.';
          }
        } else {
          message = errorObj.toString();
        }
      } else {
        message = 'Request failed with status $statusCode';
      }
      
      developer.log(
        '❌ API Error Response: Status $statusCode - $message',
        name: 'ApiNetworkRepository',
      );
      
      throw Exception(message);
    } else {
      // Check for CORS errors
      final errorMessage = error.message ?? '';
      if (errorMessage.contains('XMLHttpRequest') || 
          errorMessage.contains('CORS') ||
          error.type == DioExceptionType.connectionError) {
        throw Exception(
          'CORS Error: The server does not allow requests from this origin. '
          'Please check:\n'
          '1. Server CORS configuration allows your domain\n'
          '2. Or use Chrome with --disable-web-security flag for development\n'
          '3. Or configure a proxy in web/index.html\n'
          'Original error: ${error.message}',
        );
      }
      throw Exception('Network error: ${error.message}');
    }
  }

  // ========== Articles ==========

  @override
  Future<List<ArticlePreview>> getArticlesPreview({
    int limit = 10,
    int offset = 0,
  }) async {
    try {
      developer.log(
        '🌐 API CALL: GET /articles?limit=$limit&offset=$offset',
        name: 'ApiNetworkRepository',
      );
      final response = await _dio.get(
        '/articles',
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );
      developer.log(
        '✅ API SUCCESS: GET /articles - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      final articles = (data['articles'] as List<dynamic>)
          .map((e) => ArticlePreview.fromJson(e as Map<String, dynamic>))
          .toList();
      return articles;
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: GET /articles - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  @override
  Future<ArticleDetails> getArticleDetails(int id) async {
    try {
      developer.log(
        '🌐 API CALL: GET /articles/$id',
        name: 'ApiNetworkRepository',
      );
      final response = await _dio.get('/articles/$id');
      developer.log(
        '✅ API SUCCESS: GET /articles/$id - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      return ArticleDetails.fromJson(data['article'] as Map<String, dynamic>);
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: GET /articles/$id - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  // ========== Word Collections ==========

  @override
  Future<List<WordCollection>> getWordCollections() async {
    try {
      developer.log(
        '🌐 API CALL: GET /collections',
        name: 'ApiNetworkRepository',
      );
      final response = await _dio.get('/collections');
      developer.log(
        '✅ API SUCCESS: GET /collections - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      final collections = (data['collections'] as List<dynamic>)
          .map((e) => WordCollection.fromJson(e as Map<String, dynamic>))
          .toList();
      return collections;
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: GET /collections - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  @override
  Future<WordCollection> createWordCollection(
    String name, {
    String? imagePath,
  }) async {
    try {
      developer.log(
        '🌐 API CALL: POST /collections - name: $name${imagePath != null ? ", image: $imagePath" : ""}',
        name: 'ApiNetworkRepository',
      );
      final formData = FormData.fromMap({
        'name': name,
        if (imagePath != null)
          'image': await MultipartFile.fromFile(imagePath),
      });

      final response = await _dio.post('/collections', data: formData);
      developer.log(
        '✅ API SUCCESS: POST /collections - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      return WordCollection.fromJson(
        data['data']['collection'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: POST /collections - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  @override
  Future<WordCollectionDetail> getWordCollectionDetail(String collectionId) async {
    try {
      developer.log(
        '🌐 API CALL: GET /collections/$collectionId',
        name: 'ApiNetworkRepository',
      );
      final response = await _dio.get('/collections/$collectionId');
      developer.log(
        '✅ API SUCCESS: GET /collections/$collectionId - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      return WordCollectionDetail.fromJson(
        data['collection'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: GET /collections/$collectionId - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  @override
  Future<void> deleteWordCollection(String collectionId) async {
    try {
      developer.log(
        '🌐 API CALL: DELETE /collections/$collectionId',
        name: 'ApiNetworkRepository',
      );
      await _dio.delete('/collections/$collectionId');
      developer.log(
        '✅ API SUCCESS: DELETE /collections/$collectionId',
        name: 'ApiNetworkRepository',
      );
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: DELETE /collections/$collectionId - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  @override
  Future<WordCollectionReview> getWordCollectionReview(String collectionId) async {
    try {
      developer.log(
        '🌐 API CALL: GET /collections/$collectionId/review',
        name: 'ApiNetworkRepository',
      );
      final response = await _dio.get('/collections/$collectionId/review');
      developer.log(
        '✅ API SUCCESS: GET /collections/$collectionId/review - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      return WordCollectionReview.fromJson(
        data['collection'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: GET /collections/$collectionId/review - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  @override
  Future<UserWord> addWordToCollection(
    String collectionId, {
    required String word,
    required String translation,
    String? example,
  }) async {
    try {
      developer.log(
        '🌐 API CALL: POST /collections/$collectionId/words - word: $word, translation: $translation',
        name: 'ApiNetworkRepository',
      );
      final response = await _dio.post(
        '/collections/$collectionId/words',
        data: {
          'word': word,
          'translation': translation,
          if (example != null) 'example': example,
        },
      );
      developer.log(
        '✅ API SUCCESS: POST /collections/$collectionId/words - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      return UserWord.fromJson(data['word'] as Map<String, dynamic>);
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: POST /collections/$collectionId/words - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  // ========== Topics ==========

  @override
  Future<List<SpeakingTopic>> getSpeakingTopics() async {
    try {
      developer.log(
        '🌐 API CALL: GET /topics',
        name: 'ApiNetworkRepository',
      );
      final response = await _dio.get('/topics');
      developer.log(
        '✅ API SUCCESS: GET /topics - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      final topics = (data['topics'] as List<dynamic>)
          .map((e) => SpeakingTopic.fromJson(e as Map<String, dynamic>))
          .toList();
      return topics;
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: GET /topics - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  @override
  Future<List<Question>> getTopicQuestions(int topicId) async {
    try {
      developer.log(
        '🌐 API CALL: GET /topics/$topicId/questions',
        name: 'ApiNetworkRepository',
      );
      final response = await _dio.get('/topics/$topicId/questions');
      developer.log(
        '✅ API SUCCESS: GET /topics/$topicId/questions - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      final questions = (data['questions'] as List<dynamic>)
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList();
      return questions;
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: GET /topics/$topicId/questions - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  // ========== Session API ==========

  @override
  Future<Session> startSession(int topicId) async {
    try {
      developer.log(
        '🌐 API CALL: POST /session - topic_id: $topicId',
        name: 'ApiNetworkRepository',
      );
      final response = await _dio.post(
        '/sessions',
        data: {'topic_id': topicId},
      );
      developer.log(
        '✅ API SUCCESS: POST /session - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      return Session.fromJson(data['session'] as Map<String, dynamic>);
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: POST /session - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  @override
  Future<String> attachAnswerToSession(
    String sessionId,
    int questionId,
    String audioFilePath,
  ) async {
    try {
      developer.log(
        '🌐 API CALL: POST /sessions/$sessionId/answer - questionID: $questionId, audio: $audioFilePath',
        name: 'ApiNetworkRepository',
      );
      
      // For web, we always need to use fromBytes since fromFile doesn't work
      // Fetch the file as bytes
      List<int> audioBytes;
      
      try {
        if (audioFilePath.startsWith('blob:')) {
          // For blob URLs, use dart:html to read the blob
          audioBytes = await _readBlobAsBytes(audioFilePath);
        } else if (audioFilePath.startsWith('http://') || audioFilePath.startsWith('https://')) {
          // For absolute HTTP URLs, create a new Dio instance without baseUrl
          final tempDio = Dio(BaseOptions(
            responseType: ResponseType.bytes,
          ));
          final response = await tempDio.get(audioFilePath);
          audioBytes = response.data as List<int>;
        } else {
          // For relative paths, try to fetch with baseUrl
          final response = await _dio.get(
            audioFilePath,
            options: Options(responseType: ResponseType.bytes),
          );
          audioBytes = response.data as List<int>;
        }
        
        developer.log(
          '✅ ApiNetworkRepository: Fetched ${audioBytes.length} bytes from audio file',
          name: 'ApiNetworkRepository',
        );
      } catch (e) {
        developer.log(
          '❌ ApiNetworkRepository: Failed to fetch audio file from $audioFilePath - ${e.toString()}',
          name: 'ApiNetworkRepository',
          error: e,
        );
        rethrow;
      }
      
      final audioFile = MultipartFile.fromBytes(
        audioBytes,
        filename: 'recording.m4a',
      );
      
      final formData = FormData.fromMap({
        'questionID': questionId,
        'answer': audioFile,
      });

      final response = await _dio.post(
        '/sessions/$sessionId/answer',
        data: formData,
      );
      developer.log(
        '✅ API SUCCESS: POST /sessions/$sessionId/answer - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      
      // Handle response - according to Swagger, data can be null or a string
      final responseData = response.data;
      if (responseData is Map<String, dynamic>) {
        final dataValue = responseData['data'];
        if (dataValue == null) {
          // Return success message when data is null
          return 'Answer attached successfully';
        }
        return dataValue.toString();
      }
      return 'Answer attached successfully';
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: POST /sessions/$sessionId/answer - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  /// Read blob URL as bytes using dart:html
  Future<List<int>> _readBlobAsBytes(String blobUrl) async {
    try {
      final response = await html.HttpRequest.request(
        blobUrl,
        method: 'GET',
        responseType: 'arraybuffer',
      );
      final bytes = Uint8List.view(response.response as ByteBuffer);
      developer.log(
        '✅ ApiNetworkRepository: Read ${bytes.length} bytes from blob URL',
        name: 'ApiNetworkRepository',
      );
      return bytes.toList();
    } catch (e) {
      developer.log(
        '❌ ApiNetworkRepository: Failed to read blob URL - ${e.toString()}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      rethrow;
    }
  }

  @override
  Future<SessionCompletionResult> completeSession(String sessionId) async {
    try {
      developer.log(
        '🌐 API CALL: POST /sessions/$sessionId/complete',
        name: 'ApiNetworkRepository',
      );
      final response = await _dio.post('/sessions/$sessionId/complete');
      developer.log(
        '✅ API SUCCESS: POST /sessions/$sessionId/complete - Status: ${response.statusCode}',
        name: 'ApiNetworkRepository',
      );
      final data = _handleResponse<Map<String, dynamic>>(
        response,
        (json) => json as Map<String, dynamic>,
      );
      return SessionCompletionResult.fromJson(data);
    } on DioException catch (e) {
      developer.log(
        '❌ API ERROR: POST /sessions/$sessionId/complete - ${e.message}',
        name: 'ApiNetworkRepository',
        error: e,
      );
      _handleError(e);
      rethrow;
    }
  }

  // ========== Legacy Methods (for backward compatibility) ==========

  @override
  Future<List<WordGroup>> getFlashcardGroups() async {
    final collections = await getWordCollections();
    return collections.map((collection) {
      return WordGroup(
        id: collection.id,
        title: collection.name,
        words: const [], // Will be loaded separately if needed
        totalWords: collection.totalWords, // Use totalWords from API for display
      );
    }).toList();
  }

  @override
  Future<void> addFlashcardGroup(String name) async {
    await createWordCollection(name);
  }

  @override
  Future<void> addWord(String groupId, FlashCard word) async {
    await addWordToCollection(
      groupId,
      word: word.word,
      translation: word.translation,
      example: word.transcription.isNotEmpty ? word.transcription : null,
    );
  }

  @override
  Future<List<FlashCard>> getWordsForGroup(String groupId) async {
    final detail = await getWordCollectionDetail(groupId);
    return detail.userWords.map((userWord) {
      return FlashCard(
        id: userWord.id,
        word: userWord.word,
        transcription: userWord.example ?? '',
        translation: userWord.translation,
      );
    }).toList();
  }

  @override
  Future<void> deleteGroup(String groupId) async {
    await deleteWordCollection(groupId);
  }

  @override
  Future<void> deleteWord(String wordId) async {
    // Note: API doesn't have direct delete word endpoint
    // This would need to be implemented on backend or handled differently
    throw UnimplementedError('Delete word not available in API');
  }

  @override
  Future<List<GrammarTopic>> getGrammarTopics() async {
    // Note: API doesn't have grammar topics endpoint
    // Return empty list or throw based on requirements
    return [];
  }

  @override
  Future<List<Question>> getQuestions(String topicId) async {
    final topicIdInt = int.tryParse(topicId);
    if (topicIdInt == null) {
      throw Exception('Invalid topic ID: $topicId');
    }
    return getTopicQuestions(topicIdInt);
  }

  @override
  Future<List<AudioRecord>> getAudioRecords() async {
    // Note: API doesn't have audio records endpoint
    return [];
  }

  @override
  Future<AssessmentResult> assessRecording(String audioBlob, String topicId) async {
    // Note: This is replaced by session API
    // For backward compatibility, we could start a session and complete it
    throw UnimplementedError(
      'Use startSession, attachAnswerToSession, and completeSession instead',
    );
  }

  @override
  Future<List<AssessmentResult>> getAssessmentHistory() async {
    // Note: API doesn't have assessment history endpoint
    return [];
  }

  @override
  Future<List<Article>> getArticles() async {
    final previews = await getArticlesPreview();
    return previews.map((preview) {
      return Article(
        id: preview.id.toString(),
        title: preview.title,
        readingTime: preview.minutesToRead,
        difficulty: preview.level,
        content: '', // Will be loaded when article is opened
        imageUrl: preview.imageUrl,
      );
    }).toList();
  }

  @override
  Future<Article> getArticle(String id) async {
    final articleId = int.tryParse(id);
    if (articleId == null) {
      throw Exception('Invalid article ID: $id');
    }
    final details = await getArticleDetails(articleId);
    return details.toArticle();
  }

  @override
  Future<ArticleAnalysis> analyzeArticle(String id) async {
    // Note: API doesn't have analyze article endpoint
    // This would need to be implemented on backend
    throw UnimplementedError('Analyze article not available in API');
  }
}

