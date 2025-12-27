// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverStatus _$DriverStatusFromJson(Map<String, dynamic> json) => DriverStatus(
  verificationStatus: json['verificationStatus'] as String? ?? 'NOT_VERIFIED',
  accountStatus: json['accountStatus'] as String? ?? 'ACTIVE',
  dueAmount: json['dueAmount'] == null ? 0.0 : toDouble(json['dueAmount']),
);

Map<String, dynamic> _$DriverStatusToJson(DriverStatus instance) =>
    <String, dynamic>{
      'verificationStatus': instance.verificationStatus,
      'accountStatus': instance.accountStatus,
      'dueAmount': instance.dueAmount,
    };
