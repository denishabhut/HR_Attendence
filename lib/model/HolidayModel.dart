class HolidayScreenResponse {
  int? id;
  String? leaveCalanderName;
  String? startDate;
  String? endDate;
  String? weekyOff;
  String? createdAt;
  dynamic modifiedAt;
  List<Lcdel>? lcdel;

  HolidayScreenResponse({
    this.id,
    this.leaveCalanderName,
    this.startDate,
    this.endDate,
    this.weekyOff,
    this.createdAt,
    this.modifiedAt,
    this.lcdel,
  });

  factory HolidayScreenResponse.fromJson(Map<String, dynamic> json) {
    return HolidayScreenResponse(
      id: json['id'],
      leaveCalanderName: json['leaveCalanderName'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      weekyOff: json['weekyOff'],
      createdAt: json['createdAt'],
      modifiedAt: json['modifiedAt'],
      lcdel: (json['lcdel'] as List?)
          ?.map((v) => Lcdel.fromJson(v))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'leaveCalanderName': leaveCalanderName,
    'startDate': startDate,
    'endDate': endDate,
    'weekyOff': weekyOff,
    'createdAt': createdAt,
    'modifiedAt': modifiedAt,
    'lcdel': lcdel?.map((v) => v.toJson()).toList(),
  };

  @override
  String toString() {
    return 'HolidayScreenResponse(id: $id, name: $leaveCalanderName, holidays: $lcdel)';
  }
}

class Lcdel {
  int? leaveCalanderId;
  String? holidayName;
  String? holidayDate;
  int? createdBy;
  String? createdAt;
  dynamic modifiedBy;
  dynamic modifiedAt;
  bool? isDeleted;
  dynamic deletedBy;
  dynamic deletedAt;
  int? id;

  Lcdel({
    this.leaveCalanderId,
    this.holidayName,
    this.holidayDate,
    this.createdBy,
    this.createdAt,
    this.modifiedBy,
    this.modifiedAt,
    this.isDeleted,
    this.deletedBy,
    this.deletedAt,
    this.id,
  });

  factory Lcdel.fromJson(Map<String, dynamic> json) {
    return Lcdel(
      leaveCalanderId: json['leaveCalanderId'],
      holidayName: json['holidayName'],
      holidayDate: json['holidayDate'],
      createdBy: json['createdBy'],
      createdAt: json['createdAt'],
      modifiedBy: json['modifiedBy'],
      modifiedAt: json['modifiedAt'],
      isDeleted: json['isDeleted'],
      deletedBy: json['deletedBy'],
      deletedAt: json['deletedAt'],
      id: json['id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'leaveCalanderId': leaveCalanderId,
    'holidayName': holidayName,
    'holidayDate': holidayDate,
    'createdBy': createdBy,
    'createdAt': createdAt,
    'modifiedBy': modifiedBy,
    'modifiedAt': modifiedAt,
    'isDeleted': isDeleted,
    'deletedBy': deletedBy,
    'deletedAt': deletedAt,
    'id': id,
  };

  @override
  String toString() {
    return '{id: $id, name: $holidayName, date: $holidayDate}';
  }
}
