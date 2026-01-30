class OfferItem {
  String? brand;
  String? charitableCode;
  String? charitableName;
  num? cost;
  String? createdAt;
  String? itemCount;
  num? deliveryCost;
  num? deposit;
  String? description;
  String? endTime;
  String? id;
  List<String>? images;
  bool? isCharitable;
  bool? isExpired;
  num? isNew;
  num? isPickup;
  bool? isMine;
  String? location;
  String? requestId;
  String? shippingDate;
  String? startTime;
  int? status;
  String? title;
  num? totalCost;
  int? actionType;
  String? userId;
  num? retailValue;
  String? postcode;
  num? newPrice;
  List<double>? coordinates;
  String? placeholder;

  OfferItem(
      {this.brand,
      this.isMine,
      this.charitableCode,
      this.coordinates,
      this.retailValue,
      this.newPrice,
      this.charitableName,
      this.cost,
      this.createdAt,
      this.deliveryCost,
      this.deposit,
      this.description,
      this.endTime,
      this.id,
      this.itemCount = "0",
      this.images,
      this.isCharitable,
      this.isExpired,
      this.isNew,
      this.isPickup,
      this.location,
      this.requestId,
      this.shippingDate,
      this.placeholder,
      this.startTime,
      this.status,
      this.title,
      this.totalCost,
      this.actionType,
      this.postcode,
      this.userId});

  factory OfferItem.fromJson(Map<String, dynamic> json) {
    return OfferItem(
      brand: json['brand'] != null ? json['brand'] : "",
      charitableCode: json['charitableCode'],
      charitableName: json['charitableName'],
      cost: json['cost'] != null ? json['cost'] : 0,
      createdAt: json['createdAt'],
      deliveryCost: json['deliveryCost'] != null ? json['deliveryCost'] : 0,
      deposit: json['deposit'] != null ? json['deposit'] : 0,
      description: json['description'] != null ? json['description'] : "",
      itemCount: json['itemCount'] != null ? json['itemCount'].toString() : "0",
      endTime: json['endTime'],
      id: json['id'],
      images:
          json['images'] != null ? new List<String>.from(json['images']) : null,
      isCharitable: json['isCharitable'] != null
          ? json['isCharitable'].toString().toLowerCase() == "true"
          : false,
      isExpired: json['isExpired'],
      isNew: json['isNew'] != null ? json['isNew'] : 2,
      isMine: json['isMine'] != null
          ? json['isMine'].toString().toLowerCase() == "true"
          : false,
      isPickup: json['isPickup'] != null ? json['isPickup'] : 0,
      location: json['location'] != null ? json['location'] : "",
      requestId: json['requestId'],
      shippingDate: json['shippingDate'] != null ? json['shippingDate'] : "",
      placeholder: json['placeholder'],
      startTime: json['startTime'],
      status: json['status'] != null ? json['status'] : 0,
      newPrice: json['newPrice'] != null ? json['newPrice'] : 0,
      retailValue: json['retailValue'] != null
          ? ((json['retailValue'] is String) ? 0 : json['retailValue'])
          : 0,
      title: json['title'] != null ? json['title'] : "",
      totalCost: json['totalCost'] != null ? json['totalCost'] : 0,
      actionType: json['actionType'] != null ? json['actionType'] : 0,
      userId: json['userId'],
      postcode: json['postcode'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['brand'] = this.brand;
    data['charitableCode'] = this.charitableCode;
    data['charitableName'] = this.charitableName;
    data['cost'] = this.cost;
    data['createdAt'] = this.createdAt;
    data['deliveryCost'] = this.deliveryCost;
    data['deposit'] = this.deposit;
    data['description'] = this.description;
    data['endTime'] = this.endTime;
    data['id'] = this.id;
    data['isCharitable'] = this.isCharitable;
    data['isExpired'] = this.isExpired;
    data['isNew'] = this.isNew;
    data['itemCount'] = this.itemCount;
    data['isPickup'] = this.isPickup;
    data['location'] = this.location;
    data['requestId'] = this.requestId;
    data['shippingDate'] = this.shippingDate;
    data['startTime'] = this.startTime;
    data['status'] = this.status;
    data['title'] = this.title;
    data['totalCost'] = this.totalCost;
    data['actionType'] = this.actionType;
    data['userId'] = this.userId;
    data['newPrice'] = this.newPrice;
    data['postcode'] = this.postcode;
    data['retailValue'] = this.retailValue;
    if (this.images != null) {
      data['images'] = this.images;
    }
    return data;
  }
}

class ActionOnOffers {
  String? offerId; // string
  num? isPickup;

  ActionOnOffers({this.offerId, this.isPickup = 0});

  factory ActionOnOffers.fromJson(Map<String, dynamic> json) {
    return ActionOnOffers(offerId: json['offerId'], isPickup: json['isPickup']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['offerId'] = this.offerId;
    data['isPickup'] = this.isPickup;
    return data;
  }
}
