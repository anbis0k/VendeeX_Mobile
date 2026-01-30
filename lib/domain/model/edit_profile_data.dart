class EditProfileData {
  String? firstName;
  String? lastName;
  String? username;
  String? countryCode;
  String? address;
  String? registrationNumber;
  String? name;

  EditProfileData(
      {this.firstName,
      this.lastName,
      this.username,
      this.countryCode,
      this.registrationNumber,
      this.name,
      this.address});

  factory EditProfileData.fromJson(Map<String, dynamic> json) {
    return EditProfileData(
      firstName: json['firstName'],
      lastName: json['lastName'],
      username: json['username'],
      countryCode: json['countryCode'],
      address: json['address'],
      registrationNumber: json['registrationNumber'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['username'] = this.username;
    data['countryCode'] = this.countryCode;
    data['address'] = this.address;
    data['registrationNumber'] = this.registrationNumber;
    data['name'] = this.name;
    return data;
  }
}

class ChangePassword {
  String? code;
  String? password;
  String? newPassword;
  String? token;

  ChangePassword({this.code, this.password, this.newPassword, this.token});

  factory ChangePassword.fromJson(Map<String, dynamic> json) {
    return ChangePassword(
      code: json['code'].toString(),
      password: json['confirmNewPassword'],
      newPassword: json['newPassword'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['confirmNewPassword'] = this.password;
    data['newPassword'] = this.newPassword;
    data['token'] = this.token;
    return data;
  }
}

class ChangeMyPassword {
  String? confirmNewPassword;
  String? newPassword;
  String? oldPassword;

  ChangeMyPassword(
      {this.confirmNewPassword, this.oldPassword, this.newPassword});

  factory ChangeMyPassword.fromJson(Map<String, dynamic> json) {
    return ChangeMyPassword(
        newPassword: json['newPassword'].toString(),
        oldPassword: json['oldPassword'],
        confirmNewPassword: json['confirmNewPassword']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['newPassword'] = this.newPassword;
    data['oldPassword'] = this.oldPassword;
    data['confirmNewPassword'] = this.confirmNewPassword;
    return data;
  }
}

class ChangePhone {
  String? code;
  String? phone;
  String? token;

  ChangePhone({this.code, this.phone, this.token});

  factory ChangePhone.fromJson(Map<String, dynamic> json) {
    return ChangePhone(
      code: json['code'],
      phone: json['phone'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['phone'] = this.phone;
    data['token'] = this.token;
    return data;
  }
}

class ChangeEmail {
  String? code;
  String? email;
  String? token;

  ChangeEmail({this.code, this.email, this.token});

  factory ChangeEmail.fromJson(Map<String, dynamic> json) {
    return ChangeEmail(
      code: json['code'],
      email: json['email'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['email'] = this.email;
    data['token'] = this.token;
    return data;
  }
}

class ChangeInfoContact {
  String? infoEmail;
  String? infoPhone;

  ChangeInfoContact({this.infoEmail, this.infoPhone});

  factory ChangeInfoContact.fromJson(Map<String, dynamic> json) {
    return ChangeInfoContact(
      infoPhone: json['infoPhone'],
      infoEmail: json['infoEmail'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['infoPhone'] = this.infoPhone;
    data['infoEmail'] = this.infoEmail;
    return data;
  }
}
