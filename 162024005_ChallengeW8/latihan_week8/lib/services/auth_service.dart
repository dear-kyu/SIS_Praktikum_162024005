import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:latihan_week8/firebase_options.dart';
import 'package:latihan_week8/model/auth_models.dart';
import 'package:latihan_week8/network/dio_client.dart';
import 'package:latihan_week8/network/firebase_auth_api.dart';
import 'package:latihan_week8/network/firestore_user_api.dart';

class AuthFailure implements Exception {
  final String message;

  const AuthFailure(this.message);

  @override
  String toString() => message;
}

class AuthService {
  AuthService._()
    : _authApi = FirebaseAuthApi(DioClient.createDio()),
      _firestoreApi = FirestoreUserApi(DioClient.createDio());

  static final AuthService instance = AuthService._();

  final FirebaseAuthApi _authApi;
  final FirestoreUserApi _firestoreApi;

  AuthUserSession? _currentUser;

  AuthUserSession? get currentUser => _currentUser;

  String get _apiKey => DefaultFirebaseOptions.currentPlatform.apiKey;

  String get _projectId => DefaultFirebaseOptions.currentPlatform.projectId;

  // Menyambungkan login REST API dengan Firebase Auth SDK.
  Future<void> _signInToFirebaseSDK(String email, String password) async {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // REGISTER
  Future<AuthUserSession> register({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _authApi.register(
        _apiKey,
        FirebaseAuthRequest(email: email.trim(), password: password),
      );

      final session = _toSession(response);

      // Penting: login juga melalui Firebase SDK.
      await _signInToFirebaseSDK(email, password);

      _currentUser = session;

      await _saveUserToFirestore(session);

      return session;
    } on DioException catch (e) {
      throw AuthFailure(_mapDioError(e));
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    } catch (e) {
      throw AuthFailure('Gagal melakukan registrasi: $e');
    }
  }

  // LOGIN
  Future<AuthUserSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _authApi.login(
        _apiKey,
        FirebaseAuthRequest(email: email.trim(), password: password),
      );

      final session = _toSession(response);

      // Penting: membuat FirebaseAuth SDK mengenali user.
      await _signInToFirebaseSDK(email, password);

      _currentUser = session;

      return session;
    } on DioException catch (e) {
      throw AuthFailure(_mapDioError(e));
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    } catch (e) {
      throw AuthFailure('Gagal melakukan login: $e');
    }
  }

  // LOGOUT
  Future<void> logout() async {
    _currentUser = null;

    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      debugPrint('FirebaseAuth signOut warning: $e');
    }
  }

  // Mengubah response REST API menjadi session.
  AuthUserSession _toSession(FirebaseAuthResponse response) {
    return AuthUserSession(
      uid: response.localId,
      email: response.email,
      idToken: response.idToken,
      refreshToken: response.refreshToken,
    );
  }

  // Menyimpan profil user ke Firestore.
  Future<void> _saveUserToFirestore(AuthUserSession session) async {
    try {
      final payload = {
        'fields': {
          'uid': {'stringValue': session.uid},
          'email': {'stringValue': session.email},
          'created_at': {'stringValue': DateTime.now().toIso8601String()},
        },
      };

      await _firestoreApi.saveUserProfile(
        _projectId,
        session.uid,
        'Bearer ${session.idToken}',
        payload,
      );
    } catch (e) {
      debugPrint('Gagal menyimpan profil user ke Firestore: $e');
    }
  }

  // Mengubah error Firebase SDK menjadi pesan yang mudah dipahami.
  String _mapFirebaseAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';

      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';

      case 'email-already-in-use':
        return 'Email sudah terdaftar.';

      case 'weak-password':
        return 'Password terlalu lemah.';

      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';

      case 'network-request-failed':
        return 'Koneksi internet bermasalah.';

      default:
        return 'Firebase Auth Error: ${error.message ?? error.code}';
    }
  }

  // Mengubah error REST API menjadi pesan yang mudah dipahami.
  String _mapDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Koneksi internet bermasalah. Pastikan perangkat terhubung ke internet.';
    }

    final data = error.response?.data;
    String? rawCode;

    if (data is Map<String, dynamic>) {
      final errObj = data['error'];

      if (errObj is Map<String, dynamic>) {
        rawCode = errObj['message']?.toString();
      }
    }

    if (rawCode == null) {
      return 'Terjadi kesalahan jaringan (${error.response?.statusCode ?? 'unknown'}).';
    }

    final code = rawCode.split(':').first.trim();

    switch (code) {
      case 'EMAIL_EXISTS':
        return 'Email sudah terdaftar. Silakan login.';

      case 'INVALID_EMAIL':
        return 'Format email tidak valid.';

      case 'WEAK_PASSWORD':
        return 'Password terlalu lemah.';

      case 'EMAIL_NOT_FOUND':
      case 'INVALID_PASSWORD':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Email atau password salah.';

      case 'USER_DISABLED':
        return 'Akun ini telah dinonaktifkan.';

      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
        return 'Terlalu banyak percobaan.';

      case 'OPERATION_NOT_ALLOWED':
        return 'Login Email/Password belum diaktifkan di Firebase Console.';

      default:
        return 'Error Firebase: $rawCode';
    }
  }
}
