import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:latihan_week8/model/auth_models.dart';

part 'firebase_auth_api.g.dart';

/// Retrofit client untuk Firebase Authentication REST API.
@RestApi(baseUrl: 'https://identitytoolkit.googleapis.com/v1')
abstract class FirebaseAuthApi {
  factory FirebaseAuthApi(Dio dio, {String? baseUrl}) = _FirebaseAuthApi;

  /// Mendaftarkan akun baru menggunakan email & password ke Firebase Auth.
  @POST('/accounts:signUp')
  Future<FirebaseAuthResponse> register(
    @Query('key') String apiKey,
    @Body() FirebaseAuthRequest request,
  );

  /// Login menggunakan email & password ke Firebase Auth.
  @POST('/accounts:signInWithPassword')
  Future<FirebaseAuthResponse> login(
    @Query('key') String apiKey,
    @Body() FirebaseAuthRequest request,
  );
}
