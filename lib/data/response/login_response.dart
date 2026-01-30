


class LoginResponse {
    String? tfaToken; // eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VybmFtZSI6InRlc3Rlc3QiLCJzdWIiOiIxYzFjYTU0ZS0wMTQ3LTRiM2MtYWZhYi1lMjU0YTBhNmNkMjgiLCJyb2xlIjoiICIsImNvZGUiOiIkYXJnb24yaSR2PTE5JG09NDA5Nix0PTMscD0xJGx0OFEwVjVnaU5ENzRvLzI2cDJZV1EkaVB3Yi9VYXQ1MDA4NTIrd2QxWXJQS2pKcXE4b3hEa0x2RU5yYVpDS1NaYyIsImlhdCI6MTU5NTUwNTQ4MCwiZXhwIjoxNTk2MTEwMjgwfQ.RjWfQtY44CJ0SYppt7tcYktd7fx7pUgvEuNW51v2BsM
    String? accessToken; // eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VybmFtZSI6InRlc3Rlc3QiLCJzdWIiOiIxYzFjYTU0ZS0wMTQ3LTRiM2MtYWZhYi1lMjU0YTBhNmNkMjgiLCJyb2xlIjoiICIsImlhdCI6MTU5NTU3NjYwOCwiZXhwIjoxNTk2MTgxNDA4fQ.GqxoVZy26O6IFUj-pEsw1q_SjLKIg4SRSbwQCehpnBE
    String? refreshToken; // eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VybmFtZSI6InRlc3Rlc3QiLCJpYXQiOjE1OTU1NzY2MDgsImV4cCI6MTY1ODY5MTgwOH0.JrqiGI6iwJhPz-Q2P2kFbJ6OSAGWH-fgfdrLQQ9Q29g


    LoginResponse({this.tfaToken, this.accessToken,this.refreshToken });

    factory LoginResponse.fromJson(Map<String, dynamic> json) {
        return LoginResponse(
            tfaToken: json['tfa_token'],
            accessToken: json['access_token'],
            refreshToken: json['refresh_token'],
        );
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> data = new Map<String, dynamic>();
        data['tfa_token'] = this.tfaToken;
        return data;
    }
}