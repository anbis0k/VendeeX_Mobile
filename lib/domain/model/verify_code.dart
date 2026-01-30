class VerifyCode {
  String? code; // 2134
  String?
      token; // 2OCwiZXhwIjoxNTk2MTgwMTY4fQ.oX-Yvm5ukC5YasyC5jr3jD1kFwha-cwLz_AjVY027zY

  VerifyCode({this.code, this.token});

  factory VerifyCode.fromJson(Map<String, dynamic> json) {
    return VerifyCode(
      code: json['code'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['token'] = this.token;
    return data;
  }
}
