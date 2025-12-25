import 'package:json_annotation/json_annotation.dart';

part 'auth_models.g.dart';

/// Response from POST /auth/send-otp
@JsonSerializable()
class SendOtpResponse {
  final bool success;
  final String? message;

  SendOtpResponse({
    required this.success,
    this.message,
  });

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) =>
      _$SendOtpResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SendOtpResponseToJson(this);
}

/// Response from POST /auth/verify-otp
@JsonSerializable()
class VerifyOtpResponse {
  final String token;
  final bool isNewUser;

  VerifyOtpResponse({
    required this.token,
    required this.isNewUser,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) =>
      _$VerifyOtpResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VerifyOtpResponseToJson(this);
}

/// Request for POST /driver/profile
@JsonSerializable()
class ProfileRequest {
  final String name;
  final String? email;
  final String city;
  final String? language;

  ProfileRequest({
    required this.name,
    this.email,
    required this.city,
    this.language,
  });

  factory ProfileRequest.fromJson(Map<String, dynamic> json) =>
      _$ProfileRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileRequestToJson(this);
}
