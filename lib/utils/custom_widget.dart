import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vendeex_mobile_app/data/response/deal_detail_response.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:intl/intl.dart';

Widget getViewCommunity(Community community) {
  TextStyle titleStyle = TextStyle(
      color: Color(0xff131415),
      fontSize: ScreenUtil().setSp(15),
      fontFamily: 'Nunito',
      fontWeight: FontWeight.w700);
  TextStyle descriptionsStyle = TextStyle(
      color: Color(0xff6C757D),
      fontSize: ScreenUtil().setSp(12),
      fontWeight: FontWeight.normal,
      fontFamily: 'Nunito');
  return Container(
    height: ScreenUtil().setWidth(132),
    padding: EdgeInsets.all(ScreenUtil().setWidth(8)),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExtendedImage.network(
          (community.photo != null && community.photo!.isNotEmpty)
              ? community.photo!
              : "assets/no_photo.png",
          width: ScreenUtil().setWidth(72),
          height: ScreenUtil().setWidth(72),
          handleLoadingProgress: true,
          shape: BoxShape.rectangle,
          fit: BoxFit.cover,
          cache: true,
          loadStateChanged: (ExtendedImageState state) {
            if (state.extendedImageLoadState == LoadState.failed) {
              return ExtendedImage.asset(
                'assets/no_photo.png',
                width: ScreenUtil().setWidth(72),
                height: ScreenUtil().setWidth(72),
              );
            }
            return null;
          },
        ),
        SizedBox(
          width: ScreenUtil().setWidth(16),
        ),
        Expanded(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    child: Text(
                      community.name ?? "",
                      style: titleStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            Container(
              child: Text(
                "${community.categoryName} / ${community.subCategoryName}",
                style: TextStyle(
                    color: Color(0xff2A6E91),
                    fontSize: ScreenUtil().setSp(12),
                    fontWeight: FontWeight.normal,
                    fontFamily: 'Nunito'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              child: Text(
                community.description ?? "",
                style: descriptionsStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              margin: EdgeInsets.only(
                top: ScreenUtil().setHeight(8),
              ),
              child: Row(children: [
                SvgPicture.asset(
                  'assets/icon_location.svg',
                  fit: BoxFit.cover,
                  color: Color(0xff2BB473),
                  width: ScreenUtil().setWidth(16),
                  height: ScreenUtil().setWidth(16),
                ),
                SizedBox(
                  width: ScreenUtil().setWidth(8),
                ),
                Expanded(
                  child: Text(
                    '${community.location}',
                    textAlign: TextAlign.start,
                    style: TextStyle(
                        color: Color(0xff131415),
                        fontSize: ScreenUtil().setSp(12),
                        fontFamily: 'Nunito'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ]),
            ),
            Container(
              margin: EdgeInsets.only(
                top: ScreenUtil().setHeight(4),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(
                    community.isPrivate! ? Icons.lock_rounded : Icons.lock_open,
                    color: Color(0xff131415),
                    size: ScreenUtil().setWidth(16),
                  ),
                  SizedBox(
                    width: ScreenUtil().setWidth(8),
                  ),
                  Visibility(
                    child: Text(
                      'Created by Me /',
                      style: TextStyle(
                          color: Color(0xff2A6E91),
                          fontSize: ScreenUtil().setSp(12),
                          fontWeight: FontWeight.normal,
                          fontFamily: 'Nunito'),
                    ),
                    visible: community.isOwner!,
                  ),
                  Text(
                    '${community.countUser} Members',
                    style: TextStyle(
                        color: Color(0xff333333),
                        fontSize: ScreenUtil().setSp(12),
                        fontWeight: FontWeight.normal,
                        fontFamily: 'Nunito'),
                  ),
                ],
              ),
            )
          ],
        ))
      ],
    ),
  );
}

Widget getViewDeals(Deal deals) {
  TextStyle titleStyle = TextStyle(
      color: Color(0xff131415),
      fontSize: ScreenUtil().setSp(15),
      fontFamily: 'Nunito',
      fontWeight: FontWeight.w700);
  TextStyle descriptionsStyle = TextStyle(
      color: Color(0xff6C757D),
      fontSize: ScreenUtil().setSp(12),
      fontWeight: FontWeight.normal,
      fontFamily: 'Nunito');

  Widget line(String icon, String text) {
    TextStyle titleStyle = TextStyle(
        color: Color(0xff6C757D),
        fontSize: ScreenUtil().setSp(12),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.normal);
    TextStyle textStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(12),
        fontWeight: FontWeight.normal,
        fontFamily: 'Nunito');
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          fit: BoxFit.cover,
          width: ScreenUtil().setWidth(22),
          height: ScreenUtil().setWidth(22),
        ),
        SizedBox(
          width: ScreenUtil().setWidth(4),
        ),
        Expanded(
          child: Text(
            '$text',
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        )
      ],
    );
  }

  return Container(
    padding: EdgeInsets.only(
        top: ScreenUtil().setWidth(8),
        left: ScreenUtil().setWidth(8),
        bottom: ScreenUtil().setWidth(8),
        right: ScreenUtil().setWidth(8)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        (deals.photo != null && deals.photo!.isNotEmpty)
            ? ExtendedImage.network(
                deals.photo!,
                width: ScreenUtil().setWidth(102),
                height: ScreenUtil().setWidth(102),
                handleLoadingProgress: true,
                borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
                shape: BoxShape.rectangle,
                fit: BoxFit.contain,
                cache: true,
                loadStateChanged: (ExtendedImageState state) {
                  if (state.extendedImageLoadState == LoadState.failed) {
                    return ExtendedImage.asset(
                      'assets/no_photo.png',
                      width: ScreenUtil().setWidth(102),
                      height: ScreenUtil().setWidth(102),
                    );
                  }
                  return null;
                },
              )
            : deals.placeholder!.contains(".svg")
                ? SvgPicture.network(
                    deals.placeholder!,
                    width: ScreenUtil().setWidth(102),
                    height: ScreenUtil().setWidth(102),
                    fit: BoxFit.fill,
                  )
                : ExtendedImage.asset(
                    deals.placeholder!,
                    width: ScreenUtil().setWidth(102),
                    height: ScreenUtil().setWidth(102),
                  ),
        SizedBox(
          width: ScreenUtil().setWidth(16),
        ),
        Expanded(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              deals.title ?? "",
              style: titleStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              deals.description ?? "",
              style: descriptionsStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Row(children: [
              SvgPicture.asset(
                'assets/icon_buy_deal.svg',
                fit: BoxFit.cover,
                width: ScreenUtil().setWidth(22),
                height: ScreenUtil().setWidth(22),
              ),
              SizedBox(
                width: ScreenUtil().setWidth(4),
              ),
              Text(
                '\$${deals.totalCost}',
                style: TextStyle(
                    color: Color(0xff131415),
                    fontSize: ScreenUtil().setSp(13),
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Nunito'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ]),
            line(
                'assets/icon_date_deal.svg',
                (deals.shippingDate != null && deals.shippingDate!.isNotEmpty)
                    ? '${DateFormat('MMM dd, yyyy').format(DateTime.parse(deals.shippingDate!))}'
                    : '-'),
          ],
        ))
      ],
    ),
  );
}

Widget getViewRequest(RequestItem requestItem) {
  TextStyle titleStyle = TextStyle(
      color: Color(0xff131415),
      fontSize: ScreenUtil().setSp(15),
      fontFamily: 'Nunito',
      fontWeight: FontWeight.w700);
  TextStyle descriptionsStyle = TextStyle(
      color: Color(0xff6C757D),
      fontSize: ScreenUtil().setSp(12),
      fontWeight: FontWeight.normal,
      fontFamily: 'Nunito');
  Widget line(String title, String text) {
    TextStyle titleStyle = TextStyle(
        color: Color(0xff6C757D),
        fontSize: ScreenUtil().setSp(12),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.normal);
    TextStyle textStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(12),
        fontWeight: FontWeight.normal,
        fontFamily: 'Nunito');
    return Row(
      children: [
        Text(
          '$title: ',
          style: titleStyle,
        ),
        Expanded(
          child: Text(
            '$text',
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        )
      ],
    );
  }

  return Container(
    padding: EdgeInsets.only(
        top: ScreenUtil().setWidth(8),
        left: ScreenUtil().setWidth(8),
        bottom: ScreenUtil().setWidth(8),
        right: ScreenUtil().setWidth(16)),
    height: ScreenUtil().setWidth(154),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        (requestItem.images != null && requestItem.images!.isNotEmpty)
            ? ExtendedImage.network(
                (requestItem.images != null && requestItem.images!.isNotEmpty)
                    ? requestItem.images![0]
                    : "http://assets/no_photo.png",
                width: ScreenUtil().setWidth(88),
                height: ScreenUtil().setWidth(88),
                handleLoadingProgress: true,
                borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
                shape: BoxShape.rectangle,
                fit: BoxFit.contain,
                cache: true,
                loadStateChanged: (ExtendedImageState state) {
                  if (state.extendedImageLoadState == LoadState.failed) {
                    return ExtendedImage.asset(
                      'assets/no_photo.png',
                      width: ScreenUtil().setWidth(88),
                      height: ScreenUtil().setWidth(88),
                    );
                  }
                  return null;
                },
              )
            : SvgPicture.network(
                requestItem.placeholder!,
                width: ScreenUtil().setWidth(88),
                height: ScreenUtil().setWidth(88),
              ),
        SizedBox(
          width: ScreenUtil().setWidth(16),
        ),
        Expanded(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              requestItem.title ?? "",
              style: titleStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              requestItem.description ?? "",
              style: descriptionsStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Row(children: [
              SvgPicture.asset(
                requestItem.actionType == 0
                    ? 'assets/icon_buy_request.svg'
                    : (requestItem.actionType == 1
                        ? 'assets/icon_rent.svg'
                        : 'assets/icon_donate.svg'),
                fit: BoxFit.cover,
                width: ScreenUtil().setWidth(22),
                height: ScreenUtil().setWidth(22),
              ),
              SizedBox(
                width: ScreenUtil().setWidth(4),
              ),
              Text(
                '\$${requestItem.priceMin} - \$${requestItem.priceMax}',
                style: TextStyle(
                    color: Color(0xff131415),
                    fontSize: ScreenUtil().setSp(13),
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Nunito'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ]),
            if (requestItem.itemCount != null&&requestItem.itemCount != "0") line('Item count', requestItem.itemCount!.toString()),
            line('Time',
                '${DateFormat('dd MMM yyyy').format(DateTime.parse(requestItem.startTime!))} - ${DateFormat('dd MMM yyyy').format(DateTime.parse(requestItem.endTime!))}'),
            if (requestItem.brand != null&&requestItem.brand!.isNotEmpty) line('Brand', requestItem.brand!),
            line('Location', requestItem.location!),
          ],
        ))
      ],
    ),
  );
}

Widget getViewOffer(OfferItem offerItem) {
  TextStyle titleStyle = TextStyle(
      color: Color(0xff131415),
      fontSize: ScreenUtil().setSp(15),
      fontFamily: 'Nunito',
      fontWeight: FontWeight.w700);
  TextStyle descriptionsStyle = TextStyle(
      color: Color(0xff6C757D),
      fontSize: ScreenUtil().setSp(12),
      fontWeight: FontWeight.normal,
      fontFamily: 'Nunito');
  Widget lineOffers(String title, String text) {
    TextStyle titleStyle = TextStyle(
        color: Color(0xff6C757D),
        fontSize: ScreenUtil().setSp(12),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.normal);
    TextStyle textStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(12),
        fontWeight: FontWeight.normal,
        fontFamily: 'Nunito');
    return Row(
      children: [
        Text(
          '$title: ',
          style: titleStyle,
        ),
        Expanded(
          child: Text(
            '$text',
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        )
      ],
    );
  }

  return Container(
    padding: EdgeInsets.only(
        top: ScreenUtil().setWidth(8),
        left: ScreenUtil().setWidth(8),
        bottom: ScreenUtil().setWidth(8),
        right: ScreenUtil().setWidth(16)),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        (offerItem.images != null && offerItem.images!.isNotEmpty)
            ? ExtendedImage.network(
                (offerItem.images != null && offerItem.images!.isNotEmpty)
                    ? offerItem.images![0]
                    : "",
                width: ScreenUtil().setWidth(88),
                height: ScreenUtil().setWidth(88),
                handleLoadingProgress: true,
                borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
                shape: BoxShape.rectangle,
                fit: BoxFit.contain,
                cache: true,
                loadStateChanged: (ExtendedImageState state) {
                  if (state.extendedImageLoadState == LoadState.failed) {
                    return ExtendedImage.asset(
                      'assets/no_photo.png',
                      width: ScreenUtil().setWidth(88),
                      height: ScreenUtil().setWidth(88),
                    );
                  }
                  return null;
                },
              )
            : SvgPicture.network(
                offerItem.placeholder!,
                width: ScreenUtil().setWidth(88),
                height: ScreenUtil().setWidth(88),
              ),
        SizedBox(
          width: ScreenUtil().setWidth(16),
        ),
        Expanded(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              offerItem.title ?? "",
              style: titleStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              offerItem.description ?? "",
              style: descriptionsStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Row(children: [
              SvgPicture.asset(
                offerItem.actionType == 0
                    ? 'assets/icon_buy_request.svg'
                    : (offerItem.actionType == 1
                        ? 'assets/icon_rent.svg'
                        : 'assets/icon_donate.svg'),
                fit: BoxFit.cover,
                width: ScreenUtil().setWidth(22),
                height: ScreenUtil().setWidth(22),
              ),
              SizedBox(
                width: ScreenUtil().setWidth(4),
              ),
              Text(
                '\$${offerItem.totalCost}',
                style: TextStyle(
                    color: Color(0xff131415),
                    fontSize: ScreenUtil().setSp(13),
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Nunito'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ]),
            if (offerItem.itemCount != null&&offerItem.itemCount != "0") lineOffers('Item count', offerItem.itemCount!.toString()),
            lineOffers('Valid',
                '${DateFormat('dd MMM yyyy').format(DateTime.parse(offerItem.startTime!))} - ${DateFormat('dd MMM yyyy').format(DateTime.parse(offerItem.endTime!))}'),
            lineOffers(
                'I can ship by',
                offerItem.shippingDate != null &&
                        offerItem.shippingDate!.isNotEmpty
                    ? '${DateFormat('dd MMM yyyy').format(DateTime.parse(offerItem.shippingDate!))}'
                    : '-'),
            lineOffers('Condition', offerItem.isNew == 1 ? "New" : "Used"),
            if (offerItem.brand != null) lineOffers('Brand', offerItem.brand!),
            lineOffers('Location', offerItem.location!),
          ],
        ))
      ],
    ),
  );
}

List<String> statusTextDeal = [
  '• Waiting for Deal',
  '• Waiting for Payment',
  '• Waiting for Delivery',
  '• In Delivery',
  '• Delivered',
  '• In Use',
  '• In Delivery',
  '• Delivered',
  '• Feedback from Vendor',
  '',
  '',
  '• Claim',
  '• Closed',
  '• Disputes',
  '',
  '• Abort',
  ''
];
List<String> textActionDeal = [
  'Make a Deal',
  'Pay',
  'Start Deliver',
  'Pick Up',
  'In Use',
  'Send Staff Back',
  'Pick Up',
  'Close',
  'Close',
  'Pick Up',
  'Provide Feedback',
  'Provide Info',
  'Provide Feedback',
  'Provide Info',
  '',
  ''
];
List<String> textActionDealIsPickUp = [
  'Make a Deal',
  'Pay',
  'Going to pick up',
  'Pick Up',
  'In Use',
  'Send Staff Back',
  'Pick Up',
  'Close',
  'Close',
  'Pick Up',
  'Provide Feedback',
  'Provide Info',
  'Provide Feedback',
  'Provide Info',
  '',
  ''
];
List<Color> statusColorDeal = [
  Color(0xff2A6E91),
  Color(0xffF7B500),
  Color(0xffC56183),
  Color(0xff884EA0),
  Color(0xff2BB473),
  Color(0xff154360),
  Color(0xffC56183),
  Color(0xffF08A5D),
  Color(0xffF08A5D),
  Color(0xff649D66),
  Color(0xff2BB473),
  Color(0xffF46767),
  Color(0xff131415),
  Color(0xffFF5200),
  Color(0xff131415),
  Color(0xff131415),
];
