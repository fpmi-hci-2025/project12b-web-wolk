import '../../domain/repositories/network_repository.dart';
import '../../domain/managers/auth_manager.dart';
import '../../domain/managers/audio_manager.dart';
import '../../domain/managers/recorder_manager.dart';
import '../../data/repositories/mock_network_repository.dart';
import '../../data/repositories/hybrid_network_repository.dart';
import '../../data/managers/mock_auth_manager.dart';
import '../../data/managers/local_audio_manager.dart';
import '../../data/managers/web_recorder_manager.dart';
import '../../presentation/speaking/cubit/speech_cubit.dart';

/// Service Locator for dependency injection
/// Provides singleton instances of repositories and managers
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();

  factory ServiceLocator() => _instance;

  ServiceLocator._internal();

  late NetworkRepository networkRepository;
  late AuthManager authManager;
  late AudioManager audioManager;
  late RecorderManager recorderManager;

  // Lazy-initialized cubits for routes that need shared state
  SpeechCubit? _speechCubit;

  SpeechCubit get speechCubit {
    if (_speechCubit == null) {
      _speechCubit = SpeechCubit(networkRepository, recorderManager);
    }
    return _speechCubit!;
  }

  bool _isInitialized = false;

  /// Initialize all services
  /// Call this once at app startup
  /// [useApi] - if true, uses hybrid repository (API for available methods, mock for others),
  ///            if false, uses only mock repository
  void setup({bool useApi = false}) {
    // Dispose old instances if already initialized
    if (_isInitialized) {
      dispose();
    }

    // Initialize with hybrid (API + Mock) or mock-only implementations
    networkRepository = useApi
        ? HybridNetworkRepository()
        : MockNetworkRepository();
    authManager = MockAuthManager();
    audioManager = LocalAudioManager();
    recorderManager = WebRecorderManager();
    _isInitialized = true;
  }

  /// Reset all services (useful for testing)
  void reset() {
    setup();
  }

  /// Dispose all services
  void dispose() {
    if (authManager is MockAuthManager) {
      (authManager as MockAuthManager).dispose();
    }
    audioManager.dispose();
    recorderManager.dispose();

    // Dispose singleton cubit to prevent memory leaks
    if (_isInitialized && _speechCubit != null) {
      _speechCubit!.close();
      _speechCubit = null;
    }
  }
}

/// Global service locator instance
final sl = ServiceLocator();
