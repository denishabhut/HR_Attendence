class LoginScreenResponse {
  String? accessToken;
  int? expiry;
  int? userId;
  int? employeeId;
  String? email;
  String? name;
  String? initials;
  bool? isAdmin;
  int? statusCode;

  LoginScreenResponse(
      {this.accessToken,
        this.expiry,
        this.userId,
        this.employeeId,
        this.email,
        this.name,
        this.initials,
        this.isAdmin,
        this.statusCode});

  LoginScreenResponse.fromJson(Map<String, dynamic> json) {
    accessToken = json['accessToken'];
    expiry = json['expiry'];
    userId = json['userId'];
    employeeId = json['employeeId'];
    email = json['email'];
    name = json['name'];
    initials = json['initials'];
    isAdmin = json['isAdmin'];
    statusCode = json['statusCode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['accessToken'] = this.accessToken;
    data['expiry'] = this.expiry;
    data['userId'] = this.userId;
    data['employeeId'] = this.employeeId;
    data['email'] = this.email;
    data['name'] = this.name;
    data['initials'] = this.initials;
    data['isAdmin'] = this.isAdmin;
    data['statusCode'] = this.statusCode;
    return data;
  }
}
