import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/network_repository.dart';
import '../../../data/models/article.dart';
import 'articles_state.dart';

/// Cubit for managing Articles feature state
class ArticlesCubit extends Cubit<ArticlesState> {
  final NetworkRepository _networkRepository;

  ArticlesCubit(this._networkRepository) : super(const ArticlesInitial());

  /// Load all articles preview from API
  Future<void> loadArticles({int limit = 10, int offset = 0}) async {
    try {
      emit(const ArticlesLoading());
      // Use new API method directly to get articles from Swagger
      final articlesPreview = await _networkRepository.getArticlesPreview(
        limit: limit,
        offset: offset,
      );
      // Convert ArticlePreview to Article for backward compatibility
      final articles = articlesPreview.map((preview) {
        return Article(
          id: preview.id.toString(),
          title: preview.title,
          readingTime: preview.minutesToRead,
          difficulty: preview.level,
          content: '', // Will be loaded when article is opened
          imageUrl: preview.imageUrl,
        );
      }).toList();
      emit(ArticlesLoaded(articles));
    } catch (e) {
      final errorMessage = e.toString();
      // Check for CORS errors and provide helpful message
      if (errorMessage.contains('CORS') || errorMessage.contains('XMLHttpRequest')) {
        emit(ArticlesError(
          'CORS Error: Cannot connect to API server.\n\n'
          'For development, run:\n'
          'Windows: run_dev.bat\n'
          'Linux/Mac: ./run_dev.sh\n\n'
          'Or check server CORS configuration.\n\n'
          'Details: ${e.toString()}',
        ));
      } else {
        emit(ArticlesError('Failed to load articles: ${e.toString()}'));
      }
    }
  }

  /// Legacy method for backward compatibility
  @Deprecated('Use loadArticles() instead')
  Future<void> loadArticlesLegacy() async {
    try {
      emit(const ArticlesLoading());
      final articles = await _networkRepository.getArticles();
      emit(ArticlesLoaded(articles));
    } catch (e) {
      emit(ArticlesError('Failed to load articles: ${e.toString()}'));
    }
  }

  /// Load a single article by ID
  Future<void> loadArticle(String id) async {
    try {
      emit(const ArticleLoading());
      // Try to use new API method first (expects int ID)
      final articleIdInt = int.tryParse(id);
      if (articleIdInt != null) {
        final articleDetails = await _networkRepository.getArticleDetails(articleIdInt);
        final article = articleDetails.toArticle();
        emit(ArticleLoaded(article));
      } else {
        // Fallback to legacy method for string IDs
        final article = await _networkRepository.getArticle(id);
        emit(ArticleLoaded(article));
      }
    } catch (e) {
      emit(ArticlesError('Failed to load article: ${e.toString()}'));
    }
  }

  /// Analyze an article (get vocabulary, grammar points, summary)
  Future<void> analyzeArticle(String id) async {
    try {
      // First load the article
      final article = await _networkRepository.getArticle(id);

      // Show processing state
      emit(ArticleAnalysisProcessing(article));

      // Get the analysis
      final analysis = await _networkRepository.analyzeArticle(id);

      // Emit completed state
      emit(ArticleAnalysisCompleted(
        article: article,
        analysis: analysis,
      ));
    } catch (e) {
      emit(ArticlesError('Failed to analyze article: ${e.toString()}'));
    }
  }

  /// Reset to initial state
  void reset() {
    emit(const ArticlesInitial());
  }
}
