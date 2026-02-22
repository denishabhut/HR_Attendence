class HistoryScreenResponse {
  int? employeeId;
  String? attendanceDate;
  String? checkInDateTime;
  String? checkOutDateTime;
  double? checkInLatitude;
  double? checkInLongitude;
  double? checkOutLatitude;
  double? checkOutLongitude;
  bool? isFromOffice;
  bool? isCheckingIn;
  String? image;

  HistoryScreenResponse(
      {this.employeeId,
        this.attendanceDate,
        this.checkInDateTime,
        this.checkOutDateTime,
        this.checkInLatitude,
        this.checkInLongitude,
        this.checkOutLatitude,
        this.checkOutLongitude,
        this.isFromOffice,
        this.isCheckingIn,
        this.image});

  HistoryScreenResponse.fromJson(Map<String, dynamic> json) {
    employeeId = json['employeeId'];
    attendanceDate = json['attendanceDate'];
    checkInDateTime = json['checkInDateTime'];
    checkOutDateTime = json['checkOutDateTime'];
    checkInLatitude = json['checkInLatitude'];
    checkInLongitude = json['checkInLongitude'];
    checkOutLatitude = json['checkOutLatitude'];
    checkOutLongitude = json['checkOutLongitude'];
    isFromOffice = json['isFromOffice'];
    isCheckingIn = json['isCheckingIn'];
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['employeeId'] = this.employeeId;
    data['attendanceDate'] = this.attendanceDate;
    data['checkInDateTime'] = this.checkInDateTime;
    data['checkOutDateTime'] = this.checkOutDateTime;
    data['checkInLatitude'] = this.checkInLatitude;
    data['checkInLongitude'] = this.checkInLongitude;
    data['checkOutLatitude'] = this.checkOutLatitude;
    data['checkOutLongitude'] = this.checkOutLongitude;
    data['isFromOffice'] = this.isFromOffice;
    data['isCheckingIn'] = this.isCheckingIn;
    data['image'] = this.image;
    return data;
  }
}
