class RegisterUser {
  String? email;
  String? firstName;
  String? lastName;
  String? password;
  String? passwordConfirmation;
  String? phone;
  String? username;
  String? countryCode;
  String? registrationNumber;
  String? infoEmail;
  String? infoPhone;
  String? name;
  String? postalcode;
  int? type;
  String? address;

  RegisterUser(
      {this.email,
      this.firstName,
      this.lastName,
      this.password,
      this.passwordConfirmation,
      this.phone,
      this.username,
      this.countryCode,
      this.registrationNumber,
      this.infoEmail,
      this.infoPhone,
      this.name,
      this.address,
      this.postalcode,
      this.type});

  factory RegisterUser.fromJson(Map<String, dynamic> json) {
    return RegisterUser(
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      password: json['password'],
      passwordConfirmation: json['password_confirmation'],
      phone: json['phone'],
      username: json['username'],
      countryCode: json['countryCode'],
      registrationNumber: json['registrationNumber'],
      infoEmail: json['infoEmail'],
      infoPhone: json['infoPhone'],
      name: json['name'],
      type: json['type'],
      postalcode: json['postalcode'],
      address: json['address'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['email'] = this.email;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['password'] = this.password;
    data['password_confirmation'] = this.passwordConfirmation;
    data['phone'] = this.phone;
    if (this.username != null) data['username'] = this.username;
    data['countryCode'] = this.countryCode;
    if (this.registrationNumber != null)
      data['registrationNumber'] = this.registrationNumber;
    if (this.infoEmail != null) data['infoEmail'] = this.infoEmail;
    if (this.infoPhone != null) data['infoPhone'] = this.infoPhone;
    if (this.name != null) data['name'] = this.name;
    if (this.address != null) data['address'] = this.address;
    data['type'] = this.type;
    data['postalcode'] = this.postalcode;
    return data;
  }
}
