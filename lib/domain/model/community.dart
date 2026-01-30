class Community {
  String? id;
  String? decline;
  String? description;
  bool? isActive;
  bool? isPrivate;
  bool? isOwner;
  String? name;
  String? owner;
  String? photo;
  String? location;
  int? status;
  String? categoryId;
  String? subCategoryId;
  String? subCategoryName;
  String? categoryName;
  bool? isAvailability;
  bool? isJoinPending;
  int? countPrivateJoin;
  int? countUser;

  Community(
      {this.id,
      this.decline,
      this.description,
      this.isActive,
      this.isPrivate,
      this.isOwner,
      this.name,
      this.owner,
      this.photo,
      this.location,
      this.status,
      this.subCategoryId,
      this.categoryId,
      this.categoryName,
      this.subCategoryName,
      this.isAvailability,
      this.isJoinPending,
      this.countPrivateJoin,
      this.countUser});

  factory Community.fromJson(Map<String, dynamic> json) {
    return Community(
      id: json['_id'],
      decline: json['decline'] ?? "",
      description: json['description'],
      isActive: json['isActive'],
      isPrivate: json['isPrivate'],
      name: json['name'],
      countPrivateJoin: json['countPrivateJoin'],
      location: json['location'],
      photo: json['photo'],
      owner: json['owner'],
      countUser: json['countUser'],
      status: json['status'],
      categoryId: json['categoryId'] != null ? json['categoryId'] : "",
      categoryName: json['categoryName'] != null ? json['categoryName'] : "",
      subCategoryId: json['subCategoryId'] != null ? json['subCategoryId'] : "",
      subCategoryName:
          json['subCategoryName'] != null ? json['subCategoryName'] : "",
      isOwner: json['isOwner'] ?? false,
      isAvailability: json['isAvailability'] ?? false,
      isJoinPending: json['isJoinPending'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.id;
    data['decline'] = this.decline ?? "";
    data['description'] = this.description;
    data['isActive'] = this.isActive;
    data['isPrivate'] = this.isPrivate;
    data['name'] = this.name;
    data['owner'] = this.owner;
    data['status'] = this.status;
    data['isOwner'] = this.isOwner ?? false;
    data['isAvailability'] = this.isAvailability ?? false;
    data['isJoinPending'] = this.isJoinPending ?? false;
    return data;
  }
}

class LeaveCommunity {
  String? id;

  LeaveCommunity({this.id});

  factory LeaveCommunity.fromJson(Map<String, dynamic> json) {
    return LeaveCommunity(
      id: json['id'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    return data;
  }
}

class UserRequestData {
  String? id;
  String? country;
  String? firstName;
  String? img;
  num? type;
  String? name;
  String? lastName;
  String? username;

  UserRequestData(
      {this.id,
      this.country,
      this.type,
      this.name,
      this.firstName,
      this.img,
      this.lastName,
      this.username});

  factory UserRequestData.fromJson(Map<String, dynamic> json) {
    return UserRequestData(
      id: json['_id'].toString(),
      country: json['country'].toString(),
      firstName: json['firstName'].toString(),
      img: json['img'].toString(),
      name: json['name'].toString(),
      type: json['type'] != null ? json['type'] : 0,
      lastName: json['lastName'].toString(),
      username: json['username'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.id;
    data['country'] = this.country;
    data['firstName'] = this.firstName;
    data['img'] = this.img;
    data['lastName'] = this.lastName;
    data['username'] = this.username;
    return data;
  }
}

class ApplyDeclineUser {
  String? communityId;
  String? userId;

  ApplyDeclineUser({this.communityId, this.userId});

  factory ApplyDeclineUser.fromJson(Map<String, dynamic> json) {
    return ApplyDeclineUser(
      communityId: json['communityId'],
      userId: json['userId'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['communityId'] = this.communityId;
    data['userId'] = this.userId;
    return data;
  }
}

class CommunityShot {
  String? id; // d1912582-f7cc-41cc-ab4a-14fa478ea3d1
  String? name; // Cars

  CommunityShot({this.id, this.name});

  factory CommunityShot.fromJson(Map<String, dynamic> json) {
    return CommunityShot(
      id: json['_id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.id;
    data['name'] = this.name;
    return data;
  }
}

class CommunitiesCount {
  int? all;
  int? my;

  CommunitiesCount({this.all, this.my});

  factory CommunitiesCount.fromJson(Map<String, dynamic> json) {
    return CommunitiesCount(
      all: json['all'] != null ? json['all'] : 0,
      my: json['my'] != null ? json['my'] : 0,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['all'] = this.all;
    data['my'] = this.my;
    return data;
  }
}

class MemberItem {
  String? id;
  int? countDeal;
  String? country;
  String? countryCode;
  String? firstName;
  bool? iAm;
  String? img;
  bool? isOwner;
  String? lastName;
  num? type;
  String? name;
  num? nps;
  String? username;

  MemberItem(
      {this.id,
      this.name,
      this.type,
      this.countDeal,
      this.country,
      this.countryCode,
      this.firstName,
      this.iAm,
      this.img,
      this.isOwner,
      this.lastName,
      this.nps,
      this.username});

  factory MemberItem.fromJson(Map<String, dynamic> json) {
    return MemberItem(
      id: json['_id'],
      countDeal: json['countDeal'],
      country: json['country'],
      countryCode: json['countryCode'],
      firstName: json['firstName'],
      iAm: json['iAm'],
      img: json['img'],
      isOwner: json['isOwner'],
      lastName: json['lastName'],
      nps: json['nps'],
      name: json['name'] != null ? json['name'] : "",
      type: json['type'] != null ? json['type'] : 0,
      username: json['username'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.id;
    data['countDeal'] = this.countDeal;
    data['country'] = this.country;
    data['countryCode'] = this.countryCode;
    data['firstName'] = this.firstName;
    data['iAm'] = this.iAm;
    data['img'] = this.img;
    data['isOwner'] = this.isOwner;
    data['lastName'] = this.lastName;
    data['nps'] = this.nps;
    data['username'] = this.username;
    return data;
  }
}
