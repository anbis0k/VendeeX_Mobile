class Category {
  String? name;
  String? id;
  String? img;
  List<Children>? children;

  Category({this.name, this.id, this.children,this.img});

  Category.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    id = json['id'];
    img = json['placeholder'];
    if (json['children'] != null) {
      children = [];
      json['children'].forEach((v) {
        children!.add(new Children.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['id'] = this.id;
    data['placeholder'] = this.img;
    if (this.children != null) {
      data['children'] = this.children!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
class CategoryStorage {
  String? name;
  String? id;
  String? img;
  String? idParent;

  CategoryStorage({this.name, this.id, this.idParent,this.img});

  CategoryStorage.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    id = json['id'];
    img = json['placeholder'];
    idParent = json['id_parent'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['id'] = this.id;
    data['placeholder'] = this.img;
    data['id_parent'] = this.idParent;
    return data;
  }
}
class Children {
  String? id;
  String? name;
  String? img;
  Children({this.id, this.name, this.img});

  Children.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    img = json['placeholder'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['placeholder'] = this.img;
    return data;
  }
}