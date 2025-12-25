// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverStatus _$DriverStatusFromJson(Map<String, dynamic> json) => DriverStatus(
  verificationStatus: json['verificationStatus'] as String,
  dueAmount: (json['dueAmount'] as num).toDouble(),
);

Map<String, dynamic> _$DriverStatusToJson(DriverStatus instance) =>
    <String, dynamic>{
      'verificationStatus': instance.verificationStatus,
      'dueAmount': instance.dueAmount,
    };
