import 'package:json_annotation/json_annotation.dart';
import 'package:rentadriver_companion/core/utils/parsers.dart';
import 'ride.dart';

part 'driver.g.dart';

@JsonSerializable()
class Driver {
  final String id;
  final String phone;
  final String? name;
  final String? email;
  final String? city;
  final String? language;
  @JsonKey(defaultValue: 'NOT_VERIFIED')
  final String verificationStatus;
  @JsonKey(defaultValue: 'ACTIVE')
  final String accountStatus;
  final List<Ride>? rides;
  @JsonKey(name: 'driverDues')
  final List<DriverDue>? driverDues;
  final List<DrivingLicense>? drivingLicenses;
  @JsonKey(fromJson: toDouble, defaultValue: 0.0)
  final double totalOutstandingDues;

  Driver({
    required this.id,
    required this.phone,
    this.name,
    this.email,
    this.city,
    this.language,
    this.verificationStatus = 'NOT_VERIFIED',
    this.accountStatus = 'ACTIVE',
    this.rides,
    this.driverDues,
    this.drivingLicenses,
    this.totalOutstandingDues = 0.0,
  });

  factory Driver.fromJson(Map<String, dynamic> json) => _$DriverFromJson(json);
  Map<String, dynamic> toJson() => _$DriverToJson(this);

  bool get isBlocked => accountStatus.toUpperCase() == 'PAYMENT_BLOCKED';
  bool get isVerified => verificationStatus.toUpperCase() == 'VERIFIED';

  Ride? get activeRide {
    if (rides == null) return null;
    try {
      return rides!.firstWhere(
        (r) => r.isAccepted || r.isStarted,
      );
    } catch (_) {
      return null;
    }
  }
}

@JsonSerializable()
class DriverDue {
  final String id;
  @JsonKey(fromJson: toDouble)
  final double collectedAmount;
  @JsonKey(fromJson: toDouble)
  final double commissionRate;
  @JsonKey(fromJson: toDouble)
  final double commissionAmount;
  final String status;
  final DateTime createdAt;

  DriverDue({
    required this.id,
    required this.collectedAmount,
    required this.commissionRate,
    required this.commissionAmount,
    required this.status,
    required this.createdAt,
  });

  factory DriverDue.fromJson(Map<String, dynamic> json) => _$DriverDueFromJson(json);
  Map<String, dynamic> toJson() => _$DriverDueToJson(this);
}

@JsonSerializable()
class DrivingLicense {
  final String id;
  final String dlNumber;
  final DateTime dob;
  final String status;

  DrivingLicense({
    required this.id,
    required this.dlNumber,
    required this.dob,
    required this.status,
  });

  factory DrivingLicense.fromJson(Map<String, dynamic> json) => _$DrivingLicenseFromJson(json);
  Map<String, dynamic> toJson() => _$DrivingLicenseToJson(this);
}
