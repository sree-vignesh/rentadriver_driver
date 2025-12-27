import 'package:json_annotation/json_annotation.dart';
import 'package:rentadriver_companion/core/utils/parsers.dart';

part 'ride.g.dart';

@JsonSerializable()
class Ride {
  final String id;
  final String? driverId;
  final String customerId;
  final String customerName;
  @JsonKey(fromJson: toDouble)
  final double amount;
  @JsonKey(fromJson: toDouble)
  final double fare;
  @JsonKey(fromJson: toDouble)
  final double distance;
  final String status;
  final String start;
  final String end;
  final DateTime date;
  final String time;

  Ride({
    required this.id,
    this.driverId,
    required this.customerId,
    this.customerName = 'Guest',
    required this.amount,
    required this.fare,
    required this.distance,
    required this.status,
    required this.start,
    required this.end,
    required this.date,
    required this.time,
  });

  factory Ride.fromJson(Map<String, dynamic> json) => _$RideFromJson(json);
  Map<String, dynamic> toJson() => _$RideToJson(this);

  bool get isOpen => status.toUpperCase() == 'OPEN';
  bool get isAccepted => status.toUpperCase() == 'ACCEPTED';
  bool get isCompleted => status.toUpperCase() == 'COMPLETED';
}
