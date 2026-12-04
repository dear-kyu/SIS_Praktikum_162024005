// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FirebaseAuthRequest _$FirebaseAuthRequestFromJson(Map<String, dynamic> json) =>
    FirebaseAuthRequest(
      email: json['email'] as String,
      password: json['password'] as String,
      returnSecureToken: json['returnSecureToken'] as bool? ?? true,
    );

Map<String, dynamic> _$FirebaseAuthRequestToJson(
  FirebaseAuthRequest instance,
) => <String, dynamic>{
  'email': instance.email,
  'password': instance.password,
  'returnSecureToken': instance.returnSecureToken,
};

FirebaseAuthResponse _$FirebaseAuthResponseFromJson(
  Map<String, dynamic> json,
) => FirebaseAuthResponse(
  idToken: json['idToken'] as String,
  email: json['email'] as String,
  refreshToken: json['refreshToken'] as String,
  expiresIn: json['expiresIn'] as String,
  localId: json['localId'] as String,
  registered: json['registered'] as bool?,
);

Map<String, dynamic> _$FirebaseAuthResponseToJson(
  FirebaseAuthResponse instance,
) => <String, dynamic>{
  'idToken': instance.idToken,
  'email': instance.email,
  'refreshToken': instance.refreshToken,
  'expiresIn': instance.expiresIn,
  'localId': instance.localId,
  'registered': instance.registered,
};
