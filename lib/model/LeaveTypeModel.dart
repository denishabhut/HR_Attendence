class LeaveType {
  final int id;
  final String leaveCode;
  final String leaveName;

  LeaveType({
    required this.id,
    required this.leaveCode,
    required this.leaveName,
  });

  factory LeaveType.fromJson(Map<String, dynamic> json) {
    return LeaveType(
      id: json['id'],
      leaveCode: json['leaveCode'],
      leaveName: json['leaveName'],
    );
  }
}
