import 'package:vendeex_mobile_app/domain/model/offers.dart';

class CreateOfferResponse {
    String? id;
    String? brand;
    String? charitableCode;
    String? charitableName;
    num? cost;
    String? createdAt;
    num? deliveryCost;
    num? deposit;
    String? description;
    String? endTime;
    List<String>? images;
    bool? isCharitable;
    num? isNew;
    num? isPickup;
    String? postcode;
    String? requestId;
    String? shippingDate;
    String? startTime;
    int? status;
    String? title;
    int? type;
    String? userId;

    CreateOfferResponse({this.id, this.brand, this.charitableCode, this.charitableName, this.cost, this.createdAt, this.deliveryCost, this.deposit, this.description, this.endTime, this.images, this.isCharitable, this.isNew, this.isPickup, this.postcode, this.requestId, this.shippingDate, this.startTime, this.status, this.title, this.type, this.userId});

    factory CreateOfferResponse.fromJson(Map<String, dynamic> json) {
        return CreateOfferResponse(
            id: json['id'],
            brand: json['brand'],
            charitableCode: json['charitableCode'],
            charitableName: json['charitableName'],
            cost: json['cost'],
            createdAt: json['createdAt'],
            deliveryCost: json['deliveryCost'],
            deposit: json['deposit'],
            description: json['description'],
            endTime: json['endTime'],
            images: json['images'] != null ? new List<String>.from(json['images']) : null,
            isCharitable: json['isCharitable'],
            isNew: json['isNew'],
            isPickup: json['isPickup'],
            postcode: json['postcode'],
            requestId: json['requestId'],
            shippingDate: json['shippingDate'],
            startTime: json['startTime'],
            status: json['status'],
            title: json['title'],
            type: json['type'],
            userId: json['userId'],
        );
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> data = new Map<String, dynamic>();
        data['id'] = this.id;
        data['brand'] = this.brand;
        data['charitableCode'] = this.charitableCode;
        data['charitableName'] = this.charitableName;
        data['cost'] = this.cost;
        data['createdAt'] = this.createdAt;
        data['deliveryCost'] = this.deliveryCost;
        data['deposit'] = this.deposit;
        data['description'] = this.description;
        data['endTime'] = this.endTime;
        data['isCharitable'] = this.isCharitable;
        data['isNew'] = this.isNew;
        data['isPickup'] = this.isPickup;
        data['postcode'] = this.postcode;
        data['requestId'] = this.requestId;
        data['shippingDate'] = this.shippingDate;
        data['startTime'] = this.startTime;
        data['status'] = this.status;
        data['title'] = this.title;
        data['type'] = this.type;
        data['userId'] = this.userId;
        if (this.images != null) {
            data['images'] = this.images;
        }
        return data;
    }
}
class OffersResponse {
    List<OfferItem>? dataList;
    int? totalItems;

    OffersResponse({this.dataList, this.totalItems});

    factory OffersResponse.fromJson(Map<String, dynamic> json) {
        return OffersResponse(
            dataList: json['data'] != null ? (json['data'] as List).map((i) => OfferItem.fromJson(i)).toList() : [],
            totalItems: json['totalItems'],
        );
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> data = new Map<String, dynamic>();
        data['totalItems'] = this.totalItems;
        if (this.dataList != null) {
            data['data'] = this.dataList!.map((v) => v.toJson()).toList();
        }
        return data;
    }
}