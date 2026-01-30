
class ActivationCodeResponse {
  Data? data;
ActivationCodeResponse({this.data});

factory ActivationCodeResponse.fromJson(Map<String, dynamic> json) {
return ActivationCodeResponse(data: json["data"] != null ? Data.fromJson(json["data"]) : null);
}

Map<String, dynamic> toJson() {
  final Map<String, dynamic> data = new Map<String, dynamic>();
  if (this.data != null) {
    data["data"] = this.data!.toJson();
  }
  return data;
}
}
class Data {
  int? isUserRegistered; // 0
  String? token; // fc16f8c3-aa6c-444c-9f9d-f206e240bdeb

  Data({this.isUserRegistered, this.token});

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      isUserRegistered: json['IsUserRegistered'],
      token: json['Token'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['IsUserRegistered'] = this.isUserRegistered;
    data['Token'] = this.token;
    return data;
  }
}