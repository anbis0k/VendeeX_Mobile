class ErrorsModel {
  String? error; // Not Acceptable
  String? message; // Wrong Code
  int? statusCode; // 406

  ErrorsModel({this.error, this.message, this.statusCode});

  factory ErrorsModel.fromJson(Map<String, dynamic> json) {
    return ErrorsModel(
      error: json['error'],
      message: json['message'],
      statusCode: json['statusCode'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['error'] = this.error;
    data['message'] = this.message;
    data['statusCode'] = this.statusCode;
    return data;
  }
}
