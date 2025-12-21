import 'dart:developer' as developer;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yazich_ok/data/models/flash_card.dart';
import 'package:yazich_ok/domain/repositories/network_repository.dart';
import 'package:yazich_ok/presentation/flashcards/cubit/flashcards_state.dart';

/// Cubit for managing FlashCards feature state
class FlashCardsCubit extends Cubit<FlashCardsState> {
  final NetworkRepository _networkRepository;

  FlashCardsCubit(this._networkRepository) : super(const FlashCardsInitial());

  /// Load all word groups (collections) from API
  Future<void> loadGroups() async {
    try {
      emit(const FlashCardsLoading());
      developer.log(
        '📚 FlashCardsCubit: Loading word groups (collections)',
        name: 'FlashCardsCubit',
      );
      // Use API method directly - getWordCollections() is called via getFlashcardGroups()
      final groups = await _networkRepository.getFlashcardGroups();
      developer.log(
        '✅ FlashCardsCubit: Loaded ${groups.length} groups',
        name: 'FlashCardsCubit',
      );
      emit(FlashCardsLoaded(groups));
    } catch (e) {
      developer.log(
        '❌ FlashCardsCubit: Failed to load groups - ${e.toString()}',
        name: 'FlashCardsCubit',
        error: e,
      );
      final errorMessage = e.toString();
      // Check for CORS errors
      if (errorMessage.contains('CORS') || errorMessage.contains('XMLHttpRequest')) {
        emit(FlashCardsError(
          'CORS Error: Cannot connect to API.\n\n'
          'Run: run_dev.bat (Windows) or ./run_dev.sh (Linux/Mac)\n\n'
          'Details: ${e.toString()}',
        ));
      } else {
        emit(FlashCardsError('Failed to load word groups: ${e.toString()}'));
      }
    }
  }

  /// Add a new word group (collection) via API
  Future<void> addGroup(String name, {String? imagePath}) async {
    try {
      emit(const FlashCardsLoading());
      developer.log(
        '📚 FlashCardsCubit: Creating new collection - name: $name',
        name: 'FlashCardsCubit',
      );
      // Use API method directly - createWordCollection() is called via addFlashcardGroup()
      await _networkRepository.addFlashcardGroup(name);
      developer.log(
        '✅ FlashCardsCubit: Collection created successfully',
        name: 'FlashCardsCubit',
      );
      // Reload groups after adding
      await loadGroups();
    } catch (e) {
      developer.log(
        '❌ FlashCardsCubit: Failed to create collection - ${e.toString()}',
        name: 'FlashCardsCubit',
        error: e,
      );
      emit(FlashCardsError('Failed to add group: ${e.toString()}'));
    }
  }

  /// Add a word to a specific group (collection) via API
  Future<void> addWord(String groupId, FlashCard word) async {
    try {
      developer.log(
        '📚 FlashCardsCubit: Adding word to collection - groupId: $groupId, word: ${word.word}',
        name: 'FlashCardsCubit',
      );
      // Use API method directly - addWordToCollection() is called via addWord()
      await _networkRepository.addWord(groupId, word);
      developer.log(
        '✅ FlashCardsCubit: Word added successfully',
        name: 'FlashCardsCubit',
      );
      // Reload groups after adding word (don't emit loading to avoid UI flicker)
      // Load in background without changing state to loading
      final groups = await _networkRepository.getFlashcardGroups();
      developer.log(
        '✅ FlashCardsCubit: Reloaded ${groups.length} groups',
        name: 'FlashCardsCubit',
      );
      emit(FlashCardsLoaded(groups));
    } catch (e) {
      developer.log(
        '❌ FlashCardsCubit: Failed to add word - ${e.toString()}',
        name: 'FlashCardsCubit',
        error: e,
      );
      emit(FlashCardsError('Failed to add word: ${e.toString()}'));
    }
  }

  /// Delete a word group (collection) via API
  Future<void> deleteGroup(String groupId) async {
    try {
      emit(const FlashCardsLoading());
      developer.log(
        '📚 FlashCardsCubit: Deleting collection - groupId: $groupId',
        name: 'FlashCardsCubit',
      );
      // Use API method directly - deleteWordCollection() is called via deleteGroup()
      await _networkRepository.deleteGroup(groupId);
      developer.log(
        '✅ FlashCardsCubit: Collection deleted successfully',
        name: 'FlashCardsCubit',
      );
      // Reload groups after deletion
      await loadGroups();
    } catch (e) {
      developer.log(
        '❌ FlashCardsCubit: Failed to delete collection - ${e.toString()}',
        name: 'FlashCardsCubit',
        error: e,
      );
      emit(FlashCardsError('Failed to delete group: ${e.toString()}'));
    }
  }

  /// Delete a word
  Future<void> deleteWord(String wordId) async {
    try {
      emit(const FlashCardsLoading());
      await _networkRepository.deleteWord(wordId);
      // Reload groups after deletion
      await loadGroups();
    } catch (e) {
      emit(FlashCardsError('Failed to delete word: ${e.toString()}'));
    }
  }

  /// Get words for a specific group (collection) via API
  Future<List<FlashCard>> getWordsForGroup(String groupId) async {
    try {
      developer.log(
        '📚 FlashCardsCubit: Loading words for collection - groupId: $groupId',
        name: 'FlashCardsCubit',
      );
      // Use API method directly - getWordCollectionDetail() is called via getWordsForGroup()
      final words = await _networkRepository.getWordsForGroup(groupId);
      developer.log(
        '✅ FlashCardsCubit: Loaded ${words.length} words',
        name: 'FlashCardsCubit',
      );
      return words;
    } catch (e) {
      developer.log(
        '❌ FlashCardsCubit: Failed to load words - ${e.toString()}',
        name: 'FlashCardsCubit',
        error: e,
      );
      emit(FlashCardsError('Failed to load words: ${e.toString()}'));
      rethrow; // Let caller handle the error
    }
  }

  /// Get words for review in a specific collection via API
  Future<List<FlashCard>> getWordsForReview(String collectionId) async {
    try {
      developer.log(
        '📚 FlashCardsCubit: Loading review words for collection - collectionId: $collectionId',
        name: 'FlashCardsCubit',
      );
      // Use API method directly
      final review = await _networkRepository.getWordCollectionReview(collectionId);
      // Convert ReviewWord to FlashCard
      final words = review.reviewWords.map((reviewWord) {
        return FlashCard(
          id: reviewWord.id,
          word: reviewWord.word,
          transcription: reviewWord.example ?? '',
          translation: reviewWord.translation,
        );
      }).toList();
      developer.log(
        '✅ FlashCardsCubit: Loaded ${words.length} words for review',
        name: 'FlashCardsCubit',
      );
      return words;
    } catch (e) {
      developer.log(
        '❌ FlashCardsCubit: Failed to load review words - ${e.toString()}',
        name: 'FlashCardsCubit',
        error: e,
      );
      emit(FlashCardsError('Failed to load review words: ${e.toString()}'));
      rethrow; // Let caller handle the error
    }
  }
}
