class SlotModel {
  final String startTime;
  final String endTime;
  final bool isBooked;
  final bool isManuallyBlocked;
  final bool isPast;
  final bool isDisabled;

  SlotModel({
    required this.startTime,
    required this.endTime,
    required this.isBooked,
    required this.isManuallyBlocked,
    required this.isPast,
    required this.isDisabled,
  });

  factory SlotModel.fromJson(Map<String, dynamic> json) {
    return SlotModel(
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      isBooked: json['isBooked'] ?? false,
      isManuallyBlocked: json['isManuallyBlocked'] ?? false,
      isPast: json['isPast'] ?? false,
      isDisabled: json['isDisabled'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startTime': startTime,
      'endTime': endTime,
      'isBooked': isBooked,
      'isManuallyBlocked': isManuallyBlocked,
      'isPast': isPast,
      'isDisabled': isDisabled,
    };
  }
}
