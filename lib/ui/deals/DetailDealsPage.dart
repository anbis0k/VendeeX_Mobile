import 'dart:ui' as ui;
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart'
    hide NestedScrollView, NestedScrollViewState;
import 'package:flutter/material.dart'
    hide NestedScrollView, NestedScrollViewState;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';

import 'package:styled_text/styled_text.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/data/response/deal_detail_response.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/ui/deals/DealsClaimPage.dart';
import 'package:vendeex_mobile_app/ui/deals/UserInfoPage.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/ui/offers/DetailOfferPage.dart';
import 'package:vendeex_mobile_app/ui/offers/EditOfferPage.dart';
import 'package:vendeex_mobile_app/ui/request/DetailRequestPage.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';

class DetailDealsPage extends StatefulWidget {
  final Deal deal;

  const DetailDealsPage({
    Key? key,
    required this.deal,
  }) : super(key: key);

  @override
  _DetailDealsState createState() => _DetailDealsState(deal);
}

class _DetailDealsState extends WidgetSate<DetailDealsPage, DealsMainBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  ScrollController scrollController = ScrollController();
  Deal mDeal;
  UserProfile? userProfile;
  UserProfile? vendorInfo;
  String namesCategory = '';
  UserProfile? currentUser;
  _DetailDealsState(
    this.mDeal,
  );

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is AbortDealsSuccess) {
        Navigator.of(context).pop({'isUpdate': true});
      } else if (data is DetailOfferSuccess) {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => ThemeConsumer(
                      child: DetailOfferPage(
                    offerItem: data.offerItem,
                  ))),
        );
      } else if (data is DetailRequestSuccess) {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => ThemeConsumer(
                  child: DetailRequestPage(
                    requestItem: data.requestItem,
                  ))),
        );
      }else if (data is UserInfo) {

        if(currentUser!=null&&data.userProfile.id==currentUser?.id){
          goToHome(context,page: 4);
        }else{
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => ThemeConsumer(
                    child: UserInfoPage(userProfile: data.userProfile,))),
          );
        }

      }
      else if (data is Profile) {
        currentUser = data.userProfile;
      }
    });
    bloc!.getProfile();
    super.initState();
  }

  goBack(BuildContext context) {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    double expandedHeader = ScreenUtil().setWidth(300);
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double pinnedHeaderHeight =
        //statusBar height
        kToolbarHeight + ScreenUtil().setWidth(40) + statusBarHeight;
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 3.0,
        title: Text(
          "Details",
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.clear_outlined, color: Color(0xff131415)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.only(
                            top: ScreenUtil().setHeight(16),
                            left: ScreenUtil().setWidth(16),
                            right: ScreenUtil().setWidth(16),
                            bottom: ScreenUtil().setHeight(16)),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            (mDeal.photo != null && mDeal.photo!.isNotEmpty)
                                ? ExtendedImage.network(
                                    mDeal.photo!,
                                    width: ScreenUtil().setWidth(64),
                                    height: ScreenUtil().setWidth(64),
                                    handleLoadingProgress: true,
                                    borderRadius: BorderRadius.circular(
                                        ScreenUtil().setWidth(2)),
                                    shape: BoxShape.rectangle,
                                    fit: BoxFit.contain,
                                    cache: true,
                                    loadStateChanged:
                                        (ExtendedImageState state) {
                                      if (state.extendedImageLoadState ==
                                          LoadState.failed) {
                                        return ExtendedImage.asset(
                                          'assets/no_photo.png',
                                          width: ScreenUtil().setWidth(64),
                                          height: ScreenUtil().setWidth(64),
                                        );
                                      }
                                      return null;
                                    },
                                  )
                                : mDeal.placeholder!.contains(".svg")
                                    ? SvgPicture.network(
                                        mDeal.placeholder!,
                                        width: ScreenUtil().setWidth(64),
                                        height: ScreenUtil().setWidth(64),
                                        fit: BoxFit.fill,
                                      )
                                    : ExtendedImage.asset(
                                        mDeal.placeholder!,
                                        width: ScreenUtil().setWidth(64),
                                        height: ScreenUtil().setWidth(64),
                                      ),
                            SizedBox(
                              width: ScreenUtil().setWidth(16),
                            ),
                            Expanded(
                                child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Text(
                                    '${mDeal.dealId}',
                                    style: TextStyle(
                                        color: Color(0xff131415),
                                        fontSize: ScreenUtil().setSp(16),
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Nunito'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ]),
                                SizedBox(
                                  height: ScreenUtil().setHeight(7),
                                ),
                                Text(
                                  '${mDeal.title}',
                                  style: TextStyle(
                                      color: Color(0xff6C757D),
                                      fontSize: ScreenUtil().setSp(14),
                                      fontWeight: FontWeight.w400,
                                      fontFamily: 'Nunito'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(7),
                                ),
                                Text(
                                  statusTextDeal[mDeal.status!],
                                  style: TextStyle(
                                      fontSize: ScreenUtil().setSp(14),
                                      color: statusColorDeal[mDeal.status!],
                                      fontWeight: FontWeight.w700),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ))
                          ],
                        ),
                      ),
                      Container(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width,
                              color: Color(0xffE8EEF4),
                              padding: EdgeInsets.only(
                                  top: ScreenUtil().setHeight(6),
                                  left: ScreenUtil().setWidth(16),
                                  right: ScreenUtil().setWidth(16),
                                  bottom: ScreenUtil().setHeight(6)),
                              child: Text(
                                'History',
                                style: TextStyle(
                                    color: Color(0xff6C757D),
                                    fontSize: ScreenUtil().setSp(14),
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Nunito'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(
                              height: ScreenUtil().setHeight(10),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                top: ScreenUtil().setHeight(10),
                                left: ScreenUtil().setWidth(16),
                                right: ScreenUtil().setWidth(16),
                                bottom: ScreenUtil().setHeight(10),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Date / Time',
                                          style: TextStyle(
                                              color: Color(0xff333333),
                                              fontSize: ScreenUtil().setSp(12),
                                              fontWeight: FontWeight.w700,
                                              fontFamily: 'Nunito'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        'Status / Action',
                                        style: TextStyle(
                                            color: Color(0xff333333),
                                            fontSize: ScreenUtil().setSp(12),
                                            fontWeight: FontWeight.w700,
                                            fontFamily: 'Nunito'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(12),
                                  ),
                                  mDeal.history != null &&
                                          mDeal.history!.isNotEmpty
                                      ? ListView.builder(
                                          itemCount: mDeal.history!.length,
                                          controller: scrollController,
                                          padding: EdgeInsets.only(
                                            top: ScreenUtil().setHeight(8),
                                          ),
                                          shrinkWrap: true,
                                          itemBuilder: (context, index) {
                                            return Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    DateFormat(
                                                            'MMM dd, yyyy HH:mm')
                                                        .format(DateTime.parse(
                                                            mDeal.history![index]
                                                                .time!)),
                                                    style: TextStyle(
                                                        color:
                                                            Color(0xff6C757D),
                                                        fontSize: ScreenUtil()
                                                            .setSp(12),
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontFamily: 'Nunito'),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                Text(
                                                  statusTextDeal[mDeal
                                                      .history![index].status!],
                                                  style: TextStyle(
                                                      color: Color(0xff6C757D),
                                                      fontSize: ScreenUtil()
                                                          .setSp(12),
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontFamily: 'Nunito'),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            );
                                          },
                                        )
                                      : Text('Empty'),
                                ],
                              ),
                            )
                          ],
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x80BFCFCE),
                              offset: Offset(0, 1),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width,
                              color: Color(0xffE8EEF4),
                              padding: EdgeInsets.only(
                                  top: ScreenUtil().setHeight(6),
                                  left: ScreenUtil().setWidth(16),
                                  right: ScreenUtil().setWidth(16),
                                  bottom: ScreenUtil().setHeight(6)),
                              child: Text(
                                'Details',
                                style: TextStyle(
                                    color: Color(0xff6C757D),
                                    fontSize: ScreenUtil().setSp(14),
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Nunito'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.only(
                                top: ScreenUtil().setHeight(10),
                                left: ScreenUtil().setWidth(16),
                                right: ScreenUtil().setWidth(16),
                                bottom: ScreenUtil().setHeight(10),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mDeal.vendor!.isInitiatorClaime! ||
                                            mDeal.member!.isInitiatorClaime!
                                        ? mDeal.vendor!.isInitiatorClaime!
                                            ? "Vendor / Claim Initiator"
                                            : "Vendor / Respondent"
                                        : "Vendor",
                                    style: TextStyle(
                                        color: Color(0xff6C757D),
                                        fontSize: ScreenUtil().setSp(14),
                                        fontWeight: FontWeight.w400,
                                        fontFamily: 'Nunito'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(8),
                                  ),
                                  GestureDetector(
                                    child: Row(
                                      children: [
                                        mDeal.vendor!.img!.contains(".svg")
                                            ? SvgPicture.network(
                                                mDeal.vendor!.img!,
                                                width:
                                                    ScreenUtil().setWidth(28),
                                                height:
                                                    ScreenUtil().setWidth(28),
                                                fit: BoxFit.fill,
                                              )
                                            : ExtendedImage.network(
                                                mDeal.vendor!.img!,
                                                width:
                                                    ScreenUtil().setWidth(28),
                                                height:
                                                    ScreenUtil().setWidth(28),
                                                handleLoadingProgress: true,
                                                shape: BoxShape.circle,
                                                fit: BoxFit.fill,
                                                cache: true,
                                                loadStateChanged:
                                                    (ExtendedImageState state) {
                                                  if (state
                                                          .extendedImageLoadState ==
                                                      LoadState.failed) {
                                                    return Image.asset(
                                                        'assets/no_photo.png');
                                                  }
                                                  return null;
                                                },
                                              ),
                                        SizedBox(
                                          width: ScreenUtil().setWidth(8),
                                        ),
                                        Expanded(
                                          child: Text(
                                            mDeal.vendor!.type! == 0
                                                ? '${mDeal.vendor!.firstName} ${mDeal.vendor!.lastName}'
                                                : '${mDeal.vendor!.name}',
                                            style: TextStyle(
                                                color: Color(0xff2A6E91),
                                                fontSize:
                                                    ScreenUtil().setSp(14),
                                                fontWeight: FontWeight.w700,
                                                fontFamily: 'Nunito'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        SvgPicture.asset(
                                          "assets/arrow_circle_right.svg",
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      bloc!.getUserInfo(mDeal.vendor!.id!);
                                    },
                                  ),
                                  Visibility(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: ScreenUtil().setHeight(12),
                                        ),
                                        Divider(
                                          color: Color(0xffE8EEF4),
                                          thickness: ScreenUtil().setWidth(1),
                                          height: ScreenUtil().setWidth(1),
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(12),
                                        ),
                                        Text(
                                          mDeal.vendor!.claimMessage != null
                                              ? "ClaimMessage"
                                              : "Message",
                                          style: TextStyle(
                                              color: Color(0xff6C757D),
                                              fontSize: ScreenUtil().setSp(14),
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Nunito'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(8),
                                        ),
                                        Text(
                                          mDeal.vendor!.feedback != null
                                              ? mDeal.vendor!.feedback!
                                              : mDeal.vendor!.claimMessage !=
                                                      null
                                                  ? mDeal.vendor!.claimMessage!
                                                  : "",
                                          style: TextStyle(
                                              color: Color(0xff333333),
                                              fontSize: ScreenUtil().setSp(14),
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Nunito'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                    visible:
                                        mDeal.vendor!.claimMessage != null ||
                                            mDeal.vendor!.feedback != null,
                                  )
                                ],
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x80BFCFCE),
                                    offset: Offset(0, 1),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              margin: EdgeInsets.only(
                                  top: ScreenUtil().setHeight(16)),
                              padding: EdgeInsets.only(
                                top: ScreenUtil().setHeight(10),
                                left: ScreenUtil().setWidth(16),
                                right: ScreenUtil().setWidth(16),
                                bottom: ScreenUtil().setHeight(10),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mDeal.vendor!.isInitiatorClaime! ||
                                            mDeal.member!.isInitiatorClaime!
                                        ? mDeal.member!.isInitiatorClaime!
                                            ? "Member / Claim Initiator"
                                            : "Member / Respondent"
                                        : "Member",
                                    style: TextStyle(
                                        color: Color(0xff6C757D),
                                        fontSize: ScreenUtil().setSp(14),
                                        fontWeight: FontWeight.w400,
                                        fontFamily: 'Nunito'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(8),
                                  ),
                                  GestureDetector(
                                    child: Row(
                                      children: [
                                        mDeal.member!.img!.contains(".svg")
                                            ? SvgPicture.network(
                                                mDeal.vendor!.img!,
                                                width:
                                                    ScreenUtil().setWidth(28),
                                                height:
                                                    ScreenUtil().setWidth(28),
                                                fit: BoxFit.fill,
                                              )
                                            : ExtendedImage.network(
                                                mDeal.member!.img!,
                                                width:
                                                    ScreenUtil().setWidth(28),
                                                height:
                                                    ScreenUtil().setWidth(28),
                                                handleLoadingProgress: true,
                                                shape: BoxShape.circle,
                                                fit: BoxFit.fill,
                                                cache: true,
                                                loadStateChanged:
                                                    (ExtendedImageState state) {
                                                  if (state
                                                          .extendedImageLoadState ==
                                                      LoadState.failed) {
                                                    return Image.asset(
                                                        'assets/no_photo.png');
                                                  }
                                                  return null;
                                                },
                                              ),
                                        SizedBox(
                                          width: ScreenUtil().setWidth(8),
                                        ),
                                        Expanded(
                                          child: Text(
                                            mDeal.member!.type == 0
                                                ? '${mDeal.member!.firstName} ${mDeal.member!.lastName}'
                                                : '${mDeal.member!.name}',
                                            style: TextStyle(
                                                color: Color(0xff2A6E91),
                                                fontSize:
                                                    ScreenUtil().setSp(14),
                                                fontWeight: FontWeight.w700,
                                                fontFamily: 'Nunito'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        SvgPicture.asset(
                                          "assets/arrow_circle_right.svg",
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      bloc!.getUserInfo(mDeal.member!.id!);
                                    },
                                  ),
                                  Visibility(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: ScreenUtil().setHeight(12),
                                        ),
                                        Divider(
                                          color: Color(0xffE8EEF4),
                                          thickness: ScreenUtil().setWidth(1),
                                          height: ScreenUtil().setWidth(1),
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(12),
                                        ),
                                        Text(
                                          mDeal.member!.claimMessage != null
                                              ? "ClaimMessage"
                                              : "Message",
                                          style: TextStyle(
                                              color: Color(0xff6C757D),
                                              fontSize: ScreenUtil().setSp(14),
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Nunito'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(8),
                                        ),
                                        Text(
                                          mDeal.member!.feedback != null
                                              ? mDeal.member!.feedback!
                                              : mDeal.member!.claimMessage !=
                                                      null
                                                  ? mDeal.member!.claimMessage!
                                                  : "",
                                          style: TextStyle(
                                              color: Color(0xff333333),
                                              fontSize: ScreenUtil().setSp(14),
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Nunito'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                    visible:
                                        mDeal.member!.claimMessage != null ||
                                            mDeal.member!.feedback != null,
                                  )
                                ],
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x80BFCFCE),
                                    offset: Offset(0, 1),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            Visibility(
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: ScreenUtil().setHeight(16),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: ScreenUtil().setWidth(16),
                                      right: ScreenUtil().setWidth(16),
                                    ),
                                    child: GFButton(
                                      fullWidthButton: true,
                                      onPressed: () {
                                        mDeal.status == 3
                                            ? goToClaim(context)
                                            : cancelDeal();
                                      },
                                      icon: SvgPicture.asset(
                                          "assets/icon_cancel_green.svg"),
                                      child: Text(
                                          mDeal.status == 0 || mDeal.status == 1
                                              ? "Cancel the Deal"
                                              : "Clame",
                                          style: TextStyle(
                                              fontSize: ScreenUtil().setSp(17),
                                              color: Color(0xff131415),
                                              fontFamily: 'Nunito',
                                              fontWeight: FontWeight.w700)),
                                      shape: GFButtonShape.standard,
                                      size: ScreenUtil().setWidth(48),
                                      type: GFButtonType.outline,
                                      color: Colors.white,
                                      borderSide: BorderSide(
                                          color: Color(0xffe8eef4),
                                          width: ScreenUtil().setWidth(2)),
                                    ),
                                  ),
                                ],
                              ),
                              visible:
                                  ((mDeal.status == 1 || mDeal.status == 3) &&
                                          mDeal.role == "Buyer") ||
                                      ((mDeal.status == 0) &&
                                          mDeal.role == "Seller"),
                            ),
                            SizedBox(
                              height: ScreenUtil().setHeight(16),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                left: ScreenUtil().setWidth(16),
                                right: ScreenUtil().setWidth(16),
                              ),
                              child: GFButton(
                                fullWidthButton: true,
                                onPressed: () {
                                  bloc!.detailOffer(mDeal.offerId!);
                                },
                                icon: SvgPicture.asset(
                                    "assets/icon_offer_green.svg"),
                                child: Text("View Offer",
                                    style: TextStyle(
                                        fontSize: ScreenUtil().setSp(17),
                                        color: Color(0xff131415),
                                        fontFamily: 'Nunito',
                                        fontWeight: FontWeight.w700)),
                                shape: GFButtonShape.standard,
                                size: ScreenUtil().setWidth(48),
                                type: GFButtonType.outline,
                                color: Colors.white,
                                borderSide: BorderSide(
                                    color: Color(0xffe8eef4),
                                    width: ScreenUtil().setWidth(2)),
                              ),
                            ),
                            SizedBox(
                              height: ScreenUtil().setHeight(16),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                left: ScreenUtil().setWidth(16),
                                right: ScreenUtil().setWidth(16),
                              ),
                              child: GFButton(
                                fullWidthButton: true,
                                onPressed: () {
                                  bloc!.detailRequest(mDeal.requestId!);
                                },
                                icon: SvgPicture.asset(
                                    "assets/icon_request_green.svg"),
                                child: Text("View Request",
                                    style: TextStyle(
                                        fontSize: ScreenUtil().setSp(17),
                                        color: Color(0xff131415),
                                        fontFamily: 'Nunito',
                                        fontWeight: FontWeight.w700)),
                                shape: GFButtonShape.standard,
                                size: ScreenUtil().setWidth(48),
                                type: GFButtonType.outline,
                                color: Colors.white,
                                borderSide: BorderSide(
                                    color: Color(0xffe8eef4),
                                    width: ScreenUtil().setWidth(2)),
                              ),
                            ),
                            SizedBox(
                              height: ScreenUtil().setHeight(16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  Widget line(String icon, String text) {
    return Row(
      children: [
        SvgPicture.asset(icon),
        SizedBox(
          width: ScreenUtil().setWidth(15),
        ),
        Expanded(
          child: StyledText(
            text: text,
            maxLines: 2,
            style: TextStyle(
                fontSize: ScreenUtil().setSp(12), color: Color(0xff333333)),
            styles: {
              'b': TextStyle(fontWeight: FontWeight.bold),
            },
          ),
        )
      ],
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  void showError(String? message) {
    _scaffoldKey.currentState!.showSnackBar(SnackBar(
      content: Text(
        message!=null?message:"",
        style: TextStyle(
          fontSize: 20,
        ),
        textAlign: TextAlign.center,
      ),
    ));
  }

  goToEditOffer(BuildContext context, OfferItem offerItem) async {
    EditOffer editOffer = EditOffer.fromOffer(offerItem);
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: EditOfferPage(
                editOffer: editOffer,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        goToHome(context, page: 2);
      }
    }
  }

  void cancelDeal() async {
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'Keep the Deal',
            style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setWidth(17),
                fontWeight: FontWeight.w700),
          ),
        ),
        title: Column(
          children: [
            SvgPicture.asset('assets/icon_cancel_deal_red.svg'),
            Text(
              'Are you sure you want to cancel the deal?',
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        message: Text(
          'Once you confirm, all of your deal data will be permanently deleted.',
          style: TextStyle(
            color: Color(0xff333333),
            fontSize: ScreenUtil().setWidth(14),
          ),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              bloc!.abortDeal(mDeal.id!);
            },
            child: Text(
              'Cancel the Deal',
              style: TextStyle(
                  color: Color(0xffF46767),
                  fontSize: ScreenUtil().setWidth(17),
                  fontWeight: FontWeight.w700),
            ),
          )
        ],
      ),
    );
  }

  goToClaim(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: DealsClaimPage(
                deals: mDeal,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        Navigator.of(context).pop({'isUpdate': true});
      }
    }
  }
}
