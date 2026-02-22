class LeaveNature {
  final int id;
  final String name;

  LeaveNature({
    required this.id,
    required this.name,
  });

  factory LeaveNature.fromJson(Map<String, dynamic> json) {
    return LeaveNature(
      id: json['id'],
      name: json['name'],
    );
  }
}
