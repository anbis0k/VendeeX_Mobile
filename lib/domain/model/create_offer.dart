import 'package:vendeex_mobile_app/domain/model/image_object.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';

class CreateOffer {
  int? actionType;
  String? brand;
  List<double>? coordinates;
  num? cost;
  num? deliveryCost;
  num? deposit;
  String? description;
  String? endTime;
  String? itemCount;
  num? isNew;
  num? isPickup;
  String? location;
  String? requestId;
  num? retailValue;
  String? shippingDate;
  String? startTime;
  String? title;
  String? userId;
  List<ImageObject>? listImage;
  String? postcode;

  CreateOffer(
      {this.actionType,
      this.brand,
      this.coordinates,
      this.cost = 0,
      this.listImage,
      this.deliveryCost = 0,
      this.deposit = 0,
      this.description,
      this.endTime,
      this.itemCount = "0",
      this.isNew = 1,
      this.isPickup = 0,
      this.location,
      this.requestId,
      this.retailValue = 0,
      this.shippingDate,
      this.startTime,
      this.title,
      this.postcode,
      this.userId});

  factory CreateOffer.fromJson(Map<String, dynamic> json) {
    return CreateOffer(
      actionType: json['actionType'],
      brand: json['brand'],
      coordinates: json['coordinates'] != null
          ? new List<double>.from(json['coordinates'])
          : null,
      cost: json['cost'],
      itemCount: json['itemCount'] != null ? json['itemCount'].toString() : "0",
      deliveryCost: json['deliveryCost'],
      deposit: json['deposit'],
      description: json['description'],
      endTime: json['endTime'],
      isNew: json['isNew'],
      isPickup: json['isPickup'],
      location: json['location'],
      requestId: json['requestId'],
      retailValue: json['retailValue'],
      shippingDate: json['shippingDate'],
      startTime: json['startTime'],
      title: json['title'],
      postcode: json['postcode'],
      userId: json['userId'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['actionType'] = this.actionType;
    data['brand'] = this.brand;
    data['cost'] = this.cost;
    data['deliveryCost'] = this.deliveryCost;
    data['deposit'] = this.deposit;
    data['description'] = this.description;
    data['endTime'] = this.endTime;
    data['isNew'] = this.isNew;
    data['itemCount'] = this.itemCount;
    data['isPickup'] = this.isPickup;
    data['location'] = this.location;
    data['requestId'] = this.requestId;
    data['retailValue'] = this.retailValue;
    data['shippingDate'] = this.shippingDate;
    data['startTime'] = this.startTime;
    data['title'] = this.title;
    data['postcode'] = this.postcode;
    data['userId'] = this.userId;
    if (this.coordinates != null) {
      data['coordinates'] = this.coordinates;
    }
    return data;
  }
}

class EditOffer {
  String? id;
  int? actionType;
  String? brand;
  List<double>? coordinates;
  num? cost;
  num? deliveryCost;
  num? deposit;
  String? description;
  String? itemCount;
  String? endTime;
  num? isNew;
  num? isPickup;
  String? location;
  String? requestId;
  num? retailValue;
  String? shippingDate;
  String? startTime;
  String? title;
  String? userId;
  String? postcode;
  List<ImageObject>? listImage;
  List<String>? images;

  EditOffer(
      {this.actionType,
      this.id,
      this.images,
      this.brand,
      this.coordinates,
      this.cost = 0,
      this.listImage,
      this.itemCount = "0",
      this.deliveryCost = 0,
      this.deposit = 0,
      this.description,
      this.endTime,
      this.isNew = 1,
      this.isPickup = 0,
      this.location,
      this.requestId,
      this.retailValue = 0,
      this.shippingDate,
      this.startTime,
      this.title,
      this.postcode,
      this.userId});

  factory EditOffer.fromJson(Map<String, dynamic> json) {
    return EditOffer(
      actionType: json['actionType'],
      brand: json['brand'],
      coordinates: json['coordinates'] != null
          ? new List<double>.from(json['coordinates'])
          : null,
      cost: json['cost'],
      itemCount: json['itemCount'],
      deliveryCost: json['deliveryCost'],
      deposit: json['deposit'],
      description: json['description'],
      endTime: json['endTime'],
      isNew: json['isNew'],
      isPickup: json['isPickup'],
      location: json['location'],
      requestId: json['requestId'],
      retailValue: json['retailValue'],
      shippingDate: json['shippingDate'],
      startTime: json['startTime'],
      title: json['title'],
      postcode: json['postcode'],
      userId: json['userId'],
    );
  }

  factory EditOffer.fromOffer(OfferItem offerItem) {
    return EditOffer(
        actionType: offerItem.actionType,
        brand: offerItem.brand,
        coordinates: offerItem.coordinates != null
            ? new List<double>.from(offerItem.coordinates!)
            : null,
        cost: offerItem.cost,
        deliveryCost: offerItem.deliveryCost,
        deposit: offerItem.deposit,
        description: offerItem.description,
        endTime: offerItem.endTime,
        isNew: offerItem.isNew,
        itemCount: offerItem.itemCount,
        isPickup: offerItem.isPickup,
        location: offerItem.location,
        requestId: offerItem.requestId,
        retailValue: offerItem.retailValue,
        shippingDate: offerItem.shippingDate,
        startTime: offerItem.startTime,
        title: offerItem.title,
        userId: offerItem.userId,
        id: offerItem.id,
        postcode: offerItem.postcode,
        images: offerItem.images);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['actionType'] = this.actionType;
    data['id'] = this.id;
    data['images'] = this.images;
    data['brand'] = this.brand;
    data['cost'] = this.cost;
    data['deliveryCost'] = this.deliveryCost;
    data['deposit'] = this.deposit;
    data['description'] = this.description;
    data['endTime'] = this.endTime;
    data['isNew'] = this.isNew;
    data['itemCount'] = this.itemCount;
    data['isPickup'] = this.isPickup;
    data['location'] = this.location;
    data['requestId'] = this.requestId;
    data['retailValue'] = this.retailValue;
    data['shippingDate'] = this.shippingDate;
    data['startTime'] = this.startTime;
    data['title'] = this.title;
    data['userId'] = this.userId;
    data['postcode'] = this.postcode;
    if (this.coordinates != null) {
      data['coordinates'] = this.coordinates;
    }
    return data;
  }
}

class OfferBoxItem {
  int? id;
  String? name;
  String? subName;
  String? width;
  String? height;
  String? length;
  String? weight;
  bool? isSelect = false;
  String? requestId;
  String? postcode;

  OfferBoxItem(
      {this.id,
      this.name,
      this.height,
      this.length,
      this.weight,
      this.width,
      this.isSelect = false,
      this.subName,
      this.postcode,
      this.requestId});

  factory OfferBoxItem.fromJson(Map<String, dynamic> json) {
    return OfferBoxItem(
      id: json['id'],
      name: json['name'],
      width: json['width'],
      height: json['height'],
      length: json['length'],
      weight: json['weight'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['width'] = this.width;
    data['weight'] = this.weight;
    data['length'] = this.length;
    data['height'] = this.height;
    data['postcode'] = this.postcode;
    data['requestId'] = this.requestId;
    return data;
  }
}
