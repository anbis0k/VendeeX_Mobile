import 'package:vendeex_mobile_app/domain/model/requestItem.dart';

class PublicRequestResponse {
  List<RequestItem>? dataList;
  int? totalItems;

  PublicRequestResponse({this.dataList, this.totalItems});

  factory PublicRequestResponse.fromJson(Map<String, dynamic> json) {
    return PublicRequestResponse(
      dataList: json['data'] != null ? (json['data'] as List).map((i) => RequestItem.fromJson(i)).toList() : [],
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