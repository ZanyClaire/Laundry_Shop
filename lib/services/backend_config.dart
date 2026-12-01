enum BackendMode {
  localPersisted(
    'Local (Offline-First)',
    'Persists all orders, chats, and settings locally on device via SharedPreferences.',
  ),
  restApi(
    'REST API Server',
    'Connects to the included Node.js Tide & Fold REST backend (backend/server.js).',
  ),
  supabase(
    'Supabase (Postgres)',
    'Connects to Supabase Auth & PostgREST using backend/supabase_schema.sql.',
  ),
  firebase(
    'Firebase (Firestore)',
    'Connects to Firebase Auth & Cloud Firestore REST with backend/firestore.rules.',
  );

  const BackendMode(this.label, this.description);
  final String label;
  final String description;

  static BackendMode fromKey(String key) {
    switch (key.toLowerCase()) {
      case 'rest':
      case 'restapi':
        return BackendMode.restApi;
      case 'supabase':
        return BackendMode.supabase;
      case 'firebase':
        return BackendMode.firebase;
      default:
        return BackendMode.localPersisted;
    }
  }
}

/// Compile-time and runtime configuration for backend providers.
class BackendConfig {
  const BackendConfig({
    this.mode = BackendMode.localPersisted,
    this.restBaseUrl = 'http://localhost:45190',
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
    this.firebaseProjectId = '',
    this.firebaseApiKey = '',
  });

  final BackendMode mode;
  final String restBaseUrl;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String firebaseProjectId;
  final String firebaseApiKey;

  factory BackendConfig.fromEnvironment() {
    const modeStr = String.fromEnvironment('BACKEND_MODE', defaultValue: 'local');
    const restUrl = String.fromEnvironment(
      'REST_BASE_URL',
      defaultValue: 'http://localhost:45190',
    );
    const sbUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
    const sbKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
    const fbProj =
        String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: '');
    const fbKey = String.fromEnvironment('FIREBASE_API_KEY', defaultValue: '');

    return BackendConfig(
      mode: BackendMode.fromKey(modeStr),
      restBaseUrl: restUrl,
      supabaseUrl: sbUrl,
      supabaseAnonKey: sbKey,
      firebaseProjectId: fbProj,
      firebaseApiKey: fbKey,
    );
  }

  BackendConfig copyWith({
    BackendMode? mode,
    String? restBaseUrl,
    String? supabaseUrl,
    String? supabaseAnonKey,
    String? firebaseProjectId,
    String? firebaseApiKey,
  }) {
    return BackendConfig(
      mode: mode ?? this.mode,
      restBaseUrl: restBaseUrl ?? this.restBaseUrl,
      supabaseUrl: supabaseUrl ?? this.supabaseUrl,
      supabaseAnonKey: supabaseAnonKey ?? this.supabaseAnonKey,
      firebaseProjectId: firebaseProjectId ?? this.firebaseProjectId,
      firebaseApiKey: firebaseApiKey ?? this.firebaseApiKey,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'restBaseUrl': restBaseUrl,
        'supabaseUrl': supabaseUrl,
        'supabaseAnonKey': supabaseAnonKey,
        'firebaseProjectId': firebaseProjectId,
        'firebaseApiKey': firebaseApiKey,
      };

  factory BackendConfig.fromJson(Map<String, dynamic> json) => BackendConfig(
        mode: BackendMode.fromKey((json['mode'] as String?) ?? 'local'),
        restBaseUrl: (json['restBaseUrl'] as String?) ?? 'http://localhost:45190',
        supabaseUrl: (json['supabaseUrl'] as String?) ?? '',
        supabaseAnonKey: (json['supabaseAnonKey'] as String?) ?? '',
        firebaseProjectId: (json['firebaseProjectId'] as String?) ?? '',
        firebaseApiKey: (json['firebaseApiKey'] as String?) ?? '',
      );
}
