import 'dart:ui' as ui;
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:extended_image/extended_image.dart';
import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/cupertino.dart'
    hide NestedScrollView, NestedScrollViewState;
import 'package:flutter/material.dart'
    hide NestedScrollView, NestedScrollViewState;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';

import 'package:sprintf/sprintf.dart';
import 'package:step_progress_indicator/step_progress_indicator.dart';
import 'package:styled_text/styled_text.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/offers/EditOfferPage.dart';
import 'package:vendeex_mobile_app/ui/offers/my_offers_bloc.dart';
import 'package:vendeex_mobile_app/utils/KeyboardAwareDialog.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class DetailOfferPage extends StatefulWidget {
  final OfferItem offerItem;

  const DetailOfferPage({
    Key? key,
    required this.offerItem,
  }) : super(key: key);

  @override
  _DetailOfferState createState() => _DetailOfferState(offerItem);
}

class _DetailOfferState extends WidgetSate<DetailOfferPage, MyOffersBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  final GlobalKey<ExtendedNestedScrollViewState> _key =
      GlobalKey<ExtendedNestedScrollViewState>();

  late OfferItem offerItem;
  UserProfile? userProfile;
  UserProfile? vendorInfo;
  String namesCategory = '';
  num mIsPickup = 0;

  _DetailOfferState(
    this.offerItem,
  );

  void acceptOffer(
    String offerId,
  ) {
    bloc!.acceptOffer(ActionOnOffers(offerId: offerId, isPickup: mIsPickup));
  }

  void rejectOffer(String offerId) {
    bloc!.rejectOffer(ActionOnOffers(offerId: offerId));
  }

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is Profile) {
        setState(() {
          userProfile = data.userProfile;
        });
      } else if (data is VendorInfo) {
        setState(() {
          vendorInfo = data.userProfile;
        });
      } else if (data is SuccessDelete) {
        goToHome(context, page: 2);
      } else if (data is SuccessHoldOffer) {
        setState(() {
          offerItem.status = 2;
        });
      } else if (data is SuccessAcceptOffer) {
        setState(() {
          offerItem.status = 1;
        });
      } else if (data is SuccessRejectOffer) {
        goBack(context);
      } else if (data is SuccessNewPriceOffer) {
        goBack(context);
      } else if (data is SuccessMakeDealOffer) {
        goToHome(context);
      }
    });
    bloc!.getProfile();

    bloc!.getVendorInfo(offerItem.userId!);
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
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: Stack(
                  children: [
                    //     Container(
                    //     height: (MediaQuery.of(context).size.height),
                    // color: Colors.white,),
                    DefaultTabController(
                      length: 2,
                      child: ExtendedNestedScrollView(
                        key: _key,
                        headerSliverBuilder: (context, value) {
                          return [
                            SliverAppBar(
                              expandedHeight: expandedHeader,
                              backgroundColor: Colors.white,
                              elevation: 0.0,
                              shadowColor: Colors.white,
                              title: Text(offerItem.title!),
                              leading: BackButton(
                                color: Colors.black,
                              ),
                              pinned: true,
                              forceElevated: false,
                              flexibleSpace: FlexibleSpaceBar(
                                  //centerTitle: true,
                                  collapseMode: CollapseMode.pin,
                                  background: Container(
                                    child: Container(
                                      child: (offerItem.images!.length > 0)
                                          ? GFCarousel(
                                              activeIndicator: primary,
                                              passiveIndicator: Colors.grey,
                                              enableInfiniteScroll:
                                                  offerItem.images!.length > 0,
                                              initialPage:
                                                  offerItem.images!.length > 1
                                                      ? 2
                                                      : 0,
                                              pagination: true,
                                              viewportFraction: 1.0,
                                              height: expandedHeader,
                                              pagerSize:
                                                  ScreenUtil().setWidth(8),
                                              items: offerItem.images!.map(
                                                (image) {
                                                  return InkWell(
                                                    child: Container(
                                                      child:
                                                          ExtendedImage.network(
                                                        image.isNotEmpty
                                                            ? image
                                                            : "assets/no_photo.png",
                                                        fit: BoxFit.cover,
                                                        afterPaintImage:
                                                            (Canvas canvas,
                                                                Rect rect,
                                                                ui.Image image,
                                                                Paint paint) {
                                                          canvas.drawPaint(
                                                              Paint()
                                                                ..shader = ui.Gradient.linear(
                                                                    rect
                                                                        .topCenter,
                                                                    Offset(
                                                                        rect.width /
                                                                            2,
                                                                        ScreenUtil()
                                                                            .setWidth(130)),
                                                                    [
                                                                      Color(
                                                                          0x91ffffff),
                                                                      Color(
                                                                          0x00ffffff),
                                                                    ]));
                                                        },
                                                        alignment:
                                                            Alignment.topCenter,
                                                        cache: true,
                                                        width: double.infinity,
                                                        height: expandedHeader,
                                                        shape:
                                                            BoxShape.rectangle,
                                                        handleLoadingProgress:
                                                            true,
                                                        loadStateChanged:
                                                            (ExtendedImageState
                                                                state) {
                                                          if (state
                                                                  .extendedImageLoadState ==
                                                              LoadState
                                                                  .failed) {
                                                            return ExtendedImage
                                                                .asset(
                                                              'assets/no_photo.png',
                                                              fit: BoxFit.cover,
                                                              height:
                                                                  expandedHeader,
                                                            );
                                                          }
                                                          return null;
                                                        },
                                                        //cancelToken: cancellationToken,
                                                      ),
                                                    ),
                                                    onTap: () {
                                                      goToPhotoView(
                                                          context, image);
                                                    },
                                                  );
                                                },
                                              ).toList(),
                                              onPageChanged: (index) {
                                                setState(() {
                                                  index;
                                                });
                                              },
                                            )
                                          : SvgPicture.network(
                                              offerItem.placeholder!,
                                              height: expandedHeader,
                                              fit: BoxFit.fitWidth,
                                            ),
                                    ),
                                  )),
                            ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.only(top: 0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Container(
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            height: ScreenUtil().setHeight(16),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.only(
                                                left: ScreenUtil().setWidth(16),
                                                right:
                                                    ScreenUtil().setWidth(16),
                                                top: ScreenUtil().setWidth(16)),
                                            child: Text(
                                              offerItem.title!,
                                              style: TextStyle(
                                                  color: Color(0xff2A6E91),
                                                  fontSize:
                                                      ScreenUtil().setSp(28),
                                                  fontFamily: 'Nunito',
                                                  fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(16),
                                          ),
                                          Container(
                                            child: Column(
                                              children: [
                                                offerItem.status == 3
                                                    ? Column(
                                                        children: [
                                                          Container(
                                                            padding: EdgeInsets.only(
                                                                left: ScreenUtil()
                                                                    .setWidth(
                                                                        16),
                                                                right:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            16),
                                                                bottom:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            16),
                                                                top: ScreenUtil()
                                                                    .setWidth(
                                                                        16)),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Color(
                                                                  0xffFAFCFC),
                                                              border: Border.all(
                                                                  color: Color(
                                                                      0xffE8EEF4),
                                                                  width: ScreenUtil()
                                                                      .setWidth(
                                                                          1)),
                                                            ),
                                                            child: Column(
                                                              children: [
                                                                Row(children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      'Offer Price:',
                                                                      style: TextStyle(
                                                                          color: Color(
                                                                              0xff333333),
                                                                          fontSize: ScreenUtil().setSp(
                                                                              14),
                                                                          fontWeight: FontWeight
                                                                              .w400,
                                                                          fontFamily:
                                                                              'Nunito'),
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    '\$${offerItem.newPrice}',
                                                                    style: TextStyle(
                                                                        color: Color(
                                                                            0xff333333),
                                                                        fontSize:
                                                                            ScreenUtil().setSp(
                                                                                14),
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w700,
                                                                        fontFamily:
                                                                            'Nunito'),
                                                                    maxLines: 1,
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                  ),
                                                                ]),
                                                                Row(children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      'Shipping Price:',
                                                                      style: TextStyle(
                                                                          color: Color(
                                                                              0xff333333),
                                                                          fontSize: ScreenUtil().setSp(
                                                                              14),
                                                                          fontWeight: FontWeight
                                                                              .w400,
                                                                          fontFamily:
                                                                              'Nunito'),
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    offerItem.isPickup ==
                                                                            0
                                                                        ? '\$${offerItem.deliveryCost}'
                                                                        : "0",
                                                                    style: TextStyle(
                                                                        color: Color(
                                                                            0xff333333),
                                                                        fontSize:
                                                                            ScreenUtil().setSp(
                                                                                14),
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w700,
                                                                        fontFamily:
                                                                            'Nunito'),
                                                                    maxLines: 1,
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                  ),
                                                                ]),
                                                                Text(
                                                                  'Item count: ${offerItem.itemCount}',
                                                                  style: TextStyle(
                                                                      color: Color(0xff333333),
                                                                      fontSize:
                                                                      ScreenUtil().setSp(16),
                                                                      fontWeight: FontWeight.w400,
                                                                      fontFamily: 'Nunito'),
                                                                  maxLines: 1,
                                                                  overflow: TextOverflow.ellipsis,
                                                                ),
                                                                Visibility(
                                                                  child: Row(
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            'Deposit Price:',
                                                                            style: TextStyle(
                                                                                color: Color(0xff333333),
                                                                                fontSize: ScreenUtil().setSp(14),
                                                                                fontWeight: FontWeight.w400,
                                                                                fontFamily: 'Nunito'),
                                                                            maxLines:
                                                                                1,
                                                                            overflow:
                                                                                TextOverflow.ellipsis,
                                                                          ),
                                                                        ),
                                                                        Text(
                                                                          '\$${offerItem.deposit}',
                                                                          style: TextStyle(
                                                                              color: Color(0xff333333),
                                                                              fontSize: ScreenUtil().setSp(14),
                                                                              fontWeight: FontWeight.w700,
                                                                              fontFamily: 'Nunito'),
                                                                          maxLines:
                                                                              1,
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                        ),
                                                                      ]),
                                                                  visible: offerItem
                                                                          .actionType ==
                                                                      2,
                                                                )
                                                              ],
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            height: ScreenUtil()
                                                                .setHeight(10),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                EdgeInsets.only(
                                                              left: ScreenUtil()
                                                                  .setWidth(16),
                                                              right:
                                                                  ScreenUtil()
                                                                      .setWidth(
                                                                          16),
                                                            ),
                                                            child:
                                                                Row(children: [
                                                              Expanded(
                                                                child: Text(
                                                                  'Total Price:',
                                                                  style: TextStyle(
                                                                      color: Color(
                                                                          0xff333333),
                                                                      fontSize: ScreenUtil()
                                                                          .setSp(
                                                                              16),
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      fontFamily:
                                                                          'Nunito'),
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                ),
                                                              ),
                                                              SvgPicture.asset(
                                                                'assets/icon_offers.svg',
                                                                fit: BoxFit
                                                                    .cover,
                                                                color: Color(
                                                                    0xff2BB473),
                                                                width:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            32),
                                                                height:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            32),
                                                              ),
                                                              SizedBox(
                                                                width:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            4),
                                                              ),
                                                              Text(
                                                                '\$${offerItem.totalCost}',
                                                                style: TextStyle(
                                                                    color: Color(
                                                                        0xff2BB473),
                                                                    fontSize: ScreenUtil()
                                                                        .setSp(
                                                                            18),
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                    fontFamily:
                                                                        'Nunito'),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ]),
                                                          ),
                                                          SizedBox(
                                                            height: ScreenUtil()
                                                                .setHeight(10),
                                                          ),
                                                          Container(
                                                            padding: EdgeInsets.only(
                                                                left: ScreenUtil()
                                                                    .setWidth(
                                                                        16),
                                                                right:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            16),
                                                                bottom:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            16),
                                                                top: ScreenUtil()
                                                                    .setWidth(
                                                                        16)),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Color(
                                                                  0xffFAFCFC),
                                                              border: Border.all(
                                                                  color: Color(
                                                                      0xffE8EEF4),
                                                                  width: ScreenUtil()
                                                                      .setWidth(
                                                                          1)),
                                                            ),
                                                            child: Column(
                                                              children: [
                                                                Row(children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      'Offer Price:',
                                                                      style: TextStyle(
                                                                          decoration: TextDecoration
                                                                              .lineThrough,
                                                                          color: Color(
                                                                              0xff333333),
                                                                          fontSize: ScreenUtil().setSp(
                                                                              14),
                                                                          fontWeight: FontWeight
                                                                              .w400,
                                                                          fontFamily:
                                                                              'Nunito'),
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    '\$${offerItem.cost}',
                                                                    style: TextStyle(
                                                                        decoration:
                                                                            TextDecoration
                                                                                .lineThrough,
                                                                        color: Color(
                                                                            0xff333333),
                                                                        fontSize:
                                                                            ScreenUtil().setSp(
                                                                                14),
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w700,
                                                                        fontFamily:
                                                                            'Nunito'),
                                                                    maxLines: 1,
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                  ),
                                                                ]),
                                                                Row(children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      'Shipping Price:',
                                                                      style: TextStyle(
                                                                          decoration: TextDecoration
                                                                              .lineThrough,
                                                                          color: Color(
                                                                              0xff333333),
                                                                          fontSize: ScreenUtil().setSp(
                                                                              14),
                                                                          fontWeight: FontWeight
                                                                              .w400,
                                                                          fontFamily:
                                                                              'Nunito'),
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    '\$${offerItem.deliveryCost}',
                                                                    style: TextStyle(
                                                                        decoration:
                                                                            TextDecoration
                                                                                .lineThrough,
                                                                        color: Color(
                                                                            0xff333333),
                                                                        fontSize:
                                                                            ScreenUtil().setSp(
                                                                                14),
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w700,
                                                                        fontFamily:
                                                                            'Nunito'),
                                                                    maxLines: 1,
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                  ),
                                                                ]),
                                                                Visibility(
                                                                  child: Row(
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            'Deposit Price:',
                                                                            style: TextStyle(
                                                                                decoration: TextDecoration.lineThrough,
                                                                                color: Color(0xff333333),
                                                                                fontSize: ScreenUtil().setSp(14),
                                                                                fontWeight: FontWeight.w400,
                                                                                fontFamily: 'Nunito'),
                                                                            maxLines:
                                                                                1,
                                                                            overflow:
                                                                                TextOverflow.ellipsis,
                                                                          ),
                                                                        ),
                                                                        Text(
                                                                          '\$${offerItem.deposit}',
                                                                          style: TextStyle(
                                                                              decoration: TextDecoration.lineThrough,
                                                                              color: Color(0xff333333),
                                                                              fontSize: ScreenUtil().setSp(14),
                                                                              fontWeight: FontWeight.w700,
                                                                              fontFamily: 'Nunito'),
                                                                          maxLines:
                                                                              1,
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                        ),
                                                                      ]),
                                                                  visible: offerItem
                                                                          .actionType ==
                                                                      2,
                                                                )
                                                              ],
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            height: ScreenUtil()
                                                                .setHeight(10),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                EdgeInsets.only(
                                                              left: ScreenUtil()
                                                                  .setWidth(16),
                                                              right:
                                                                  ScreenUtil()
                                                                      .setWidth(
                                                                          16),
                                                            ),
                                                            child:
                                                                Row(children: [
                                                              Expanded(
                                                                child: Text(
                                                                  'Total Price:',
                                                                  style: TextStyle(
                                                                      color: Color(
                                                                          0xff333333),
                                                                      fontSize: ScreenUtil()
                                                                          .setSp(
                                                                              16),
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      fontFamily:
                                                                          'Nunito'),
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                ),
                                                              ),
                                                              SvgPicture.asset(
                                                                'assets/icon_offers.svg',
                                                                fit: BoxFit
                                                                    .cover,
                                                                color: Color(
                                                                    0xff215274),
                                                                width:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            32),
                                                                height:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            32),
                                                              ),
                                                              SizedBox(
                                                                width:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            4),
                                                              ),
                                                              Text(
                                                                '\$${(offerItem.cost! + offerItem.deliveryCost! + (offerItem.actionType! == 2 ? offerItem.deposit! : 0.0))}',
                                                                style: TextStyle(
                                                                    decoration:
                                                                        TextDecoration
                                                                            .lineThrough,
                                                                    color: Color(
                                                                        0xff215274),
                                                                    fontSize: ScreenUtil()
                                                                        .setSp(
                                                                            18),
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                    fontFamily:
                                                                        'Nunito'),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ]),
                                                          ),
                                                          Visibility(
                                                            child: Container(
                                                              padding:
                                                                  EdgeInsets
                                                                      .only(
                                                                left: ScreenUtil()
                                                                    .setWidth(
                                                                        16),
                                                                top: ScreenUtil()
                                                                    .setHeight(
                                                                        8),
                                                                right:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            16),
                                                              ),
                                                              child: Row(
                                                                children: [
                                                                  GFCheckbox(
                                                                    size: ScreenUtil()
                                                                        .setWidth(
                                                                            18),
                                                                    type: GFCheckboxType
                                                                        .square,
                                                                    activeIcon:
                                                                        SvgPicture.asset(
                                                                            'assets/icon_selected_checkbox.svg'),
                                                                    inactiveIcon:
                                                                        SvgPicture.asset(
                                                                            'assets/icon_selected_checkbox_h.svg'),
                                                                    onChanged:
                                                                        (value) {
                                                                      setState(
                                                                          () {
                                                                        mIsPickup = value
                                                                            ? 1
                                                                            : 0;
                                                                      });
                                                                    },
                                                                    value:
                                                                        mIsPickup ==
                                                                            1,
                                                                  ),
                                                                  SizedBox(
                                                                    width: ScreenUtil()
                                                                        .setWidth(
                                                                            16),
                                                                  ),
                                                                  Text(
                                                                    'Pick Up, No Delivery',
                                                                    style: TextStyle(
                                                                        color: Color(
                                                                            0xff333333),
                                                                        fontSize:
                                                                            ScreenUtil().setSp(
                                                                                16),
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w400,
                                                                        fontFamily:
                                                                            'Nunito'),
                                                                  )
                                                                ],
                                                              ),
                                                            ),
                                                            visible: offerItem
                                                                        .isPickup ==
                                                                    0 &&
                                                                offerItem
                                                                        .status !=
                                                                    3,
                                                          ),
                                                          SizedBox(
                                                            height: ScreenUtil()
                                                                .setHeight(10),
                                                          ),
                                                        ],
                                                      )
                                                    : withPrice()
                                              ],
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
                                            child: Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    offerItem.description!,
                                                    style: TextStyle(
                                                        color:
                                                            Color(0xff333333),
                                                        fontSize: ScreenUtil()
                                                            .setSp(16),
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        fontFamily: 'Nunito'),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: _Tabs(
                                TabBar(
                                  isScrollable: true,
                                  labelStyle: TextStyle(
                                      fontSize: ScreenUtil().setSp(13),
                                      fontWeight: FontWeight.w700),
                                  indicatorColor: Color(0xff2BB473),
                                  labelColor: Color(0xff131415),
                                  unselectedLabelColor: Color(0xffBFCFCE),
                                  tabs: <Widget>[
                                    _createTab("Details"),
                                    _createTab("Vendor Info"),
                                  ],
                                ),
                                ScreenUtil().setWidth(40),
                              ),
                            ),
                          ];
                        },
                        //1.[pinned sliver header issue](https://github.com/flutter/flutter/issues/22393)
                        pinnedHeaderSliverHeightBuilder: () {
                          return pinnedHeaderHeight;
                        },
                        //2.[inner scrollables in tabview sync issue](https://github.com/flutter/flutter/issues/21868)
                        // innerScrollPositionKeyBuilder: () {
                        //   String index = 'Tab';
                        //   index += 0.toString();
                        //   return Key(index);
                        // },
                        body: Column(
                          children: <Widget>[
                            Flexible(
                              child: TabBarView(
                                children: <Widget>[
                                  Container(
                                    margin: EdgeInsets.only(
                                        top: ScreenUtil().setWidth(15)),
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
                                    child: Column(
                                      children: [
                                        Flexible(
                                            child: ListView(
                                          padding: EdgeInsets.only(
                                              top: ScreenUtil().setWidth(8),
                                              left: ScreenUtil().setWidth(15),
                                              right: ScreenUtil().setWidth(15)),
                                          shrinkWrap: true,
                                          children: [
                                            line('assets/icon_buy.svg',
                                                '${offerItem.isMine! ? "I want to <b>offers</b> this item to" : "Vendor <b>suggests</b> you this offer to"} ${actionTypeOptions[offerItem.actionType!].name}'),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            line('assets/icon_date_range.svg',
                                                "Offer is valid from  <b>${(offerItem.startTime != null && offerItem.startTime!.isNotEmpty) ? DateFormat("dd MMM yyyy").format(DateTime.parse(offerItem.startTime!)) : "-"}</b> till <b>${(offerItem.endTime != null && offerItem.endTime!.isNotEmpty) ? DateFormat("dd MMM yyyy").format(DateTime.parse(offerItem.endTime!)) : "-"}</b>"),
                                            if (offerItem.shippingDate !=
                                                    null &&
                                                offerItem
                                                    .shippingDate!.isNotEmpty)
                                              Padding(
                                                child: line(
                                                    'assets/icon_delivery.svg',
                                                    'Vendor can ship this item <b>${DateFormat('dd MMM yyyy').format(DateTime.parse(offerItem.shippingDate!))}</b>'),
                                                padding: EdgeInsets.only(
                                                    top: ScreenUtil()
                                                        .setHeight(15)),
                                              ),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            line('assets/icon_condition.svg',
                                                'Item Condition: <b>${offerItem.isNew == 1 ? "New" : "Used"}</b>'),
                                            if (offerItem.isPickup == 1)
                                              Padding(
                                                child: line(
                                                    'assets/icon_pick_up.svg',
                                                    'I want Member to <b>Pick up</b> this item in <b>${offerItem.location} no Delivery</b>'),
                                                padding: EdgeInsets.only(
                                                    top: ScreenUtil()
                                                        .setHeight(15)),
                                              ),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            if (offerItem.brand != null)
                                              line('assets/icon_brand.svg',
                                                  'Preference brand: <b>${offerItem.brand}</b>'),
                                          ],
                                        )),
                                        (offerItem.isMine!)
                                            ? Flexible(
                                                child: Container(
                                                margin: EdgeInsets.only(
                                                  top: ScreenUtil()
                                                      .setHeight(24),
                                                ),
                                                width: double.infinity,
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
                                                child: Column(
                                                  children: [
                                                    Spacer(),
                                                    GFButton(
                                                      onPressed: offerItem
                                                                      .status ==
                                                                  1 ||
                                                              offerItem
                                                                      .status ==
                                                                  3
                                                          ? () {
                                                              bloc!.rejectOffer(
                                                                  ActionOnOffers(
                                                                      offerId:
                                                                          offerItem
                                                                              .id));
                                                            }
                                                          : () {
                                                              showDialogDelete(
                                                                  offerItem.id!);
                                                            },
                                                      fullWidthButton: true,
                                                      type: GFButtonType
                                                          .transparent,
                                                      child: Text(
                                                        offerItem.status == 1 ||
                                                                offerItem
                                                                        .status ==
                                                                    3
                                                            ? 'Reject'
                                                            : 'Delete',
                                                        style: TextStyle(
                                                          color:
                                                              Color(0xff6C757D),
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: ScreenUtil()
                                                              .setSp(17),
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ))
                                            : Flexible(
                                                child: Container(
                                                margin: EdgeInsets.only(
                                                  top: ScreenUtil()
                                                      .setHeight(24),
                                                ),
                                                width: double.infinity,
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
                                                child: Column(
                                                  children: [
                                                    Spacer(),
                                                    GFButton(
                                                      onPressed: offerItem
                                                                  .status ==
                                                              0
                                                          ? () {
                                                              bloc!.holdOffer(
                                                                  offerItem.id!);
                                                            }
                                                          : null,
                                                      fullWidthButton: true,
                                                      type: GFButtonType
                                                          .transparent,
                                                      child: Text(
                                                        'Hold',
                                                        style: TextStyle(
                                                          color: offerItem
                                                                      .status ==
                                                                  0
                                                              ? Color(
                                                                  0xff6C757D)
                                                              : Colors.grey,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: ScreenUtil()
                                                              .setSp(17),
                                                        ),
                                                      ),
                                                    ),
                                                    GFButton(
                                                      onPressed:
                                                          offerItem.status == 0
                                                              ? () {
                                                                  showDialogReject(
                                                                      offerItem
                                                                          .id!,
                                                                      offerItem
                                                                          .title!);
                                                                }
                                                              : null,
                                                      fullWidthButton: true,
                                                      type: GFButtonType
                                                          .transparent,
                                                      child: Text(
                                                        'Reject or Suggest a New Price',
                                                        style: TextStyle(
                                                          color: offerItem
                                                                      .status ==
                                                                  0
                                                              ? Color(
                                                                  0xff6C757D)
                                                              : Colors.grey,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: ScreenUtil()
                                                              .setSp(17),
                                                        ),
                                                      ),
                                                    ),
                                                    GFButton(
                                                      onPressed: () {
                                                        goToReport(context,
                                                            report: Report(
                                                                title:
                                                                    "Offer ${offerItem.title} - Insufficient content",
                                                                id: offerItem
                                                                    .id,
                                                                email: userProfile!.email,
                                                                type: 0,
                                                                description:
                                                                    "I'd like to report this item as inappropriate content, please check"));
                                                      },
                                                      icon: Icon(
                                                        Icons.do_not_disturb,
                                                        color:
                                                            Color(0xff6C757D),
                                                      ),
                                                      fullWidthButton: true,
                                                      type: GFButtonType
                                                          .transparent,
                                                      child: Text(
                                                        'Report',
                                                        style: TextStyle(
                                                          color:
                                                              Color(0xff6C757D),
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: ScreenUtil()
                                                              .setSp(17),
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              )),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        vendorInfo != null
                                            ? Container(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Container(
                                                      margin: EdgeInsets.only(
                                                        top: ScreenUtil()
                                                            .setHeight(15),
                                                      ),
                                                      padding: EdgeInsets.only(
                                                          top: ScreenUtil()
                                                              .setHeight(24),
                                                          left: ScreenUtil()
                                                              .setWidth(24),
                                                          right: ScreenUtil()
                                                              .setWidth(24),
                                                          bottom: ScreenUtil()
                                                              .setHeight(24)),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Color(
                                                                0x80BFCFCE),
                                                            offset:
                                                                Offset(0, 1),
                                                            blurRadius: 4,
                                                          ),
                                                        ],
                                                      ),
                                                      child: Column(
                                                        children: [
                                                          ExtendedImage.network(
                                                            vendorInfo!.img!,
                                                            width: ScreenUtil()
                                                                .setWidth(65),
                                                            height: ScreenUtil()
                                                                .setWidth(65),
                                                            handleLoadingProgress:
                                                                true,
                                                            shape:
                                                                BoxShape.circle,
                                                            fit: BoxFit.fill,
                                                            border: Border.all(
                                                                color: Color(
                                                                    0xffBFCFCE),
                                                                width: 1.0),
                                                            cache: true,
                                                            loadStateChanged:
                                                                (ExtendedImageState
                                                                    state) {
                                                              if (state
                                                                      .extendedImageLoadState ==
                                                                  LoadState
                                                                      .failed) {
                                                                return Image.asset(
                                                                    'assets/no_photo.png');
                                                              }
                                                              return null;
                                                            },
                                                          ),
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Text(
                                                                'My nick-name: ',
                                                                style:
                                                                    TextStyle(
                                                                  color: Color(
                                                                      0xff333333),
                                                                  fontSize:
                                                                      ScreenUtil()
                                                                          .setSp(
                                                                              12),
                                                                ),
                                                              ),
                                                              Text(
                                                                '${vendorInfo!.username}',
                                                                style: TextStyle(
                                                                    color: Color(
                                                                        0xff333333),
                                                                    fontSize: ScreenUtil()
                                                                        .setSp(
                                                                            12),
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700),
                                                              ),
                                                            ],
                                                          ),
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Text(
                                                                'My location: ',
                                                                style:
                                                                    TextStyle(
                                                                  color: Color(
                                                                      0xff333333),
                                                                  fontSize:
                                                                      ScreenUtil()
                                                                          .setSp(
                                                                              12),
                                                                ),
                                                              ),
                                                              Text(
                                                                '${vendorInfo!.countryCode}',
                                                                maxLines: 2,
                                                                style: TextStyle(
                                                                    color: Color(
                                                                        0xff333333),
                                                                    fontSize: ScreenUtil()
                                                                        .setSp(
                                                                            12),
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Container(
                                                      margin: EdgeInsets.only(
                                                        top: ScreenUtil()
                                                            .setHeight(15),
                                                      ),
                                                      padding: EdgeInsets.only(
                                                          top: ScreenUtil()
                                                              .setHeight(24),
                                                          left: ScreenUtil()
                                                              .setWidth(24),
                                                          right: ScreenUtil()
                                                              .setWidth(24),
                                                          bottom: ScreenUtil()
                                                              .setHeight(24)),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Color(
                                                                0x80BFCFCE),
                                                            offset:
                                                                Offset(0, 1),
                                                            blurRadius: 4,
                                                          ),
                                                        ],
                                                      ),
                                                      child: Column(
                                                        children: [
                                                          CircularStepProgressIndicator(
                                                            totalSteps: 200,
                                                            currentStep:
                                                                (vendorInfo!.nps??0 +
                                                                        100)
                                                                    .toInt(),
                                                            stepSize: 1,
                                                            unselectedStepSize:
                                                                ScreenUtil()
                                                                    .setWidth(
                                                                        4),
                                                            selectedStepSize:
                                                                ScreenUtil()
                                                                    .setWidth(
                                                                        4),
                                                            selectedColor:
                                                                Color(
                                                                    0xff2BB473),
                                                            unselectedColor:
                                                                Color(
                                                                    0x0D6ABD92),
                                                            padding: 0,
                                                            width: ScreenUtil()
                                                                .setWidth(65),
                                                            height: ScreenUtil()
                                                                .setWidth(65),
                                                            child: Container(
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .center,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  Text(
                                                                    '${vendorInfo!.nps}',
                                                                    style: TextStyle(
                                                                        color: Color(
                                                                            0xff2BB473),
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w700,
                                                                        fontSize:
                                                                            ScreenUtil().setSp(18)),
                                                                  ),
                                                                  Text(
                                                                    'NPS',
                                                                    style: TextStyle(
                                                                        color: Color(
                                                                            0xff333333),
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w700,
                                                                        fontSize:
                                                                            ScreenUtil().setSp(10)),
                                                                  ),
                                                                ],
                                                              ),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: Color(
                                                                    0x0D6ABD92),
                                                                borderRadius: BorderRadius.all(
                                                                    Radius.circular(
                                                                        ScreenUtil()
                                                                            .setWidth(35))),
                                                              ),
                                                            ),
                                                            roundedCap:
                                                                (_, __) => true,
                                                          ),
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Text(
                                                                'My NPS is ',
                                                                style:
                                                                    TextStyle(
                                                                  color: Color(
                                                                      0xff333333),
                                                                  fontSize:
                                                                      ScreenUtil()
                                                                          .setSp(
                                                                              12),
                                                                ),
                                                              ),
                                                              Text(
                                                                '${vendorInfo!.nps}',
                                                                style: TextStyle(
                                                                    color: Color(
                                                                        0xff333333),
                                                                    fontSize: ScreenUtil()
                                                                        .setSp(
                                                                            12),
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700),
                                                              ),
                                                            ],
                                                          ),
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Text(
                                                                'I have closed ',
                                                                style:
                                                                    TextStyle(
                                                                  color: Color(
                                                                      0xff333333),
                                                                  fontSize:
                                                                      ScreenUtil()
                                                                          .setSp(
                                                                              12),
                                                                ),
                                                              ),
                                                              Text(
                                                                '${vendorInfo!.countDeal!} Deals',
                                                                style: TextStyle(
                                                                    color: Color(
                                                                        0xff333333),
                                                                    fontSize: ScreenUtil()
                                                                        .setSp(
                                                                            12),
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                            : Container()
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Visibility(
                        child: Container(
                          child: GFButton(
                            onPressed:
                                (offerItem.status == 0 || offerItem.status == 2)
                                    ? () {
                                        showDialogAccept();
                                      }
                                    : null,
                            size: ScreenUtil().setHeight(48),
                            child: Text(
                              'Accept',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: ScreenUtil().setSp(17),
                                  fontWeight: FontWeight.w500),
                            ),
                            color: Color(0xff2BB473),
                          ),
                          color: Colors.white,
                          padding: EdgeInsets.only(
                              top: ScreenUtil().setHeight(15),
                              bottom: ScreenUtil().setHeight(36),
                              right: ScreenUtil().setWidth(15),
                              left: ScreenUtil().setWidth(15)),
                        ),
                        visible: (!offerItem.isMine!),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Visibility(
                        child: Container(
                          child: GFButton(
                            onPressed: () {
                              if (offerItem.status == 1 ||
                                  offerItem.status == 3) {
                                bloc!.makeDealOffer(
                                    ActionOnOffers(offerId: offerItem.id));
                              } else {
                                goToEditOffer(context, offerItem);
                              }
                            },
                            size: ScreenUtil().setHeight(48),
                            child: Text(
                              offerItem.status == 1 || offerItem.status == 3
                                  ? 'Agree'
                                  : 'Edit',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: ScreenUtil().setSp(17),
                                  fontWeight: FontWeight.w500),
                            ),
                            color: Color(0xff2BB473),
                          ),
                          color: Colors.white,
                          padding: EdgeInsets.only(
                              top: ScreenUtil().setHeight(15),
                              bottom: ScreenUtil().setHeight(36),
                              right: ScreenUtil().setWidth(15),
                              left: ScreenUtil().setWidth(15)),
                        ),
                        visible: (offerItem.isMine!),
                      ),
                    )
                  ],
                ),
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  Widget _createTab(String text) {
    return Tab(
        child: Container(
      child: Center(
          child: Text(
        text,
        style: TextStyle(
            fontSize: ScreenUtil().setSp(13), fontWeight: FontWeight.w500),
      )),
    ));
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

  bool toBoolean(String str, [bool? strict]) {
    if (strict == true) {
      return str == '1' || str == 'true';
    }
    return str != '0' && str != 'false' && str != '';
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

  void showDialogDelete(String id) async {
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'Cancel',
            style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setWidth(17),
                fontWeight: FontWeight.w700),
          ),
        ),
        title: Column(
          children: [
            SvgPicture.asset('assets/icon_delete_request.svg'),
            Text(
              "Are you sure you want to delete the offer?",
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
        message: Text(
          "Once you confirm, all of your offer data will be permanently deleted",
          style: TextStyle(
              color: Color(0xff333333),
              fontSize: ScreenUtil().setWidth(14),
              fontWeight: FontWeight.w400),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              bloc!.deleteOffer(id);
            },
            child: Text(
              'Delete Offer',
              style: TextStyle(
                  color: Color(0xff2BB473),
                  fontSize: ScreenUtil().setWidth(17),
                  fontWeight: FontWeight.w700),
            ),
          )
        ],
      ),
    );
  }

  InputDecoration _getInputDecoration(String hintText,
      {int padding = 0,
      bool isPrice = false,
      bool isDate = false,
      bool isEnabled = true}) {
    return new InputDecoration(
      border: OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
            color: Color(0xffBFCFCE), width: ScreenUtil().setWidth(1)),
        borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
      ),
      contentPadding: EdgeInsets.only(
        right: ScreenUtil().setWidth(16.0),
        top: ScreenUtil().setWidth(8),
        bottom: ScreenUtil().setWidth(8),
        left: ScreenUtil().setWidth(16.0),
      ),
      filled: true,
      fillColor: (!isEnabled) ? Color(0xffE8EEF4) : Colors.white,
      counterStyle: TextStyle(
          fontSize: ScreenUtil().setSp(12),
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
      hintText: hintText,
      labelStyle: TextStyle(
          fontSize: ScreenUtil().setSp(16),
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
      hintStyle: TextStyle(
          fontSize: ScreenUtil().setSp(16),
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
      prefixText: isPrice ? '\$' : '',
      prefixStyle: TextStyle(
          color: Color(0xff131415),
          fontSize: ScreenUtil().setSp(16),
          fontWeight: FontWeight.w300,
          fontFamily: 'Nunito'),
      suffix: isDate
          ? SvgPicture.asset(
              'assets/icon_date_range.svg',
              fit: BoxFit.contain,
              height: ScreenUtil().setWidth(18),
              width: ScreenUtil().setWidth(18),
            )
          : null,
    );
  }

  Widget withPrice() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.only(
              left: ScreenUtil().setWidth(16),
              right: ScreenUtil().setWidth(16),
              bottom: ScreenUtil().setWidth(16),
              top: ScreenUtil().setWidth(16)),
          decoration: BoxDecoration(
            color: Color(0xffFAFCFC),
            border: Border.all(
                color: Color(0xffE8EEF4), width: ScreenUtil().setWidth(1)),
          ),
          child: Column(
            children: [
              Row(children: [
                Expanded(
                  child: Text(
                    'Offer Price:',
                    style: TextStyle(
                        color: Color(0xff333333),
                        fontSize: ScreenUtil().setSp(14),
                        fontWeight: FontWeight.w400,
                        fontFamily: 'Nunito'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '\$${offerItem.cost}',
                  style: TextStyle(
                      color: Color(0xff333333),
                      fontSize: ScreenUtil().setSp(14),
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Nunito'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ]),
              Row(children: [
                Expanded(
                  child: Text(
                    'Shipping Price:',
                    style: TextStyle(
                        color: Color(0xff333333),
                        fontSize: ScreenUtil().setSp(14),
                        fontWeight: FontWeight.w400,
                        fontFamily: 'Nunito'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '\$${offerItem.deliveryCost}',
                  style: TextStyle(
                      color: Color(0xff333333),
                      fontSize: ScreenUtil().setSp(14),
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Nunito'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ]),
              Visibility(
                child: Row(children: [
                  Expanded(
                    child: Text(
                      'Deposit Price:',
                      style: TextStyle(
                          color: Color(0xff333333),
                          fontSize: ScreenUtil().setSp(14),
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Nunito'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '\$${offerItem.deposit}',
                    style: TextStyle(
                        color: Color(0xff333333),
                        fontSize: ScreenUtil().setSp(14),
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Nunito'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ]),
                visible: offerItem.actionType == 2,
              )
            ],
          ),
        ),
        SizedBox(
          height: ScreenUtil().setHeight(10),
        ),
        Padding(
          padding: EdgeInsets.only(
            left: ScreenUtil().setWidth(16),
            right: ScreenUtil().setWidth(16),
          ),
          child: Row(children: [
            Expanded(
              child: Text(
                'Total Price:',
                style: TextStyle(
                    color: Color(0xff333333),
                    fontSize: ScreenUtil().setSp(16),
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Nunito'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SvgPicture.asset(
              'assets/icon_offers.svg',
              fit: BoxFit.cover,
              color: Color(0xff2BB473),
              width: ScreenUtil().setWidth(32),
              height: ScreenUtil().setWidth(32),
            ),
            SizedBox(
              width: ScreenUtil().setWidth(4),
            ),
            Text(
              '\$${offerItem.totalCost}',
              style: TextStyle(
                  color: Color(0xff2BB473),
                  fontSize: ScreenUtil().setSp(18),
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Nunito'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ]),
        ),
        Visibility(
          child: Container(
            padding: EdgeInsets.only(
              left: ScreenUtil().setWidth(16),
              top: ScreenUtil().setHeight(8),
              right: ScreenUtil().setWidth(16),
            ),
            child: Row(
              children: [
                GFCheckbox(
                  size: ScreenUtil().setWidth(18),
                  type: GFCheckboxType.square,
                  activeIcon:
                      SvgPicture.asset('assets/icon_selected_checkbox.svg'),
                  inactiveIcon:
                      SvgPicture.asset('assets/icon_selected_checkbox_h.svg'),
                  onChanged: (value) {
                    setState(() {
                      mIsPickup = value ? 1 : 0;
                    });
                  },
                  value: mIsPickup == 1,
                ),
                SizedBox(
                  width: ScreenUtil().setWidth(16),
                ),
                Text(
                  'Pick Up, No Delivery',
                  style: TextStyle(
                      color: Color(0xff333333),
                      fontSize: ScreenUtil().setSp(16),
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Nunito'),
                )
              ],
            ),
          ),
          visible: offerItem.isPickup == 0 &&
              offerItem.status != 3 &&
              !offerItem.isMine!,
        ),
        SizedBox(
          height: ScreenUtil().setHeight(10),
        ),
        Divider(
          color: Color(0xffE8EEF4),
          height: ScreenUtil().setHeight(1),
          thickness: ScreenUtil().setHeight(1),
        )
      ],
    );
  }

  void showDialogReject(String id, String titleOffer) async {
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            goBack(context);
            bloc!.rejectOffer(ActionOnOffers(offerId: id));
          },
          child: Text(
            'No, reject the offer',
            style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setWidth(17),
                fontWeight: FontWeight.w700),
          ),
        ),
        title: Column(
          children: [
            Text(
              "Do you want to suggest a new price?",
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
        message: Text(
          "For Offer \"$titleOffer\"",
          maxLines: 2,
          style: TextStyle(
              color: Color(0xff333333),
              fontSize: ScreenUtil().setWidth(14),
              fontWeight: FontWeight.w400),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              goBack(context);
              showDialogNewPrice(id, titleOffer);
            },
            child: Text(
              'Yes, I want',
              style: TextStyle(
                  color: Color(0xff2BB473),
                  fontSize: ScreenUtil().setWidth(17),
                  fontWeight: FontWeight.w700),
            ),
          )
        ],
      ),
    );
  }

  num newPrice = 0;

  void showDialogNewPrice(String id, String titleOffer) async {
    TextStyle fieldStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(16),
        fontWeight: FontWeight.w300,
        fontFamily: 'Nunito');

    showDialog(
      context: context,
      builder: (context) => KeyboardAwareDialog(
        // This line
        child: Padding(
          padding: EdgeInsets.all(ScreenUtil().setWidth(16)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text(
                "What new price would you like to suggest?",
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Color(0xff131415),
                    fontSize: ScreenUtil().setWidth(20),
                    fontWeight: FontWeight.w700),
              ),
              SizedBox(
                height: ScreenUtil().setHeight(8),
              ),
              Text(
                "For Offer \"$titleOffer\"",
                maxLines: 2,
                style: TextStyle(
                    color: Color(0xff333333),
                    fontSize: ScreenUtil().setWidth(14),
                    fontWeight: FontWeight.w400),
              ),
              SizedBox(
                height: ScreenUtil().setHeight(15),
              ),
              FormBuilder(
                  key: _fbKey,
                  onChanged: () {
                    setState(() {
                      newPrice = _fbKey.currentState?.fields["newPrice"]?.value;
                    });
                  },
                  autovalidateMode: AutovalidateMode.onUserInteraction,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FormBuilderTextField(
                        name: "newPrice",
                        style: fieldStyle,
                        decoration: _getInputDecoration("10", isPrice: true),
                        valueTransformer: (value) {
                          if (value != null) {
                            try {
                              return num.parse(value.toString());
                            } catch (e) {
                              return 0;
                            }
                          }
                          return 0;
                        },
                    validator: FormBuilderValidators.compose([
                          FormBuilderValidators.numeric(context),
                          FormBuilderValidators.maxLength(context,
                            20,
                            errorText:
                                sprintf(S.of(context).lessThanOrEqual, [20]),
                          ),
                        ]),
                        keyboardType:
                            TextInputType.numberWithOptions(signed: true),
                      )
                    ],
                  )),
              ButtonBar(
                children: <Widget>[
                  FlatButton(
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                          color: Color(0xff131415),
                          fontSize: ScreenUtil().setWidth(17),
                          fontWeight: FontWeight.w700),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  FlatButton(
                    child: Text(
                      'Suggest',
                      style: TextStyle(
                          color: Color(0xff2BB473),
                          fontSize: ScreenUtil().setWidth(17),
                          fontWeight: FontWeight.w700),
                    ),
                    onPressed: () {
                      if (newPrice != null && newPrice > 0) {
                        goBack(context);
                        bloc!.newPriceOffer(id, newPrice, mIsPickup == 1);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showDialogAccept() async {
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            goBack(context);
          },
          child: Text(
            'Cancel',
            style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setWidth(17),
                fontWeight: FontWeight.w700),
          ),
        ),
        title: Column(
          children: [
            Text(
              "Do you want to accept this offer?",
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
        message: Text(
          "\"${offerItem.title}\"",
          maxLines: 2,
          style: TextStyle(
              color: Color(0xff333333),
              fontSize: ScreenUtil().setWidth(14),
              fontWeight: FontWeight.w400),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              goBack(context);
              acceptOffer(offerItem.id!);
            },
            child: Text(
              'Yes, accept',
              style: TextStyle(
                  color: Color(0xff2BB473),
                  fontSize: ScreenUtil().setWidth(17),
                  fontWeight: FontWeight.w700),
            ),
          )
        ],
      ),
    );
  }
}

class _Tabs extends SliverPersistentHeaderDelegate {
  final double _size;
  final TabBar _tabBar;

  _Tabs(this._tabBar, this._size);

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return _tabBar;
  }

  @override
  double get maxExtent => _size;

  @override
  double get minExtent => _size;

  @override
  bool shouldRebuild(_Tabs oldDelegate) {
    return oldDelegate._size != _size;
  }
}
