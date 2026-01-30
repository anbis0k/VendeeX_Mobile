
class RegisterResponse {
    String? email; // sdgsdg@dfh.com
    String? firstName; // sdgsdg
    bool? isEmailVerified; // false
    bool? isPhoneVerified; // false
    bool? isVendor; // false
    String? lastName; // sdgsdg
    String? phone; // +3554222445545
    int? role;
    String? username; // fertrre

    RegisterResponse({this.email, this.firstName, this.isEmailVerified, this.isPhoneVerified, this.isVendor, this.lastName, this.phone, this.role, this.username});

    factory RegisterResponse.fromJson(Map<String, dynamic> json) {
        return RegisterResponse(
            email: json['email'], 
            firstName: json['firstName']!=null?json['firstName']:"",
            isEmailVerified: json['isEmailVerified'], 
            isPhoneVerified: json['isPhoneVerified'], 
            isVendor: json['isVendor'], 
            lastName: json['lastName']!=null?json['lastName']:"",
            phone: json['phone'], 
            role: json['role'], 
            username: json['username'], 
        );
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> data = new Map<String, dynamic>();
        data['email'] = this.email;
        data['firstName'] = this.firstName;
        data['isEmailVerified'] = this.isEmailVerified;
        data['isPhoneVerified'] = this.isPhoneVerified;
        data['isVendor'] = this.isVendor;
        data['lastName'] = this.lastName;
        data['phone'] = this.phone;
        data['role'] = this.role;
        data['username'] = this.username;
        return data;
    }
}