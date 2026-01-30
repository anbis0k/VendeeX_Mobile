/// title : "string"
/// id : "string"
/// description : "string"
/// type : 0
/// email : "dhdfhdh"

class Report {
  String? title;
  String? id;
  String? description;
  int? type;
  String? email;

  Report({this.title, this.id, this.description, this.type, this.email});

  Report.fromJson(dynamic json) {
    title = json["title"];
    id = json["id"];
    description = json["description"];
    type = json["type"];
    email = json["email"];
  }

  Map<String, dynamic> toJson() {
    var map = <String, dynamic>{};
    if (title != null) map["title"] = title;
    if (id != null) map["id"] = id;
    if (description != null) map["description"] = description;
    if (type != null) map["type"] = type;
    if (email != null) map["email"] = email;
    return map;
  }
}
