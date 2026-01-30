class ActivationCode {
    String? deviceId;
    String? activationCode;
    String? messageId;
    String? phoneNumber;

    ActivationCode({this.deviceId, this.activationCode='',this.messageId, this.phoneNumber=''});

    factory ActivationCode.fromJson(Map<String, dynamic> json) {
        return ActivationCode(
            deviceId: json['DeviceId'],
            activationCode: json['ActivationCode'],
            messageId: json['MessageId'],
        );
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> data = new Map<String, dynamic>();
        data['DeviceId'] = this.deviceId;
        data['ActivationCode'] = this.activationCode;
        data['MessageId'] = this.messageId;
        return data;
    }
}