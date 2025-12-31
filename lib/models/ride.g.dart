// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ride.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Ride _$RideFromJson(Map<String, dynamic> json) => Ride(
  id: json['id'] as String,
  driverId: json['driverId'] as String?,
  customerId: json['customerId'] as String?,
  customerName: json['customerName'] as String? ?? 'Guest',
  amount: json['amount'] == null ? 0.0 : toDouble(json['amount']),
  fare: json['fare'] == null ? 0.0 : toDouble(json['fare']),
  distance: json['distance'] == null ? 0.0 : toDouble(json['distance']),
  status: json['status'] as String? ?? 'OPEN',
  start: json['start'] as String? ?? '',
  end: json['end'] as String? ?? '',
  actualCollected: toDouble(json['actualCollected']),
  actualDistance: toDouble(json['actualDistance']),
  date: toDateTime(json['date']),
  time: json['time'] as String? ?? '',
);

Map<String, dynamic> _$RideToJson(Ride instance) => <String, dynamic>{
  'id': instance.id,
  'driverId': instance.driverId,
  'customerId': instance.customerId,
  'customerName': instance.customerName,
  'amount': instance.amount,
  'fare': instance.fare,
  'distance': instance.distance,
  'status': instance.status,
  'start': instance.start,
  'end': instance.end,
  'actualCollected': instance.actualCollected,
  'actualDistance': instance.actualDistance,
  'date': instance.date.toIso8601String(),
  'time': instance.time,
};
