import 'package:json_annotation/json_annotation.dart';
import 'package:rentadriver_companion/core/utils/parsers.dart';

part 'driver_status.g.dart';

/// Response from GET /driver/status
@JsonSerializable()
class DriverStatus {
  final String verificationStatus;
  final String accountStatus;
  @JsonKey(fromJson: toDouble)
  final double dueAmount;

  DriverStatus({
    required this.verificationStatus,
    required this.accountStatus,
    required this.dueAmount,
  });

  factory DriverStatus.fromJson(Map<String, dynamic> json) =>
      _$DriverStatusFromJson(json);

  Map<String, dynamic> toJson() => _$DriverStatusToJson(this);

  /// Check if driver is verified
  bool get isVerified => verificationStatus.toLowerCase() == 'verified';

  /// Check if DL is submitted
  bool get isDLSubmitted => 
      verificationStatus.toLowerCase() == 'dl submitted' || 
      verificationStatus.toUpperCase() == 'DL_SUBMITTED';

  /// Check if not verified
  bool get isNotVerified => 
      verificationStatus.toLowerCase() == 'not verified' || 
      verificationStatus.toUpperCase() == 'NOT_VERIFIED';

  /// Check if rejected
  bool get isRejected => verificationStatus.toLowerCase() == 'rejected';
}
