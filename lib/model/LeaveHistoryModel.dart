class LeaveHistoryModel {
  final int id;
  final String leaveType;
  final String leaveNature;
  final String periodFrom;
  final String periodTo;
  final String leaveApplyDate;
  final int status;

  LeaveHistoryModel({
    required this.id,
    required this.leaveType,
    required this.leaveNature,
    required this.periodFrom,
    required this.periodTo,
    required this.leaveApplyDate,
    required this.status,
  });

  factory LeaveHistoryModel.fromJson(Map<String, dynamic> json) {
    return LeaveHistoryModel(
      id: json['id'],
      leaveType: json['leaveType'],
      leaveNature: json['leaveNature'],
      periodFrom: json['periodFrom'],
      periodTo: json['periodTo'],
      leaveApplyDate: json['leaveApplyDate'],
      status: json['status'],
    );
  }
}
