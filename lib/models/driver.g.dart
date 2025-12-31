// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Driver _$DriverFromJson(Map<String, dynamic> json) => Driver(
  id: json['id'] as String,
  phone: json['phone'] as String,
  name: json['name'] as String?,
  email: json['email'] as String?,
  city: json['city'] as String?,
  language: json['language'] as String?,
  verificationStatus: json['verificationStatus'] as String? ?? 'NOT_VERIFIED',
  accountStatus: json['accountStatus'] as String? ?? 'ACTIVE',
  rides: (json['rides'] as List<dynamic>?)
      ?.map((e) => Ride.fromJson(e as Map<String, dynamic>))
      .toList(),
  driverDues: (json['driverDues'] as List<dynamic>?)
      ?.map((e) => DriverDue.fromJson(e as Map<String, dynamic>))
      .toList(),
  drivingLicenses: (json['drivingLicenses'] as List<dynamic>?)
      ?.map((e) => DrivingLicense.fromJson(e as Map<String, dynamic>))
      .toList(),
  totalOutstandingDues: json['totalOutstandingDues'] == null
      ? 0.0
      : toDouble(json['totalOutstandingDues']),
);

Map<String, dynamic> _$DriverToJson(Driver instance) => <String, dynamic>{
  'id': instance.id,
  'phone': instance.phone,
  'name': instance.name,
  'email': instance.email,
  'city': instance.city,
  'language': instance.language,
  'verificationStatus': instance.verificationStatus,
  'accountStatus': instance.accountStatus,
  'rides': instance.rides,
  'driverDues': instance.driverDues,
  'drivingLicenses': instance.drivingLicenses,
  'totalOutstandingDues': instance.totalOutstandingDues,
};

DriverDue _$DriverDueFromJson(Map<String, dynamic> json) => DriverDue(
  id: json['id'] as String,
  collectedAmount: toDouble(json['collectedAmount']),
  commissionRate: toDouble(json['commissionRate']),
  commissionAmount: toDouble(json['commissionAmount']),
  status: json['status'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$DriverDueToJson(DriverDue instance) => <String, dynamic>{
  'id': instance.id,
  'collectedAmount': instance.collectedAmount,
  'commissionRate': instance.commissionRate,
  'commissionAmount': instance.commissionAmount,
  'status': instance.status,
  'createdAt': instance.createdAt.toIso8601String(),
};

DrivingLicense _$DrivingLicenseFromJson(Map<String, dynamic> json) =>
    DrivingLicense(
      id: json['id'] as String,
      dlNumber: json['dlNumber'] as String,
      dob: DateTime.parse(json['dob'] as String),
      status: json['status'] as String,
    );

Map<String, dynamic> _$DrivingLicenseToJson(DrivingLicense instance) =>
    <String, dynamic>{
      'id': instance.id,
      'dlNumber': instance.dlNumber,
      'dob': instance.dob.toIso8601String(),
      'status': instance.status,
    };
