import 'package:json_annotation/json_annotation.dart';
import 'package:rentadriver_companion/core/utils/parsers.dart';

part 'ride.g.dart';

@JsonSerializable()
class Ride {
  final String id;
  final String? driverId;
  final String? customerId;
  @JsonKey(name: 'customerName', defaultValue: 'Guest')
  final String customerName;
  @JsonKey(fromJson: toDouble)
  final double amount;
  @JsonKey(fromJson: toDouble)
  final double fare;
  @JsonKey(fromJson: toDouble)
  final double distance;
  @JsonKey(defaultValue: 'OPEN')
  final String status;
  @JsonKey(defaultValue: '')
  final String start;
  @JsonKey(defaultValue: '')
  final String end;
  @JsonKey(fromJson: toDouble)
  final double? actualCollected;
  @JsonKey(fromJson: toDouble)
  final double? actualDistance;
  @JsonKey(fromJson: toDateTime)
  final DateTime date;
  @JsonKey(defaultValue: '')
  final String time;

  Ride({
    required this.id,
    this.driverId,
    this.customerId,
    this.customerName = 'Guest',
    this.amount = 0.0,
    this.fare = 0.0,
    this.distance = 0.0,
    this.status = 'OPEN',
    this.start = '',
    this.end = '',
    this.actualCollected,
    this.actualDistance,
    DateTime? date,
    this.time = '',
  }) : date = date ?? DateTime.fromMillisecondsSinceEpoch(0);

  factory Ride.fromJson(Map<String, dynamic> json) => _$RideFromJson(json);
  Map<String, dynamic> toJson() => _$RideToJson(this);

  bool get isOpen => status.toUpperCase() == 'OPEN';
  bool get isAccepted => status.toUpperCase() == 'ACCEPTED';
  bool get isStarted => status.toUpperCase() == 'STARTED';
  bool get isCompleted => status.toUpperCase() == 'COMPLETED';
}
