import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yazich_ok/domain/repositories/network_repository.dart';
import 'package:yazich_ok/domain/managers/recorder_manager.dart';
import 'package:yazich_ok/data/models/speaking_topic.dart';
import 'package:yazich_ok/data/models/session.dart';
import 'package:yazich_ok/data/models/assessment_result.dart';
import 'package:yazich_ok/presentation/speaking/cubit/speech_state.dart';

/// Cubit for managing speaking practice state
class SpeechCubit extends Cubit<SpeechState> {
  final NetworkRepository _networkRepository;
  final RecorderManager _recorderManager;

  StreamSubscription<int>? _durationSubscription;
  SpeakingTopic? _currentTopic;
  Session? _currentSession;
  SessionQuestion? _currentQuestion;
  String? _currentAudioUrl;
  int _currentDuration = 0;

  SpeechCubit(this._networkRepository, this._recorderManager)
      : super(const SpeechInitial());

  /// Load all speaking topics
  Future<void> loadTopics() async {
    try {
      developer.log(
        '🎤 SpeechCubit: Loading speaking topics...',
        name: 'SpeechCubit',
      );
      emit(const SpeechTopicsLoading());
      final topics = await _networkRepository.getSpeakingTopics();
      developer.log(
        '✅ SpeechCubit: Loaded ${topics.length} topics',
        name: 'SpeechCubit',
      );
      emit(SpeechTopicsLoaded(topics));
    } catch (e) {
      developer.log(
        '❌ SpeechCubit: Failed to load topics - ${e.toString()}',
        name: 'SpeechCubit',
        error: e,
      );
      emit(SpeechError('Failed to load topics: ${e.toString()}'));
    }
  }

  /// Select a topic and start a session
  Future<void> selectTopic(SpeakingTopic topic) async {
    try {
      _currentTopic = topic;
      
      // Convert topic ID to int for API
      final topicId = int.tryParse(topic.id);
      if (topicId == null) {
        emit(SpeechError('Invalid topic ID: ${topic.id}'));
        return;
      }

      developer.log(
        '🎤 SpeechCubit: Starting session for topic ${topic.id}',
        name: 'SpeechCubit',
      );

      // Start session using /session endpoint
      _currentSession = await _networkRepository.startSession(topicId);
      
      // Get first question from session
      if (_currentSession!.topic.questions.isNotEmpty) {
        _currentQuestion = _currentSession!.topic.questions.first;
        developer.log(
          '✅ SpeechCubit: Session started, question: ${_currentQuestion!.text}',
          name: 'SpeechCubit',
        );
      } else {
        developer.log(
          '⚠️ SpeechCubit: Session started but no questions available',
          name: 'SpeechCubit',
        );
      }

      emit(SpeechRecordingIdle(topic));
    } catch (e) {
      developer.log(
        '❌ SpeechCubit: Failed to start session - ${e.toString()}',
        name: 'SpeechCubit',
        error: e,
      );
      emit(SpeechError('Failed to start session: ${e.toString()}'));
    }
  }

  /// Start recording
  Future<void> startRecording() async {
    if (_currentTopic == null) return;

    try {
      await _recorderManager.startRecording();
      _currentDuration = 0;

      // Listen to recording duration stream
      _durationSubscription =
          _recorderManager.recordingDurationStream.listen((duration) {
        _currentDuration = duration;
        emit(SpeechRecording(_currentTopic!, duration));

        // Auto-stop when reaching time limit (only if timeLimit is set and > 0)
        final timeLimit = _currentTopic!.timeLimit;
        if (timeLimit != null && timeLimit > 0 && duration >= timeLimit) {
          developer.log(
            '⏹️ SpeechCubit: Auto-stopping recording - reached time limit of ${timeLimit}s',
            name: 'SpeechCubit',
          );
          stopRecording();
        }
      });

      emit(SpeechRecording(_currentTopic!, 0));
    } catch (e) {
      emit(SpeechError('Failed to start recording: ${e.toString()}'));
    }
  }

  /// Stop recording
  Future<void> stopRecording() async {
    if (_currentTopic == null) return;

    try {
      await _durationSubscription?.cancel();
      _durationSubscription = null;

      final audioUrl = await _recorderManager.stopRecording();
      _currentAudioUrl = audioUrl;

      emit(SpeechRecordingStopped(
        _currentTopic!,
        audioUrl,
        _currentDuration,
      ));
    } catch (e) {
      emit(SpeechError('Failed to stop recording: ${e.toString()}'));
    }
  }

  /// Cancel recording and return to idle
  Future<void> cancelRecording() async {
    if (_currentTopic == null) return;

    try {
      await _durationSubscription?.cancel();
      _durationSubscription = null;
      await _recorderManager.cancelRecording();
      emit(SpeechRecordingIdle(_currentTopic!));
    } catch (e) {
      emit(SpeechError('Failed to cancel recording: ${e.toString()}'));
    }
  }

  /// Re-record (reset to idle state)
  Future<void> reRecord() async {
    if (_currentTopic == null) return;
    _currentAudioUrl = null;
    _currentDuration = 0;
    emit(SpeechRecordingIdle(_currentTopic!));
  }

  /// Submit recording for assessment using /session endpoints
  Future<void> submitRecording() async {
    if (_currentTopic == null || 
        _currentSession == null || 
        _currentQuestion == null || 
        _currentAudioUrl == null) {
      developer.log(
        '⚠️ SpeechCubit: Cannot submit - missing required data',
        name: 'SpeechCubit',
      );
      return;
    }

    try {
      emit(SpeechAssessmentProcessing(_currentTopic!));

      developer.log(
        '📤 SpeechCubit: Submitting recording to session ${_currentSession!.id}, question ${_currentQuestion!.id}',
        name: 'SpeechCubit',
      );

      // Attach answer to session using /session/{sessionID}/answer
      await _networkRepository.attachAnswerToSession(
        _currentSession!.id,
        _currentQuestion!.id,
        _currentAudioUrl!,
      );

      developer.log(
        '✅ SpeechCubit: Answer attached, completing session...',
        name: 'SpeechCubit',
      );

      // Complete session using /session/{sessionID}/complete
      final completionResult = await _networkRepository.completeSession(
        _currentSession!.id,
      );

      developer.log(
        '✅ SpeechCubit: Session completed, overall level: ${completionResult.overallLevel}',
        name: 'SpeechCubit',
      );

      // Convert SessionCompletionResult to AssessmentResult for compatibility
      final overallScore = _calculateScore(completionResult);
      final result = AssessmentResult(
        id: _currentSession!.id,
        topicId: _currentTopic!.id,
        overallScore: overallScore,
        pronunciationScore: overallScore, // Use overall score as approximation
        fluencyScore: overallScore,
        accuracyScore: overallScore,
        feedback: completionResult.overallFeedback,
        timestamp: DateTime.now(),
      );

      emit(SpeechAssessmentCompleted(_currentTopic!, result));
    } catch (e) {
      developer.log(
        '❌ SpeechCubit: Failed to submit recording - ${e.toString()}',
        name: 'SpeechCubit',
        error: e,
      );
      emit(SpeechError('Failed to assess recording: ${e.toString()}'));
    }
  }

  /// Calculate score from completion result (simple heuristic)
  int _calculateScore(SessionCompletionResult result) {
    // Simple scoring based on level
    switch (result.overallLevel.toLowerCase()) {
      case 'advanced':
        return 90;
      case 'intermediate':
        return 70;
      case 'beginner':
        return 50;
      default:
        return 60;
    }
  }

  /// Load assessment results history
  Future<void> loadResultsHistory() async {
    try {
      emit(const SpeechResultsLoading());
      final results = await _networkRepository.getAssessmentHistory();
      final topics = await _networkRepository.getSpeakingTopics();

      // Create a map of topic IDs to topics for easy lookup
      final topicMap = {for (var topic in topics) topic.id: topic};

      emit(SpeechResultsLoaded(results, topicMap));
    } catch (e) {
      emit(SpeechError('Failed to load results: ${e.toString()}'));
    }
  }

  /// Reset to topics list
  void backToTopics() {
    _currentTopic = null;
    _currentSession = null;
    _currentQuestion = null;
    _currentAudioUrl = null;
    _currentDuration = 0;
    loadTopics();
  }

  @override
  Future<void> close() async {
    try {
      await _durationSubscription?.cancel();
    } catch (e) {
      // Ignore errors during cleanup
    }
    return super.close();
  }
}
