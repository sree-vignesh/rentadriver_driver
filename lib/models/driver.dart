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
  final List<Payment>? payments;
  final List<DrivingLicense>? drivingLicenses;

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
    this.payments,
    this.drivingLicenses,
  });

  factory Driver.fromJson(Map<String, dynamic> json) => _$DriverFromJson(json);
  Map<String, dynamic> toJson() => _$DriverToJson(this);

  bool get isBlocked => accountStatus.toUpperCase() == 'PAYMENT_BLOCKED';
  bool get isVerified => verificationStatus.toUpperCase() == 'VERIFIED';
}

@JsonSerializable()
class Payment {
  final String id;
  @JsonKey(fromJson: toDouble)
  final double due;
  @JsonKey(fromJson: toDouble)
  final double paid;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.due,
    required this.paid,
    required this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentToJson(this);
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
