import 'package:json_annotation/json_annotation.dart';

part 'auth_models.g.dart';

/// Request body untuk Firebase Auth REST API (`accounts:signUp` & `accounts:signInWithPassword`).
@JsonSerializable()
class FirebaseAuthRequest {
  final String email;
  final String password;
  final bool returnSecureToken;

  const FirebaseAuthRequest({
    required this.email,
    required this.password,
    this.returnSecureToken = true,
  });

  factory FirebaseAuthRequest.fromJson(Map<String, dynamic> json) =>
      _$FirebaseAuthRequestFromJson(json);

  Map<String, dynamic> toJson() => _$FirebaseAuthRequestToJson(this);
}

/// Response dari Firebase Auth REST API setelah register atau login berhasil.
@JsonSerializable()
class FirebaseAuthResponse {
  final String idToken;
  final String email;
  final String refreshToken;
  final String expiresIn;
  final String localId;
  final bool? registered;

  const FirebaseAuthResponse({
    required this.idToken,
    required this.email,
    required this.refreshToken,
    required this.expiresIn,
    required this.localId,
    this.registered,
  });

  factory FirebaseAuthResponse.fromJson(Map<String, dynamic> json) =>
      _$FirebaseAuthResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FirebaseAuthResponseToJson(this);
}

/// Model sesi user yang sedang login.
class AuthUserSession {
  final String uid;
  final String email;
  final String idToken;
  final String refreshToken;

  const AuthUserSession({
    required this.uid,
    required this.email,
    required this.idToken,
    required this.refreshToken,
  });
}
