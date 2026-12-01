import 'dart:convert';
import 'package:http/http.dart' as http;
import 'backend_config.dart';

class BackendSyncResult {
  const BackendSyncResult({
    required this.ok,
    required this.message,
    this.latencyMs,
    this.payload,
  });

  final bool ok;
  final String message;
  final int? latencyMs;
  final Map<String, dynamic>? payload;
}

/// Unified HTTP/REST client that talks to:
/// - Local offline-first mode (no external network required)
/// - Included Node.js REST API (`backend/server.js`)
/// - Supabase PostgREST + GoTrue Auth (`backend/supabase_schema.sql`)
/// - Firebase Auth + Cloud Firestore REST (`backend/firestore.rules`)
class BackendService {
  BackendService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _authToken;

  Future<BackendSyncResult> healthCheck(BackendConfig config) async {
    if (config.mode == BackendMode.localPersisted) {
      return const BackendSyncResult(
        ok: true,
        latencyMs: 1,
        message: 'Local offline-first storage active (SharedPreferences)',
      );
    }

    final sw = Stopwatch()..start();
    try {
      switch (config.mode) {
        case BackendMode.restApi:
          final uri = Uri.parse('${_trimSlash(config.restBaseUrl)}/api/health');
          final res = await _client.get(uri).timeout(const Duration(seconds: 5));
          sw.stop();
          if (res.statusCode >= 200 && res.statusCode < 300) {
            return BackendSyncResult(
              ok: true,
              latencyMs: sw.elapsedMilliseconds,
              message: 'REST API connected (${sw.elapsedMilliseconds}ms)',
            );
          }
          return BackendSyncResult(
            ok: false,
            message: 'REST API responded HTTP ${res.statusCode}',
          );

        case BackendMode.supabase:
          if (config.supabaseUrl.trim().isEmpty ||
              config.supabaseAnonKey.trim().isEmpty) {
            return const BackendSyncResult(
              ok: false,
              message: 'Set SUPABASE_URL and SUPABASE_ANON_KEY to connect',
            );
          }
          final uri = Uri.parse(
            '${_trimSlash(config.supabaseUrl)}/rest/v1/service_rates?select=*&limit=1',
          );
          final res = await _client.get(
            uri,
            headers: {
              'apikey': config.supabaseAnonKey,
              'Authorization': 'Bearer ${config.supabaseAnonKey}',
            },
          ).timeout(const Duration(seconds: 6));
          sw.stop();
          return BackendSyncResult(
            ok: res.statusCode >= 200 && res.statusCode < 300,
            latencyMs: sw.elapsedMilliseconds,
            message: res.statusCode < 300
                ? 'Supabase Postgres connected (${sw.elapsedMilliseconds}ms)'
                : 'Supabase HTTP ${res.statusCode}',
          );

        case BackendMode.firebase:
          if (config.firebaseProjectId.trim().isEmpty) {
            return const BackendSyncResult(
              ok: false,
              message: 'Set FIREBASE_PROJECT_ID and FIREBASE_API_KEY to connect',
            );
          }
          final uri = Uri.parse(
            'https://firestore.googleapis.com/v1/projects/${config.firebaseProjectId}/databases/(default)/documents/service_rates?pageSize=1'
            '${config.firebaseApiKey.isNotEmpty ? '&key=${config.firebaseApiKey}' : ''}',
          );
          final res = await _client.get(uri).timeout(const Duration(seconds: 6));
          sw.stop();
          return BackendSyncResult(
            ok: res.statusCode >= 200 && res.statusCode < 300,
            latencyMs: sw.elapsedMilliseconds,
            message: res.statusCode < 300
                ? 'Cloud Firestore connected (${sw.elapsedMilliseconds}ms)'
                : 'Firestore HTTP ${res.statusCode}',
          );

        case BackendMode.localPersisted:
          return const BackendSyncResult(ok: true, message: 'Local storage');
      }
    } catch (e) {
      return BackendSyncResult(
        ok: false,
        message: 'Could not reach backend: $e',
      );
    }
  }

  Future<BackendSyncResult> signIn({
    required BackendConfig config,
    required String email,
    required String password,
    required String role,
  }) async {
    if (config.mode == BackendMode.localPersisted) {
      return BackendSyncResult(
        ok: true,
        message: 'Signed in locally as $role',
      );
    }
    try {
      if (config.mode == BackendMode.restApi) {
        final res = await _client
            .post(
              Uri.parse('${_trimSlash(config.restBaseUrl)}/api/auth/signin'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'email': email,
                'password': password,
                'role': role,
              }),
            )
            .timeout(const Duration(seconds: 5));
        if (res.statusCode < 300) {
          final body = jsonDecode(res.body) as Map<String, dynamic>;
          _authToken = body['token'] as String?;
          return BackendSyncResult(
            ok: true,
            message: 'Authenticated via REST API',
            payload: body,
          );
        }
      } else if (config.mode == BackendMode.supabase &&
          config.supabaseUrl.isNotEmpty &&
          config.supabaseAnonKey.isNotEmpty) {
        final res = await _client
            .post(
              Uri.parse(
                '${_trimSlash(config.supabaseUrl)}/auth/v1/token?grant_type=password',
              ),
              headers: {
                'Content-Type': 'application/json',
                'apikey': config.supabaseAnonKey,
              },
              body: jsonEncode({'email': email, 'password': password}),
            )
            .timeout(const Duration(seconds: 6));
        if (res.statusCode < 300) {
          final body = jsonDecode(res.body) as Map<String, dynamic>;
          _authToken = body['access_token'] as String?;
          return BackendSyncResult(
            ok: true,
            message: 'Authenticated via Supabase Auth',
            payload: body,
          );
        }
      } else if (config.mode == BackendMode.firebase &&
          config.firebaseApiKey.isNotEmpty) {
        final res = await _client
            .post(
              Uri.parse(
                'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${config.firebaseApiKey}',
              ),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'email': email,
                'password': password,
                'returnSecureToken': true,
              }),
            )
            .timeout(const Duration(seconds: 6));
        if (res.statusCode < 300) {
          final body = jsonDecode(res.body) as Map<String, dynamic>;
          _authToken = body['idToken'] as String?;
          return BackendSyncResult(
            ok: true,
            message: 'Authenticated via Firebase Auth',
            payload: body,
          );
        }
      }
      return const BackendSyncResult(
        ok: true,
        message: 'Fallback to offline-first session',
      );
    } catch (_) {
      return const BackendSyncResult(
        ok: true,
        message: 'Offline fallback session active',
      );
    }
  }

  Future<void> pushSnapshot({
    required BackendConfig config,
    required Map<String, dynamic> snapshot,
  }) async {
    if (config.mode == BackendMode.localPersisted) return;
    try {
      if (config.mode == BackendMode.restApi) {
        await _client
            .put(
              Uri.parse('${_trimSlash(config.restBaseUrl)}/api/state'),
              headers: {
                'Content-Type': 'application/json',
                if (_authToken != null) 'Authorization': 'Bearer $_authToken',
              },
              body: jsonEncode(snapshot),
            )
            .timeout(const Duration(seconds: 4));
      } else if (config.mode == BackendMode.supabase &&
          config.supabaseUrl.isNotEmpty &&
          config.supabaseAnonKey.isNotEmpty) {
        await _client
            .post(
              Uri.parse(
                '${_trimSlash(config.supabaseUrl)}/rest/v1/sync_snapshots',
              ),
              headers: {
                'Content-Type': 'application/json',
                'apikey': config.supabaseAnonKey,
                'Authorization':
                    'Bearer ${_authToken ?? config.supabaseAnonKey}',
                'Prefer': 'resolution=merge-duplicates',
              },
              body: jsonEncode({
                'hub_id': 'downtown-hub',
                'payload': snapshot,
              }),
            )
            .timeout(const Duration(seconds: 4));
      }
    } catch (_) {
      // Non-blocking background sync — local storage remains authoritative offline.
    }
  }

  String _trimSlash(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;

  void dispose() => _client.close();
}
