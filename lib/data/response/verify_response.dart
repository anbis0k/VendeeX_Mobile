
class VerifyResponse {
    String? accessToken; // eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VybmFtZSI6InRlc3Rlc3QiLCJzdWIiOiIxYzFjYTU0ZS0wMTQ3LTRiM2MtYWZhYi1lMjU0YTBhNmNkMjgiLCJyb2xlIjoiICIsImlhdCI6MTU5NTU3NjYwOCwiZXhwIjoxNTk2MTgxNDA4fQ.GqxoVZy26O6IFUj-pEsw1q_SjLKIg4SRSbwQCehpnBE
    String? refreshToken; // eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VybmFtZSI6InRlc3Rlc3QiLCJpYXQiOjE1OTU1NzY2MDgsImV4cCI6MTY1ODY5MTgwOH0.JrqiGI6iwJhPz-Q2P2kFbJ6OSAGWH-fgfdrLQQ9Q29g

    VerifyResponse({this.accessToken, this.refreshToken});

    factory VerifyResponse.fromJson(Map<String, dynamic> json) {
        return VerifyResponse(
            accessToken: json['access_token'],
            refreshToken: json['refresh_token'],
        );
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> data = new Map<String, dynamic>();
        data['access_token'] = this.accessToken;
        data['refresh_token'] = this.refreshToken;
        return data;
    }
}