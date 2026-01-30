
import 'package:vendeex_mobile_app/domain/model/community.dart';

class CommunityListResponse {
    List<Community>? dataList;
    int? totalItems;

    CommunityListResponse({this.dataList, this.totalItems});

    factory CommunityListResponse.fromJson(Map<String, dynamic> json) {
        return CommunityListResponse(
            dataList: json['data'] != null ? (json['data'] as List).map((i) => Community.fromJson(i)).toList() : [],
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
class CommunityListUsers {
    List<UserRequestData>? dataList;
    int? totalItems;

    CommunityListUsers({this.dataList, this.totalItems});

    factory CommunityListUsers.fromJson(Map<String, dynamic> json) {
        return CommunityListUsers(
            dataList: json['data'] != null ? (json['data'] as List).map((i) => UserRequestData.fromJson(i)).toList() : [],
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
class CommunityListMember {
    List<MemberItem>? dataList;
    int? totalItems;

    CommunityListMember({this.dataList, this.totalItems});

    factory CommunityListMember.fromJson(Map<String, dynamic> json) {
        return CommunityListMember(
            dataList: json['data'] != null ? (json['data'] as List).map((i) => MemberItem.fromJson(i)).toList() : [],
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