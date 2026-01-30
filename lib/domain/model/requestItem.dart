import 'package:vendeex_mobile_app/domain/model/image_object.dart';

class RequestItem {
  int? actionType;
  String? brand;
  String? categoryId;
  String? communityId;
  int? countOffers;
  String? createdAt;
  String? itemCount;
  String? description;
  String? endTime;
  String? charitableCode;
  String? charitableName;
  String? id;
  List<num>? coordinates;
  List<String>? images;
  bool? isActive;
  bool? isCharitable;
  bool? isExpired;
  num? isNew;
  String? postalcode;
  bool? isOffer;
  int? listingType;
  String? location;
  int? offerCount;
  num? priceMax;
  num? priceMin;
  String? startTime;
  String? subCategoryId;
  String? title;
  String? userId;
  String? placeholder;

  RequestItem(
      {this.actionType,
      this.charitableCode,
      this.charitableName,
      this.brand,
      this.communityId,
      this.categoryId,
      this.countOffers,
      this.createdAt,
      this.description,
      this.endTime,
      this.id,
      this.coordinates,
      this.images,
      this.isActive,
      this.isCharitable,
      this.isExpired,
      this.isNew,
      this.itemCount,
      this.isOffer,
      this.listingType,
      this.location,
      this.offerCount,
      this.priceMax,
      this.postalcode,
      this.priceMin,
      this.startTime,
      this.subCategoryId,
      this.title,
      this.placeholder,
      this.userId});

  factory RequestItem.fromJson(Map<String, dynamic> json) {
    return RequestItem(
      actionType: json['actionType'] != null ? json['actionType'] : 0,
      brand: json['brand'],
      categoryId: json['categoryId'],
      placeholder: json['placeholder'],
      communityId: json['communityId'],
      countOffers: json['countOffers'] != null ? json['countOffers'] : 0,
      createdAt: json['createdAt'],
      description: json['description'],
      endTime: json['endTime'],
      id: json['id'],
      itemCount: json['itemCount']!= null
          ?json['itemCount'].toString():"0",
      coordinates: json['coordinates'] != null
          ? new List<num>.from(json['coordinates'])
          : null,
      images:
          json['images'] != null ? new List<String>.from(json['images']) : null,
      isActive: json['isActive'],
      isCharitable: json['isCharitable'],
      charitableCode: json['charitableCode'],
      charitableName: json['charitableName'],
      isExpired: json['isExpired'],
      isNew: json['isNew'],
      isOffer: json['isOffer'],
      listingType: json['listingType'] != null ? json['listingType'] : 0,
      location: json['location'],
      offerCount: json['offerCount'] != null ? json['offerCount'] : 0,
      priceMax: json['priceMax'] != null
          ? ((json['priceMax'] is num) ? json['priceMax'] : 0)
          : 0,
      priceMin: json['priceMin'] != null
          ? ((json['priceMin'] is num) ? json['priceMin'] : 0)
          : 0,
      startTime: json['startTime'],
      subCategoryId: json['subCategoryId'],
      title: json['title'],
      userId: json['userId'],
      postalcode: json['postcode'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['actionType'] = this.actionType;
    data['brand'] = this.brand;
    data['categoryId'] = this.categoryId;
    data['countOffers'] = this.countOffers;
    data['createdAt'] = this.createdAt;
    data['description'] = this.description;
    data['endTime'] = this.endTime;
    data['id'] = this.id;
    data['isActive'] = this.isActive;
    data['isCharitable'] = this.isCharitable;
    data['charitableCode'] = this.charitableCode;
    data['charitableName'] = this.charitableName;
    data['isExpired'] = this.isExpired;
    data['isNew'] = this.isNew;
    data['itemCount'] = this.itemCount;
    data['isOffer'] = this.isOffer;
    data['listingType'] = this.listingType;
    data['location'] = this.location;
    data['offerCount'] = this.offerCount;
    data['priceMax'] = this.priceMax;
    data['priceMin'] = this.priceMin;
    data['startTime'] = this.startTime;
    data['subCategoryId'] = this.subCategoryId;
    data['communityId'] = this.communityId;
    data['title'] = this.title;
    data['userId'] = this.userId;
    if (this.images != null) {
      data['images'] = this.images;
    }
    data['postcode'] = this.postalcode;
    return data;
  }
}

class CreateRequest {
  int? actionType;
  String? brand;
  String? categoryId;
  String? charitableCode;
  String? charitableName;
  String? communityId;
  String? itemCount = "0";
  List<num>? coordinates;
  String? description;
  String? endTime;
  bool? isCharitable;
  int? isNew;
  int? listingType;
  String? location;
  String? postalcode;
  num? priceMax;
  num? priceMin;
  String? startTime;
  String? subCategoryId;
  String? title;
  double? lat;
  double? lng;
  List<ImageObject>? listImage;

  CreateRequest(
      {this.lat = 0.0,
      this.listImage,
      this.lng = 0.0,
      this.actionType,
      this.brand,
      this.categoryId,
      this.charitableCode,
      this.charitableName,
      this.communityId,
      this.coordinates,
      this.description,
      this.endTime,
      this.itemCount = "0",
      this.isCharitable,
      this.isNew,
      this.listingType,
      this.location,
      this.priceMax,
      this.priceMin,
      this.startTime,
      this.subCategoryId,
      this.postalcode,
      this.title});

  factory CreateRequest.fromJson(Map<String, dynamic> json) {
    return CreateRequest(
      actionType: json['actionType'],
      brand: json['brand'],
      categoryId: json['categoryId'],
      charitableCode: json['charitableCode'],
      charitableName: json['charitableName'],
      communityId: json['communityId'],
      coordinates: json['coordinates'] != null
          ? new List<num>.from(json['coordinates'])
          : null,
      description: json['description'],
      endTime: json['endTime'],
      isCharitable: json['isCharitable'],
      isNew: json['isNew'],
      itemCount: json['itemCount'],
      listingType: json['listingType'],
      location: json['location'],
      priceMax: json['priceMax'],
      priceMin: json['priceMin'],
      startTime: json['startTime'],
      postalcode: json['postcode'],
      subCategoryId: json['subCategoryId'],
      title: json['title'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['actionType'] = this.actionType;
    data['brand'] = this.brand;
    data['categoryId'] = this.categoryId;
    data['charitableCode'] = this.charitableCode;
    data['charitableName'] = this.charitableName;
    data['communityId'] = this.communityId;
    data['description'] = this.description;
    data['endTime'] = this.endTime;
    data['itemCount'] = this.itemCount;
    data['isCharitable'] = this.isCharitable;
    data['isNew'] = this.isNew;
    data['listingType'] = this.listingType;
    data['location'] = this.location;
    data['priceMax'] = this.priceMax;
    data['priceMin'] = this.priceMin;
    data['startTime'] = this.startTime;
    data['subCategoryId'] = this.subCategoryId;
    data['title'] = this.title;
    data['postcode'] = this.postalcode;
    data['coordinates'] = [this.lng, this.lat];
    return data;
  }
}

class EditRequest {
  String? id;
  int? actionType;
  String? brand;
  String? categoryId;
  String? charitableCode;
  String? charitableName;
  String? communityId;
  String? itemCount;
  List<num>? coordinates;
  String? description;
  String? endTime;
  bool? isCharitable;
  num? isNew;
  int? listingType;
  String? location;
  num? priceMax;
  num? priceMin;
  String? startTime;
  String? subCategoryId;
  String? title;
  double? lat;
  double? lng;
  List<ImageObject>? listImage;
  List<String>? images;
  String? postalcode;

  factory EditRequest.fromRequestItem(RequestItem requestItem) {
    return EditRequest(
        id: requestItem.id,
        actionType: requestItem.actionType,
        brand: requestItem.brand,
        categoryId: requestItem.categoryId,
        charitableCode: requestItem.charitableCode,
        charitableName: requestItem.charitableName,
        communityId: requestItem.communityId,
        itemCount: requestItem.itemCount,
        coordinates: requestItem.coordinates != null
            ? new List<num>.from(requestItem.coordinates!)
            : null,
        description: requestItem.description,
        endTime: requestItem.endTime,
        isCharitable: requestItem.isCharitable,
        isNew: requestItem.isNew,
        listingType: requestItem.listingType,
        location: requestItem.location,
        priceMax: requestItem.priceMax,
        priceMin: requestItem.priceMin,
        startTime: requestItem.startTime,
        subCategoryId: requestItem.subCategoryId,
        title: requestItem.title,
        images: requestItem.images,
        postalcode: requestItem.postalcode);
  }

  EditRequest(
      {this.id,
      this.lat = 0.0,
      this.listImage,
      this.lng = 0.0,
      this.actionType,
      this.brand,
      this.itemCount = "0",
      this.categoryId,
      this.charitableCode,
      this.charitableName,
      this.communityId,
      this.coordinates,
      this.description,
      this.endTime,
      this.isCharitable,
      this.isNew,
      this.listingType,
      this.location,
      this.priceMax,
      this.images,
      this.priceMin,
      this.startTime,
      this.subCategoryId,
      this.postalcode,
      this.title});

  factory EditRequest.fromJson(Map<String, dynamic> json) {
    return EditRequest(
      id: json['id'] ?? json['_id'],
      actionType: json['actionType'],
      brand: json['brand'],
      categoryId: json['categoryId'],
      charitableCode: json['charitableCode'],
      charitableName: json['charitableName'],
      communityId: json['communityId'],
      coordinates: json['coordinates'] != null
          ? new List<num>.from(json['coordinates'])
          : null,
      description: json['description'],
      endTime: json['endTime'],
      isCharitable: json['isCharitable'],
      isNew: json['isNew'],
      itemCount: json['itemCount'],
      listingType: json['listingType'],
      location: json['location'],
      priceMax: json['priceMax'],
      priceMin: json['priceMin'],
      startTime: json['startTime'],
      subCategoryId: json['subCategoryId'],
      title: json['title'],
      postalcode: json['postcode'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['actionType'] = this.actionType;
    data['brand'] = this.brand;
    data['categoryId'] = this.categoryId;
    data['charitableCode'] = this.charitableCode;
    data['charitableName'] = this.charitableName;
    data['communityId'] = this.communityId;
    data['description'] = this.description;
    data['endTime'] = this.endTime;
    data['isCharitable'] = this.isCharitable;
    data['isNew'] = this.isNew;
    data['itemCount'] = this.itemCount;
    data['listingType'] = this.listingType;
    data['location'] = this.location;
    data['priceMax'] = this.priceMax;
    data['priceMin'] = this.priceMin;
    data['startTime'] = this.startTime;
    data['subCategoryId'] = this.subCategoryId;
    data['title'] = this.title;
    data['coordinates'] = [this.lng, this.lat];
    data['images'] = this.images;
    data['postcode'] = this.postalcode;
    return data;
  }
}

class ListingType {
  int? id;
  String? name;

  ListingType({this.id, this.name});

  factory ListingType.fromJson(Map<String, dynamic> json) {
    return ListingType(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    return data;
  }
}

class ActionType {
  int? id;
  String? name;

  ActionType({this.id, this.name});

  factory ActionType.fromJson(Map<String, dynamic> json) {
    return ActionType(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    return data;
  }
}

class ConditionType {
  int? id;
  String? name;

  ConditionType({this.id, this.name});

  factory ConditionType.fromJson(Map<String, dynamic> json) {
    return ConditionType(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    return data;
  }
}

class RenewRequest {
  String? id;

  RenewRequest({this.id});

  factory RenewRequest.fromJson(Map<String, dynamic> json) {
    return RenewRequest(
      id: json['id'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    return data;
  }
}

/// search : "test"
/// categories : "5f9be8a7f80f5a07005515e4"
/// orderField : "createdAt"
/// orderDirection : 1
/// page : 1
/// rows : 25

class RequestSearchModel {
  String? _search;
  String? _categories;
  String? _coordinates;
  String? _orderField;
  int? _orderDirection;
  int? _page;
  int? _rows;
  String? _communityId;

  String? get search => _search;

  String? get categories => _categories;

  String? get coordinates => _coordinates;

  String? get orderField => _orderField;

  int? get orderDirection => _orderDirection;

  int? get page => _page;

  int? get rows => _rows;

  String? get communityId => _communityId;

  set search(String? value) {
    _search = value;
  }

  RequestSearchModel(
      {String? search,
      String? categories,
      String? coordinates,
      String? communityId,
      String? orderField = "createdAt",
      int? orderDirection = 1,
      int? page = 1,
      int? rows = 20}) {
    _search = search;
    _categories = categories;
    _coordinates = coordinates;
    _orderField = orderField;
    _orderDirection = orderDirection;
    _communityId = communityId;
    _page = page;
    _rows = rows;
  }

  RequestSearchModel.fromJson(dynamic json) {
    _search = json["search"];
    _categories = json["categories"];
    _coordinates = json["coordinates"];
    _orderField = json["orderField"];
    _orderDirection = json["orderDirection"];
    _page = json["page"];
    _rows = json["rows"];
    _communityId = json["communityId"];
  }

  Map<String, dynamic> toJson() {
    var map = <String, dynamic>{};
    if (_search != null) map["search"] = _search;
    if (_categories != null) map["categories"] = _categories;
    if (_coordinates != null) map["coordinates"] = _coordinates;
    map["orderField"] = _orderField;
    map["orderDirection"] = _orderDirection;
    map["page"] = _page;
    map["rows"] = _rows;
    if (_communityId != null) map["communityId"] = _communityId;
    return map;
  }

  set categories(String? value) {
    _categories = value;
  }

  set communityId(String? value) {
    _communityId = value;
  }

  set coordinates(String? value) {
    _coordinates = value;
  }

  set orderField(String? value) {
    _orderField = value;
  }

  set orderDirection(int? value) {
    _orderDirection = value;
  }

  set page(int? value) {
    _page = value;
  }

  set rows(int? value) {
    _rows = value;
  }
}
