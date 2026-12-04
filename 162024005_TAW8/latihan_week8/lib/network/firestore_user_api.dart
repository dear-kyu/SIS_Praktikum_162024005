import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'firestore_user_api.g.dart';

/// Retrofit client untuk menyimpan/mengambil data profil user di Cloud Firestore REST API.
@RestApi(baseUrl: 'https://firestore.googleapis.com/v1')
abstract class FirestoreUserApi {
  factory FirestoreUserApi(Dio dio, {String? baseUrl}) = _FirestoreUserApi;

  /// Menyimpan atau memperbarui dokumen user pada koleksi `user/{uid}`.
  @PATCH('/projects/{projectId}/databases/(default)/documents/user/{uid}')
  Future<dynamic> saveUserProfile(
    @Path('projectId') String projectId,
    @Path('uid') String uid,
    @Header('Authorization') String bearerToken,
    @Body() Map<String, dynamic> body,
  );

  /// Mengambil dokumen user dari koleksi `user/{uid}`.
  @GET('/projects/{projectId}/databases/(default)/documents/user/{uid}')
  Future<dynamic> getUserProfile(
    @Path('projectId') String projectId,
    @Path('uid') String uid,
    @Header('Authorization') String bearerToken,
  );
}
