// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverStatus _$DriverStatusFromJson(Map<String, dynamic> json) => DriverStatus(
  verificationStatus: json['verificationStatus'] as String,
  accountStatus: json['accountStatus'] as String,
  dueAmount: toDouble(json['dueAmount']),
);

Map<String, dynamic> _$DriverStatusToJson(DriverStatus instance) =>
    <String, dynamic>{
      'verificationStatus': instance.verificationStatus,
      'accountStatus': instance.accountStatus,
      'dueAmount': instance.dueAmount,
    };
