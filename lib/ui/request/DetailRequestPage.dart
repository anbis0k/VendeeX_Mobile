import 'dart:ui';
import 'dart:ui' as ui;
import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/cupertino.dart'
    hide NestedScrollView, NestedScrollViewState;
import 'package:flutter/material.dart'
    hide NestedScrollView, NestedScrollViewState;
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:extended_image/extended_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';
import 'package:loading_more_list/loading_more_list.dart';

import 'package:share/share.dart';
import 'package:step_progress_indicator/step_progress_indicator.dart';
import 'package:styled_text/styled_text.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/contants.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/ui/offers/CreateOfferPage.dart';
import 'package:vendeex_mobile_app/ui/offers/DetailOfferPage.dart';
import 'package:vendeex_mobile_app/ui/request/EditRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/my_request_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class DetailRequestPage extends StatefulWidget {
  final RequestItem requestItem;

  const DetailRequestPage({
    Key? key,
    required this.requestItem,
  }) : super(key: key);

  @override
  _DetailRequestState createState() => _DetailRequestState(requestItem);
}

class _DetailRequestState extends WidgetSate<DetailRequestPage, MyRequestBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<ExtendedNestedScrollViewState> _key =
      GlobalKey<ExtendedNestedScrollViewState>();
  final _scrollController = ScrollController();

  List<OfferItem> offersList = [];

  late final RequestItem requestItem;
  UserProfile? userProfile;
  UserProfile? requestUserInfo;
  late TabController tabController;
  String namesCategory = '';

  _DetailRequestState(
    this.requestItem,
  );

  _onShare(BuildContext context) async {
    final RenderBox box = context.findRenderObject() as RenderBox;
    await Share.share("${Constants.urlShareRequest}${requestItem.id}/details",
        subject: 'Look what I found!',
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size);
  }

  goToCreateOffer(BuildContext context, RequestItem requestItem) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: CreateOfferPage(
                requestItem: requestItem,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        if (requestItem.offerCount! > 0) {
          bloc!.getRequestsOffers(requestItem.id!);
        } else {
          offersList = [];
        }
      }
    }
  }

  goToEditRequest(BuildContext context, RequestItem requestItem) async {
    EditRequest editRequest = EditRequest.fromRequestItem(requestItem);
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: EditRequestPage(
                editRequest: editRequest,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {}
    }
  }

  goToDetailOffer(BuildContext context, OfferItem offerItem) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: DetailOfferPage(
                offerItem: offerItem,
              ))),
    );
    if (requestItem.offerCount! > 0) {
      bloc!.getRequestsOffers(requestItem.id!);
    } else {
      offersList = [];
    }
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
      } else if (data is OffersList) {
        setState(() {
          offersList = data.list;
        });
      } else if (data is CategoryNames) {
        setState(() {
          namesCategory = data.names;
        });
      } else if (data is RequestUserInfo) {
        setState(() {
          requestUserInfo = data.userProfile;
        });
      } else if (data is Success) {
        goToHome(context, page: 1);
      }
    });
    bloc!.getProfile();
    bloc!.getCategoryNames(requestItem.categoryId!, requestItem.subCategoryId!);
    if (requestItem.offerCount! > 0) {
      bloc!.getRequestsOffers(requestItem.id!);
    } else {
      offersList = [];
    }
    tabController = TabController(length: 3, vsync: this);
    bloc!.getUserInfo(requestItem.userId!);
    super.initState();
  }

  goBack(BuildContext context) {
    Navigator.pop(context);
  }

  deleteFunction(String idRequest) {
    bloc!.deleteRequest(idRequest);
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
                    DefaultTabController(
                      length: 3,
                      child: ExtendedNestedScrollView(
                        key: _key,
                        headerSliverBuilder: (context, value) {
                          return [
                            SliverAppBar(
                              expandedHeight: expandedHeader,
                              backgroundColor: Colors.white,
                              elevation: 0.0,
                              shadowColor: Colors.white,
                              title: Text(requestItem.title!),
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
                                      child: (requestItem.images!.length > 0)
                                          ? GFCarousel(
                                              activeIndicator: primary,
                                              passiveIndicator: Colors.grey,
                                              enableInfiniteScroll:
                                                  requestItem.images!.length >
                                                      0,
                                              initialPage:
                                                  requestItem.images!.length > 1
                                                      ? 2
                                                      : 0,
                                              pagination: true,
                                              viewportFraction: 1.0,
                                              height: expandedHeader,
                                              pagerSize:
                                                  ScreenUtil().setWidth(8),
                                              items: requestItem.images!.map(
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
                                                                            .setWidth(90)),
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
                                              requestItem.placeholder!,
                                              height: expandedHeader,
                                              fit: BoxFit.fitWidth,
                                            ),
                                    ),
                                  )),
                              actions: [
                                IconButton(
                                    icon: Icon(
                                      Icons.share,
                                      color: Colors.black,
                                    ),
                                    onPressed: () {
                                      _onShare(context);
                                    }),
                              ],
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
                                      padding: EdgeInsets.only(
                                          left: ScreenUtil().setWidth(16),
                                          right: ScreenUtil().setWidth(16),
                                          bottom: ScreenUtil().setWidth(16),
                                          top: ScreenUtil().setWidth(6)),
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            height: ScreenUtil().setHeight(16),
                                          ),
                                          Text(
                                            requestItem.title!,
                                            style: TextStyle(
                                                color: Color(0xff2A6E91),
                                                fontSize:
                                                    ScreenUtil().setSp(28),
                                                fontFamily: 'Nunito',
                                                fontWeight: FontWeight.w700),
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(16),
                                          ),
                                          Row(children: [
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
                                            Expanded(child: Text(
                                              '\$${requestItem.priceMin} - \$${requestItem.priceMax}',
                                              style: TextStyle(
                                                  color: Color(0xff333333),
                                                  fontSize:
                                                  ScreenUtil().setSp(18),
                                                  fontWeight: FontWeight.w700,
                                                  fontFamily: 'Nunito'),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),),
                                            Text(
                                              'Item count: ${requestItem.itemCount}',
                                              style: TextStyle(
                                                  color: Color(0xff333333),
                                                  fontSize:
                                                  ScreenUtil().setSp(16),
                                                  fontWeight: FontWeight.w400,
                                                  fontFamily: 'Nunito'),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ]),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(16),
                                          ),
                                          Text(
                                            requestItem.description!,
                                            style: TextStyle(
                                                color: Color(0xff333333),
                                                fontSize:
                                                    ScreenUtil().setSp(16),
                                                fontWeight: FontWeight.w300,
                                                fontFamily: 'Nunito'),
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
                                    _createTab("Member Info"),
                                    _createTab(
                                        "Offers ${requestItem.countOffers}"),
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
                                    padding: EdgeInsets.only(
                                        top: ScreenUtil().setWidth(8),
                                        left: ScreenUtil().setWidth(15),
                                        right: ScreenUtil().setWidth(15)),
                                    child: Column(
                                      children: [
                                        Flexible(
                                            child: ListView(
                                          children: [
                                            line('assets/icon_buy.svg',
                                                'I want to <b>${actionTypeOptions[requestItem.actionType!].name}</b> this item'),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            line(
                                                'assets/icon_condition.svg',
                                                'Item Condition: <b>${requestItem.isNew == 1 ? "New" : requestItem.isNew == 2 ? "Used" : "No preference"}</b>'),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            line('assets/icon_date_range.svg',
                                                'I’m waiting for your offers <br/>from <b>${DateFormat('dd MMM yyyy').format(DateTime.parse(requestItem.startTime!))}</b> till <b>${DateFormat('dd MMM yyyy').format(DateTime.parse(requestItem.endTime!))}</b>'),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            line('assets/icon_request.svg',
                                                'Request Type: <b>${listingTypeOptions[requestItem.listingType!].name}</b>'),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            line('assets/icon_category.svg',
                                                'Product Category: <b>$namesCategory</b>'),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            line('assets/icon_location.svg',
                                                'I’m waiting for it in <b>${requestItem.location}</b>'),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            if (requestItem.brand != null)
                                              line('assets/icon_brand.svg',
                                                  'Preference brand: <b>${requestItem.brand}</b>'),
                                          ],
                                        )),
                                        (userProfile!=null&&(userProfile!.id! !=
                                                requestItem.userId!))
                                            ? Flexible(
                                                child: Container(
                                                margin: EdgeInsets.only(
                                                  top: ScreenUtil()
                                                      .setHeight(24),
                                                ),
                                                width: double.infinity,
                                                child: Column(
                                                  children: [
                                                    GFButton(
                                                      onPressed: () {
                                                        goToReport(context,
                                                            report: Report(
                                                                title:
                                                                    "Request ${requestItem.title} - Insufficient content",
                                                                id: requestItem
                                                                    .id,
                                                                email:
                                                                    userProfile!
                                                                        .email,
                                                                type: 1,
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
                                              ))
                                            : Container(),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    child: ListView(
                                      children: [
                                        requestUserInfo != null
                                            ? Container(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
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
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          requestUserInfo!.img!
                                                                  .contains(
                                                                      ".svg")
                                                              ? SvgPicture
                                                                  .network(
                                                                  requestUserInfo!
                                                                      .img!,
                                                                  width: ScreenUtil()
                                                                      .setWidth(
                                                                          65),
                                                                  height: ScreenUtil()
                                                                      .setWidth(
                                                                          65),
                                                                  fit: BoxFit
                                                                      .fill,
                                                                )
                                                              : ExtendedImage
                                                                  .network(
                                                                  requestUserInfo!
                                                                      .img!,
                                                                  width: ScreenUtil()
                                                                      .setWidth(
                                                                          65),
                                                                  height: ScreenUtil()
                                                                      .setWidth(
                                                                          65),
                                                                  handleLoadingProgress:
                                                                      true,
                                                                  shape: BoxShape
                                                                      .circle,
                                                                  fit: BoxFit
                                                                      .fill,
                                                                  border: Border.all(
                                                                      color: Color(
                                                                          0xffBFCFCE),
                                                                      width:
                                                                          1.0),
                                                                  cache: true,
                                                                  loadStateChanged:
                                                                      (ExtendedImageState
                                                                          state) {
                                                                    if (state
                                                                            .extendedImageLoadState ==
                                                                        LoadState
                                                                            .failed) {
                                                                      return Image
                                                                          .asset(
                                                                              'assets/no_photo.png');
                                                                    }
                                                                    return null;
                                                                  },
                                                                ),
                                                          SizedBox(
                                                            width: ScreenUtil()
                                                                .setWidth(16),
                                                          ),
                                                          Expanded(
                                                              child: (requestUserInfo!
                                                                          .type ==
                                                                      0)
                                                                  ? Column(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Row(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.start,
                                                                          children: [
                                                                            Text(
                                                                              (userProfile!.id! != requestItem.userId!) ? 'Member nick-name: ' : 'My nick-name: ',
                                                                              style: TextStyle(
                                                                                color: Color(0xff333333),
                                                                                fontSize: ScreenUtil().setSp(12),
                                                                              ),
                                                                            ),
                                                                            Text(
                                                                              '${requestUserInfo!.username}',
                                                                              style: TextStyle(color: Color(0xff333333), fontSize: ScreenUtil().setSp(12), fontWeight: FontWeight.w700),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                          height:
                                                                              ScreenUtil().setHeight(8),
                                                                        ),
                                                                        Row(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.start,
                                                                          children: [
                                                                            Text(
                                                                              (userProfile!.id! != requestItem.userId!) ? 'Member location: ' : 'My location: ',
                                                                              style: TextStyle(
                                                                                color: Color(0xff333333),
                                                                                fontSize: ScreenUtil().setSp(12),
                                                                              ),
                                                                            ),
                                                                            Text(
                                                                              '${requestUserInfo!.countryCode}',
                                                                              style: TextStyle(color: Color(0xff333333), fontSize: ScreenUtil().setSp(12), fontWeight: FontWeight.w700),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    )
                                                                  : Column(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Row(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.start,
                                                                          children: [
                                                                            RichText(
                                                                              textAlign: TextAlign.center,
                                                                              text: TextSpan(
                                                                                text: (requestUserInfo!.type == 1) ? "Business Name: " : "Charity Name: ",
                                                                                style: TextStyle(
                                                                                  color: Color(0xff333333),
                                                                                  fontSize: ScreenUtil().setSp(12),
                                                                                ),
                                                                                children: <TextSpan>[
                                                                                  TextSpan(
                                                                                    text: requestUserInfo!.name,
                                                                                    style: TextStyle(color: Color(0xff333333), fontSize: ScreenUtil().setSp(12), fontWeight: FontWeight.w700),
                                                                                  )
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                          height:
                                                                              ScreenUtil().setHeight(8),
                                                                        ),
                                                                        Row(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.start,
                                                                          children: [
                                                                            RichText(
                                                                              textAlign: TextAlign.center,
                                                                              text: TextSpan(
                                                                                text: "Address: ",
                                                                                style: TextStyle(
                                                                                  color: Color(0xff333333),
                                                                                  fontSize: ScreenUtil().setSp(12),
                                                                                ),
                                                                                children: <TextSpan>[
                                                                                  TextSpan(
                                                                                    text: requestUserInfo!.address,
                                                                                    style: TextStyle(color: Color(0xff333333), fontSize: ScreenUtil().setSp(12), fontWeight: FontWeight.w700),
                                                                                  )
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                          height:
                                                                              ScreenUtil().setHeight(8),
                                                                        ),
                                                                        Row(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.start,
                                                                          children: [
                                                                            RichText(
                                                                              textAlign: TextAlign.center,
                                                                              text: TextSpan(
                                                                                text: "Telephone Number: ",
                                                                                style: TextStyle(
                                                                                  color: Color(0xff333333),
                                                                                  fontSize: ScreenUtil().setSp(12),
                                                                                ),
                                                                                children: <TextSpan>[
                                                                                  TextSpan(
                                                                                    text: requestUserInfo!.infoPhone,
                                                                                    style: TextStyle(color: Color(0xff333333), fontSize: ScreenUtil().setSp(12), fontWeight: FontWeight.w700),
                                                                                  )
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                          height:
                                                                              ScreenUtil().setHeight(8),
                                                                        ),
                                                                        Row(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.start,
                                                                          children: [
                                                                            RichText(
                                                                              textAlign: TextAlign.center,
                                                                              text: TextSpan(
                                                                                text: "E-mail: ",
                                                                                style: TextStyle(
                                                                                  color: Color(0xff333333),
                                                                                  fontSize: ScreenUtil().setSp(12),
                                                                                ),
                                                                                children: <TextSpan>[
                                                                                  TextSpan(
                                                                                    text: requestUserInfo!.infoEmail,
                                                                                    style: TextStyle(color: Color(0xff333333), fontSize: ScreenUtil().setSp(12), fontWeight: FontWeight.w700),
                                                                                  )
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    )),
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
                                                      child: Row(
                                                        children: [
                                                          CircularStepProgressIndicator(
                                                            totalSteps: 200,
                                                            currentStep:
                                                                (requestUserInfo!
                                                                            .nps ??
                                                                        0 + 100)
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
                                                                    '${requestUserInfo!.nps}',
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
                                                          SizedBox(
                                                            width: ScreenUtil()
                                                                .setWidth(16),
                                                          ),
                                                          Expanded(
                                                            child: Column(
                                                              children: [
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Text(
                                                                      (userProfile!=null&&userProfile!.id! ==
                                                                              requestItem.userId!)
                                                                          ? 'My NPS is '
                                                                          : "Member NPS is ",
                                                                      style:
                                                                          TextStyle(
                                                                        color: Color(
                                                                            0xff333333),
                                                                        fontSize:
                                                                            ScreenUtil().setSp(12),
                                                                      ),
                                                                    ),
                                                                    Text(
                                                                      '${requestUserInfo!.nps}',
                                                                      style: TextStyle(
                                                                          color: Color(
                                                                              0xff333333),
                                                                          fontSize: ScreenUtil().setSp(
                                                                              12),
                                                                          fontWeight:
                                                                              FontWeight.w700),
                                                                    ),
                                                                  ],
                                                                ),
                                                                SizedBox(
                                                                  height: ScreenUtil()
                                                                      .setHeight(
                                                                          8),
                                                                ),
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Text(
                                                                      (userProfile!=null&&userProfile!.id! ==
                                                                              requestItem.userId)
                                                                          ? 'I have closed '
                                                                          : "Have closed ",
                                                                      style:
                                                                          TextStyle(
                                                                        color: Color(
                                                                            0xff333333),
                                                                        fontSize:
                                                                            ScreenUtil().setSp(12),
                                                                      ),
                                                                    ),
                                                                    Text(
                                                                      '${requestUserInfo!.countDeal!} Deals',
                                                                      style: TextStyle(
                                                                          color: Color(
                                                                              0xff333333),
                                                                          fontSize: ScreenUtil().setSp(
                                                                              12),
                                                                          fontWeight:
                                                                              FontWeight.w700),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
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
                                  Container(
                                    padding: EdgeInsets.all(
                                        ScreenUtil().setWidth(16)),
                                    child: offersList.isEmpty
                                        ? emptyList()
                                        : GlowNotificationWidget(
                                            //Key('ofers'),
                                            ListView.builder(
                                            physics:
                                                AlwaysScrollableScrollPhysics(),
                                            itemCount: offersList.length,
                                            padding: EdgeInsets.only(
                                                top: ScreenUtil().setHeight(4),
                                                bottom: ScreenUtil()
                                                    .setHeight(162)),
                                            shrinkWrap: true,
                                            itemBuilder: (context, index) {
                                              return _buildDataListItem(
                                                  offersList[index]);
                                            },
                                          )),
                                  ),
                                ],
                              ),
                            ),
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
                            onPressed: () {
                              goToCreateOffer(context, requestItem);
                            },
                            size: ScreenUtil().setHeight(48),
                            child: Text(
                              'Offer',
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
                        visible: (userProfile!=null&&userProfile!.id! != requestItem.userId),
                      ),
                    ),
                    Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Column(
                          children: [
                            Visibility(
                              child: Container(
                                width: double.infinity,
                                child: GFButton(
                                  onPressed: () {
                                    showDialogDeleteRequest(requestItem.id!);
                                  },
                                  size: ScreenUtil().setHeight(48),
                                  child: Text(
                                    'Delete',
                                    style: TextStyle(
                                        color: Color(0xff6C757D),
                                        fontSize: ScreenUtil().setSp(17),
                                        fontWeight: FontWeight.w500),
                                  ),
                                  color: Colors.transparent,
                                ),
                                padding: EdgeInsets.only(
                                    top: ScreenUtil().setHeight(15),
                                    right: ScreenUtil().setWidth(15),
                                    left: ScreenUtil().setWidth(15)),
                                color: Colors.white,
                              ),
                              visible: (userProfile!=null&&userProfile!.id! == requestItem.userId &&
                                  !requestItem.isOffer!),
                            ),
                            Visibility(
                              child: Container(
                                width: double.infinity,
                                child: GFButton(
                                  onPressed: () {
                                    goToEditRequest(context, requestItem);
                                  },
                                  size: ScreenUtil().setHeight(48),
                                  child: Text(
                                    'Edit',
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
                              visible: (userProfile!=null&&userProfile!.id! == requestItem.userId),
                            ),
                          ],
                        ))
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

  int calculateListItemCount(
      List<OfferItem> offerstList, AsyncSnapshot<AppState> snapshot) {
    if (!(snapshot.data is Loading)) {
      return offersList.length;
    } else {
      // + 1 for the loading indicator
      return offersList.length + 1;
    }
  }

  Widget _buildLoaderListItem() {
    return Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildDataListItem(OfferItem offerItem) {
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
    return InkWell(
      child: Container(
        height: ScreenUtil().setWidth(178),
        margin: EdgeInsets.only(
          top: ScreenUtil().setHeight(8),
          bottom: ScreenUtil().setHeight(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            getViewOffer(offerItem),
          ],
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.all(Radius.circular(ScreenUtil().setWidth(2))),
          boxShadow: [
            BoxShadow(
              color: Color(0xffE8EEF4),
              offset: Offset(0, 2),
              blurRadius: 2,
            ),
          ],
        ),
      ),
      onTap: () {
        goToDetailOffer(context, offerItem);
      },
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

  void showDialogDeleteRequest(String id) async {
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
            SvgPicture.asset(
              'assets/icon_delete_request_dialog.svg',
            ),
            Text(
              'Are you sure you want to delete the request?',
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        message: Text(
          'Once you confirm, all of your request data will be permanently deleted',
          style: TextStyle(
            color: Color(0xff333333),
            fontSize: ScreenUtil().setWidth(14),
          ),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              deleteFunction(id);
            },
            child: Text(
              'Delete Request',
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
