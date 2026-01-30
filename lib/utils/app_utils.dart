import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_zendesk/flutter_zendesk.dart';
import 'package:path/path.dart' as path;
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';

class AppUtils {
  static bool isFastDoubleClick() {
    var lastClickTime = 0;
    var _time = 800;
    var time = DateTime.now().millisecondsSinceEpoch;
    if (time - lastClickTime < _time) {
      return true;
    }
    lastClickTime = time;
    return false;
  }
}

Future<FormData> formData(String filePath, String fileName) async {
  return FormData.fromMap({
    "image": await MultipartFile.fromFile(filePath, filename: fileName),
  });
}

Future<FormData> formDataCommunityPhoto(
    String filePath, String fileName, String id) async {
  return FormData.fromMap({
    "image": await MultipartFile.fromFile(filePath, filename: fileName),
    "communityId": id
  });
}

Future<FormData> formDataImages(List<dynamic> images, String id) async {
  var formData = FormData();
  images.forEach((item) async {
    String imageName = item.path.split('/').last;
    formData.files.add(MapEntry(
      "images",
      await MultipartFile.fromFileSync(item.path, filename: imageName),
    ));
  });
  formData.fields.add(MapEntry("requestId", id));
  return formData;
}

Future<FormData> formDataOfferImages(List<dynamic> images, String id) async {
  var formData = FormData();
  images.forEach((item) async {
    String imageName = item.path.split('/').last;
    formData.files.add(MapEntry(
      "images",
      await MultipartFile.fromFileSync(item.path, filename: imageName),
    ));
  });
  formData.fields.add(MapEntry("offerId", id));
  return formData;
}

var listingTypeOptions = [
  ListingType(id: 0, name: "Standard"),
  ListingType(id: 1, name: "Featured"),
  ListingType(id: 2, name: "Urgent")
];
var boxDeliveryOptions = [
  OfferBoxItem(id: 0, name: "Wine box",weight: "1",length: "13.2",height: "10.5",width: "39.5",subName: "Up to 1KG"),
  OfferBoxItem(id: 1, name: "Small",weight: "1",length: "31",height: "10",width: "23",subName: "Up to 1KG"),
  OfferBoxItem(id: 2, name: "Medium",weight: "3",length: "35",height: "15",width: "25",subName: "1 - 3KG"),
  OfferBoxItem(id: 3, name: "Large",weight: "5",length: "40",height: "20",width: "35",subName: "3 - 5KG"),
  OfferBoxItem(id: 4, name: "Extra Large",weight: "15",length: "55",height: "25",width: "42",subName: "5 - 15KG"),
  OfferBoxItem(id: 5, name: "2x Extra Large",weight: "20",length: "60",height: "40",width: "40",subName: "Up to 25KG"),
];
var conditionOptions = [
  ConditionType(id: 0, name: "No preferences"),
  ConditionType(id: 1, name: "New"),
  ConditionType(id: 2, name: "Used")
];
var actionTypeOptions = [
  ActionType(id: 0, name: "Buy"),
  ActionType(id: 1, name: "Borrow/Rent"),
  ActionType(id: 2, name: "Seeking Donation")
];

Widget emptyList() {
  return Container(
    padding: EdgeInsets.all(25),
    alignment: Alignment.center,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      children: [
        Flexible(
          child: SvgPicture.asset("assets/placeholderEmpty.svg"),
        ),
        Flexible(
          child: Text("There are no data to display."),
        )
      ],
    ),
  );
}
initPlugin() async {
  Map<String, String> param = {
    "appId": "2cac82785416cd1670e6e486e36839df0c28107358b651f7",
    "clientId": "mobile_sdk_client_e07fbef856f11f8839b2",
    "url": "https://vendeex.zendesk.com",
  };
  try {
    String? result =
    await FlutterZendesk.initiateZendesk(params: Map.from(param));
    if (result != null) {
      print("Platform Result $result");
    }
  } on PlatformException {
    print('Failed to initiate zendesk.');
  }
}
launchURL(String url) async {
  if (await canLaunch(url)) {
    await launch(url);
  } else {
    throw 'Could not launch $url';
  }
}

