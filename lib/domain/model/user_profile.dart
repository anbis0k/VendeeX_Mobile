class UserProfile {
  String? id; // 1c1ca54e-0147-4b3c-afab-e254a0a6cd28
  String? email; // iskytest@gmail.com
  String? firstName; // Tester
  bool? isActive; // true
  bool? isEmailVerified; // true
  bool? isPhoneVerified; // false
  bool? isVendor; // false
  bool? isAvatar;
  String? lastName; // Testerov
  String? phone; // +380682221100
  int? role;
  int? type;
  String? img;
  String? username; // testest
  String? countryCode;
  String? country;
  num? countDeal;
  num? nps;
  String? registrationNumber;
  String? name;
  String? infoEmail;
  String? address;
  String? postalcode;
  String? infoPhone;
  String? dob;
  String? personalId;
  String? stripeAccountId;

  UserProfile(
      {this.id,
      this.dob,
      this.nps,
      this.countDeal,
      this.country,
      this.email,
      this.firstName,
      this.isActive,
      this.isEmailVerified,
      this.isPhoneVerified,
      this.isVendor,
      this.lastName,
      this.phone,
      this.role,
      this.img,
      this.username,
      this.countryCode,
      this.infoEmail,
      this.name,
      this.registrationNumber,
      this.type,
      this.address,
      this.postalcode,
      this.infoPhone,
      this.isAvatar,
      this.personalId,
      this.stripeAccountId});

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['_id'],
      email: json['email'],
      nps: json['nps'],
      countDeal: json['countDeal'],
      country: json['country'],
      firstName: json['firstName'],
      isActive: json['isActive'],
      isEmailVerified: json['isEmailVerified'],
      isPhoneVerified: json['isPhoneVerified'],
      isVendor: json['isVendor'],
      lastName: json['lastName'],
      phone: json['phone'],
      role: json['role'],
      img: json['img'] ?? "",
      isAvatar: json['isAvatar'] ?? false,
      username: json['username'],
      countryCode: json['countryCode'] ?? 'AU',
      type: json['type'],
      infoEmail: json['infoEmail'],
      name: json['name'],
      infoPhone: json['infoPhone'] != null
          ? ((json['infoPhone'] is String)
              ? json['infoPhone']
              : InfoPhone.fromJson(json['infoPhone']).e164Number)
          : "",
      address: json['address'],
      postalcode: json['postalcode'],
      registrationNumber: json['registrationNumber'],
      dob: json['dob'] != null ? json['dob'] : null,
      personalId: json['personalId'] != null ? json['personalId'] : null,
      stripeAccountId:
          json['stripeAccountId'] != null ? json['stripeAccountId'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.id;
    data['email'] = this.email;
    data['countDeal'] = this.countDeal;
    data['nps'] = this.nps;
    data['firstName'] = this.firstName;
    data['isActive'] = this.isActive;
    data['isEmailVerified'] = this.isEmailVerified;
    data['isPhoneVerified'] = this.isPhoneVerified;
    data['isVendor'] = this.isVendor;
    data['lastName'] = this.lastName;
    data['phone'] = this.phone;
    data['role'] = this.role;
    data['img'] = this.img ?? "";
    data['username'] = this.username;
    data['countryCode'] = this.countryCode;
    data['country'] = this.country;
    data['postalcode'] = this.postalcode;
    data['isAvatar'] = this.isAvatar ?? false;
    return data;
  }
}

class InfoPhone {
  String? countryCode;
  String? dialCode;
  String? e164Number;
  String? internationalNumber;
  String? nationalNumber;
  String? number;

  InfoPhone(
      {this.countryCode,
      this.dialCode,
      this.e164Number,
      this.internationalNumber,
      this.nationalNumber,
      this.number});

  factory InfoPhone.fromJson(Map<String, dynamic> json) {
    return InfoPhone(
      countryCode: json['countryCode'],
      dialCode: json['dialCode'],
      e164Number: json['e164Number'],
      internationalNumber: json['internationalNumber'],
      nationalNumber: json['nationalNumber'],
      number: json['number'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['countryCode'] = this.countryCode;
    data['dialCode'] = this.dialCode;
    data['e164Number'] = this.e164Number;
    data['internationalNumber'] = this.internationalNumber;
    data['nationalNumber'] = this.nationalNumber;
    data['number'] = this.number;
    return data;
  }
}

class VendorEditInfo {
  String? dob;
  String? postalcode;
  String? address;

  VendorEditInfo({this.dob, this.address, this.postalcode});

  factory VendorEditInfo.fromJson(Map<String, dynamic> json) {
    return VendorEditInfo(
      address: json['address'],
      dob: json['dob'],
      postalcode: json['postalcode'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['postalcode'] = this.postalcode;
    data['address'] = this.address;
    data['dob'] = this.dob;
    return data;
  }
}
