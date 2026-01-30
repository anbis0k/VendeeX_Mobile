class JoinCommunity {
  String? id;

  JoinCommunity({this.id});

  factory JoinCommunity.fromJson(Map<String, dynamic> json) {
    return JoinCommunity(
      id: json['id'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    return data;
  }
}
