import 'package:vendeex_mobile_app/domain/model/deals.dart';

class NewDealsResponse {
  List<Deals>? dataList;
  int? totalItems;

  NewDealsResponse({this.dataList, this.totalItems});

  factory NewDealsResponse.fromJson(Map<String, dynamic> json) {
    return NewDealsResponse(
      dataList: json['data'] != null ? (json['data'] as List).map((i) => Deals.fromJson(i)).toList() : [],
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