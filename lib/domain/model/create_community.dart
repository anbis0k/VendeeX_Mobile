class CreateCommunity {
  String? description;
  bool? isPrivate;
  String? name;
  double? lat;
  double? lng;
  String? location;
  String? subCategoryId;
  String? categoryId;

  CreateCommunity(
      {this.description,
      this.categoryId,
      this.subCategoryId,
      this.isPrivate,
      this.name,
      this.lat,
      this.lng,
      this.location});

  factory CreateCommunity.fromJson(Map<String, dynamic> json) {
    return CreateCommunity(
        description: json['description'],
        isPrivate: json['isPrivate'],
        name: json['name'],
        location: json['location'],
        categoryId: json['categoryId'],
        subCategoryId: json['subCategoryId']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['description'] = this.description;
    data['isPrivate'] = this.isPrivate;
    data['name'] = this.name;
    data['location'] = this.location;
    data['categoryId'] = this.categoryId;
    data['subCategoryId'] = this.subCategoryId;
    data['coordinates'] = [this.lng, this.lat];
    return data;
  }
}
