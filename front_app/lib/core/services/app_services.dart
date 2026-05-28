import '../database/app_database.dart';
import '../network/api_client.dart';
import 'connectivity_notifier.dart';
import '../state/auth_notifier.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/events/data/events_repository.dart';
import '../../features/history/data/history_repository.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/scanner/services/scanner_repository.dart';
import 'api_service.dart';
import 'session_storage.dart';
import 'sync_service.dart';

class AppServices {
  AppServices._();

  static late final AppDatabase db;
  static late final ApiClient apiClient;
  static late final ApiService api;
  static late final AuthRepository authRepository;
  static late final EventsRepository eventsRepository;
  static late final HistoryRepository historyRepository;
  static late final ProfileRepository profileRepository;
  static late final ScannerRepository scannerRepository;
  static late final SessionStorage sessionStorage;
  static late final ConnectivityNotifier connectivity;
  static late final SyncService sync;
  static late final AuthNotifier auth;

  static Future<void> init() async {
    db = AppDatabase();
    apiClient = ApiClient();
    api = ApiService(apiClient);
    authRepository = AuthRepository(apiClient);
    eventsRepository = EventsRepository(apiClient);
    historyRepository = HistoryRepository(apiClient, db);
    profileRepository = ProfileRepository(apiClient);
    scannerRepository = ScannerRepository(db, apiClient);
    sessionStorage = SessionStorage();
    connectivity = ConnectivityNotifier();
    auth = AuthNotifier();
    sync = SyncService(db, scannerRepository, connectivity);
    apiClient.setUnauthorizedHandler(_handleUnauthorized);

    await connectivity.init();
    await _restoreSession();
  }

  static Future<void> _handleUnauthorized() async {
    sync.stop();
    await sessionStorage.clear();
    apiClient.clearToken();
    auth.clear();
  }

  static Future<void> _restoreSession() async {
    StoredSession? session;
    try {
      session = await sessionStorage.read();
    } catch (_) {
      // Web crypto key mismatch or corrupted storage — start fresh.
      await sessionStorage.clear();
      return;
    }
    if (session == null) return;

    if (session.isExpired) {
      await sessionStorage.clear();
      return;
    }

    apiClient.setToken(session.token);
    auth.restoreSession(token: session.token, expiresAt: session.expiresAt);
    sync.start();

    if (connectivity.isOffline) return;

    try {
      final profile = await authRepository.getMe();
      auth.updateProfile(profile);
    } on ApiException catch (e) {
      if (!e.isUnauthorized) return;
      await _handleUnauthorized();
    }
  }
}
