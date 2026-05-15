class AppointmentModel {
  final String id;
  final String doctorId;
  final String userId;
  final String? doctorName;
  final String? patientName;
  final String? patientPhone;
  final String startTime;
  final String? endTime;
  final String status;
  final String? meetLink;
  final String? receiptPath;
  final double? amount;
  final String? serviceName;
  final String? problemDescription;

  AppointmentModel({
    required this.id,
    required this.doctorId,
    required this.userId,
    this.doctorName,
    this.patientName,
    this.patientPhone,
    required this.startTime,
    this.endTime,
    required this.status,
    this.meetLink,
    this.receiptPath,
    this.amount,
    this.serviceName,
    this.problemDescription,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['_id'] ?? '',
      doctorId: json['doctorId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      doctorName: json['doctorName'] ?? (json['doctorInfo'] != null ? json['doctorInfo']['name'] : null),
      patientName: json['patientName'] ?? (json['patientInfo'] != null ? json['patientInfo']['name'] : null),
      patientPhone: json['patientPhone'] ?? (json['patientInfo'] != null ? json['patientInfo']['phone'] : null),
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'],
      status: json['status'] ?? 'CREATED',
      meetLink: json['meetLink'],
      receiptPath: json['receiptPath'],
      amount: (json['fee'] as num?)?.toDouble() ?? (json['amount'] as num?)?.toDouble(),
      serviceName: json['serviceName'],
      problemDescription: json['problemDescription'] ?? json['problem'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'doctorId': doctorId,
      'userId': userId,
      'doctorName': doctorName,
      'patientName': patientName,
      'patientPhone': patientPhone,
      'startTime': startTime,
      'endTime': endTime,
      'status': status,
      'meetLink': meetLink,
      'receiptPath': receiptPath,
      'amount': amount,
      'serviceName': serviceName,
      'problemDescription': problemDescription,
    };
  }
}
