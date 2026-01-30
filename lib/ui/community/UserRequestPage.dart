import 'dart:convert';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart'
    hide NestedScrollView, NestedScrollViewState;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    hide NestedScrollView, NestedScrollViewState;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:loading_more_list/loading_more_list.dart';
import 'package:step_progress_indicator/step_progress_indicator.dart';

import 'package:theme_provider/theme_provider.dart';
import 'dart:ui';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/ui/request/EditRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/my_request_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'dart:ui' as ui;

class UserRequestPage extends StatefulWidget {
  final MemberItem memberItem;
final String communityId;
  const UserRequestPage({Key? key, required this.memberItem, required this.communityId}) : super(key: key);

  @override
  _UserRequestState createState() => _UserRequestState(memberItem);
}

class _UserRequestState
    extends WidgetSate<UserRequestPage, MyRequestBloc> {
  static double avatarMaximumRadius = 40.0;
  static double avatarMinimumRadius = 15.0;
  double avatarRadius = avatarMaximumRadius;

  double translate = -avatarMaximumRadius;
  bool isExpanded = true;
  double offset = 0.0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<NestedScrollViewState> _key =
      GlobalKey<NestedScrollViewState>();
  final MemberItem memberItem;
  late int page;
  List<RequestItem> requestList = [];
  late UserProfile userProfile;
  int totalRequest = 0;


  _UserRequestState(this.memberItem);

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is UsersRequest) {
        setState(() {
          if (page == 1) {
            requestList = data.publicRequestResponse.dataList!;
          } else {
            requestList.addAll(data.publicRequestResponse.dataList!);
          }
          page++;
          totalRequest = data.publicRequestResponse.totalItems!;
        });
      }
         else if (data is Profile) {
        setState(() {
          userProfile = data.userProfile;
        });
      } else if (data is LeaveCommunitySuccess) {
        Navigator.pop(context);
      } else if (data is DeleteCommunitySuccess) {
        Navigator.pop(context);
      }
    });

    page = 1;
    bloc!.getProfile();
    bloc!.getUsersRequest(widget.communityId, memberItem.id!, page);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double expandedHeader = ScreenUtil().setWidth(1);
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double pinnedHeaderHeight =
        //statusBar height
        kToolbarHeight + ScreenUtil().setWidth(40);
    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.white,
        body: StreamBuilder(
            stream: bloc!.streamController.stream,
            builder: (context, AsyncSnapshot<AppState> snapshot) {
              return ModalProgressHUD(
                  color: Colors.white,
                  opacity: 0.8,
                  progressIndicator: LoadingWidget(),
                  child: DefaultTabController(
                    length: 1,
                    child: NestedScrollView(
                      key: _key,
                      headerSliverBuilder: (context, value) {
                        return [
                          SliverAppBar(
                            expandedHeight: expandedHeader,
                            backgroundColor: Colors.white,
                            elevation: 0.0,
                            shadowColor: Colors.white,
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
                                    child: Stack(
                                      children: [
                                        Container(
                                          alignment: Alignment
                                              .bottomCenter,
                                          height: ScreenUtil()
                                              .setWidth(40),
                                          decoration:
                                          BoxDecoration(
                                            color: Colors
                                                .transparent,
                                          ),
                                        ),
                                        Positioned(
                                          child: Container(
                                            alignment: Alignment
                                                .bottomCenter,
                                            height: ScreenUtil()
                                                .setWidth(24),
                                            width:
                                            double.infinity,
                                            decoration:
                                            BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.only(
                                                  topRight: Radius.circular(
                                                      ScreenUtil()
                                                          .setWidth(
                                                          15)),
                                                  topLeft: Radius.circular(
                                                      ScreenUtil()
                                                          .setWidth(
                                                          15))),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Color(
                                                      0xffffffff),
                                                  offset: Offset(
                                                      0, 4),
                                                  blurRadius: 8,
                                                ),
                                              ],
                                            ),
                                          ),
                                          bottom: 0,
                                          right: 0,
                                          left: 0,
                                        ),
                                        Positioned(
                                          child: Container(
                                            width: ScreenUtil()
                                                .setWidth(32),
                                            height: ScreenUtil()
                                                .setWidth(32),
                                            alignment:
                                            Alignment.center,

                                            decoration:
                                            BoxDecoration(
                                                shape: BoxShape
                                                    .circle,
                                                color: Colors
                                                    .white),
                                          ),
                                          top: 0,
                                          right: 0,
                                          left: 0,
                                        )
                                      ],
                                    )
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
                                  CommunityHeader(context),
                                ],
                              ),
                            ),
                          ),
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: _CommunityTabs(
                              TabBar(
                                isScrollable: true,
                                labelStyle: TextStyle(
                                    fontSize: ScreenUtil().setSp(13),
                                    fontWeight: FontWeight.w700),
                                indicatorColor: Color(0xff2BB473),
                                labelColor: Color(0xff131415),
                                unselectedLabelColor: Color(0xffBFCFCE),
                                tabs: <Widget>[
                                  Tab(
                                    text: "Requests ($totalRequest)",
                                  ),

                                ],
                              ),
                              ScreenUtil().setWidth(40),
                            ),
                          ),
                        ];
                      },
                      //1.[pinned sliver header issue](https://github.com/flutter/flutter/issues/22393)
                      // pinnedHeaderSliverHeightBuilder: () {
                      //   return pinnedHeaderHeight;
                      // },
                      // //2.[inner scrollables in tabview sync issue](https://github.com/flutter/flutter/issues/21868)
                      // innerScrollPositionKeyBuilder: () {
                      //   String index = 'Tab';
                      //   index += 0.toString();
                      //   return Key(index);
                      // },
                      body: Column(
                        children: <Widget>[
                          Expanded(
                            child: TabBarView(
                              children: <Widget>[
                                requestList.isEmpty
                                    ? emptyList()
                                    : GlowNotificationWidget(
                                        //Key('request'),
                                        ListView.builder(
                                          physics:
                                              AlwaysScrollableScrollPhysics(),
                                          itemCount: calculateListItemCount(
                                              requestList, snapshot),
                                          padding: EdgeInsets.only(
                                              top: ScreenUtil().setHeight(4)),
                                          shrinkWrap: true,
                                          itemBuilder: (context, index) {
                                            return index >= requestList.length
                                                ? _buildLoaderListItem()
                                                : _buildDataListItem(
                                                    requestList[index]);
                                          },
                                        )),

                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  inAsyncCall: ((!snapshot.hasData) ||
                      snapshot.hasData && snapshot.data is Loading));
            }),
      ),
    );
  }

  Widget CommunityHeader(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              height: ScreenUtil().setHeight(206),
              padding: EdgeInsets.only(
                  top: ScreenUtil().setHeight(20),
                  left: ScreenUtil().setWidth(24),
                  right: ScreenUtil().setWidth(24),
                  bottom: ScreenUtil().setHeight(12)),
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
                crossAxisAlignment:
                CrossAxisAlignment.center,
                children: <Widget>[
                  Stack(
                    children: [
                      memberItem.img!.contains(".svg")
                          ? SvgPicture.network(
                        memberItem.img!,
                        width: ScreenUtil()
                            .setWidth(80),
                        height: ScreenUtil()
                            .setWidth(80),
                        fit: BoxFit.fill,
                      )
                          : ExtendedImage.network(
                        memberItem.img!=null?memberItem.img!:"http",
                        width:
                        ScreenUtil().setWidth(80),
                        height:
                        ScreenUtil().setWidth(80),
                        handleLoadingProgress: true,
                        shape: BoxShape.circle,
                        fit: BoxFit.fill,
                        border: Border.all(
                            color: Color(0xffBFCFCE),
                            width: 1.0),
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

                    ],
                  ),
                  SizedBox(
                    width: ScreenUtil().setWidth(24),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          (memberItem.type == 0)
                              ? '${memberItem.firstName} ${memberItem.lastName}'
                              : (memberItem.type == 1
                              ? '${memberItem.name}'
                              : "${memberItem.name}"),
                          style: TextStyle(
                              color: Color(0xff131415),
                              fontSize: ScreenUtil()
                                  .setSp(17),
                              fontWeight:
                              FontWeight.w700),
                        ),
                        line("Country: ", memberItem.country!),
                        SizedBox(
                          height: ScreenUtil()
                              .setHeight(12),
                        ),

                      ],
                    ),
                  )
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(
                  top: ScreenUtil().setHeight(24)),
              padding: EdgeInsets.all(
                  ScreenUtil().setWidth(15)),

            ),


          ],
        ),
        Positioned(
          child: Container(
            padding: EdgeInsets.only(
                right: ScreenUtil().setWidth(24),
                left: ScreenUtil().setWidth(24)),
            width: (ScreenUtil().setWidth(346)),
            height: ScreenUtil().setWidth(92),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(
                  Radius.circular(
                      ScreenUtil().setWidth(4))),
              boxShadow: [
                BoxShadow(
                  color: Color(0xffFAFCFC),
                  offset: Offset(0, 2),
                  blurRadius: 4,
                ),
                BoxShadow(
                  color: Color(0x80BFCFCE),
                  offset: Offset(0, 2),
                  blurRadius: 4,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Row(
              children: [
                Expanded(
                    child: Column(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Text(
                              'My NPS is ',
                              style: TextStyle(
                                color: Color(0xff131415),
                                fontSize:
                                ScreenUtil().setSp(12),
                              ),
                            ),
                            Text(
                              '${memberItem.nps!}',
                              style: TextStyle(
                                  color: Color(0xff131415),
                                  fontSize: ScreenUtil()
                                      .setSp(12),
                                  fontWeight:
                                  FontWeight.w700),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'I have closed ',
                              style: TextStyle(
                                color: Color(0xff131415),
                                fontSize:
                                ScreenUtil().setSp(12),
                              ),
                            ),
                            Text(
                              '${memberItem.countDeal!} Deals',
                              style: TextStyle(
                                  color: Color(0xff131415),
                                  fontSize: ScreenUtil()
                                      .setSp(12),
                                  fontWeight:
                                  FontWeight.w700),
                            ),
                          ],
                        ),
                      ],
                    )),
                CircularStepProgressIndicator(
                  totalSteps: 200,
                  currentStep: (memberItem.nps! + 100).toInt(),
                  stepSize: 1,
                  unselectedStepSize:
                  ScreenUtil().setWidth(4),
                  selectedStepSize:
                  ScreenUtil().setWidth(4),
                  selectedColor: Color(0xff2BB473),
                  unselectedColor: Color(0x0D6ABD92),
                  padding: 0,
                  width: ScreenUtil().setWidth(70),
                  height: ScreenUtil().setWidth(70),
                  child: Container(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.center,
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        Text(
                          '${memberItem.nps!}',
                          style: TextStyle(
                              color: Color(0xff2BB473),
                              fontWeight:
                              FontWeight.w700,
                              fontSize: ScreenUtil()
                                  .setSp(18)),
                        ),
                        Text(
                          'NPS',
                          style: TextStyle(
                              color: Color(0xff333333),
                              fontWeight:
                              FontWeight.w700,
                              fontSize: ScreenUtil()
                                  .setSp(10)),
                        ),
                      ],
                    ),
                    decoration: BoxDecoration(
                      color: Color(0x0D6ABD92),
                      borderRadius: BorderRadius.all(
                          Radius.circular(ScreenUtil()
                              .setWidth(35))),
                    ),
                  ),
                  roundedCap: (_, __) => true,
                ),
              ],
            ),
          ),
          top: ScreenUtil().setHeight(160),
        )
      ],
    );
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


  int calculateListItemCount(
      List<RequestItem> requestList, AsyncSnapshot<AppState> snapshot) {
    if (!(snapshot.data is Loading)) {
      return requestList.length;
    } else {
      // + 1 for the loading indicator
      return requestList.length + 1;
    }
  }

  int calculateListMember(
      List<MemberItem> memberList, AsyncSnapshot<AppState> snapshot) {
    if (!(snapshot.data is Loading)) {
      return memberList.length;
    } else {
      // + 1 for the loading indicator
      return memberList.length + 1;
    }
  }

  int calculateListItemCountUsers(
      List<UserRequestData> requestList, AsyncSnapshot<AppState> snapshot) {
    if (!(snapshot.data is Loading)) {
      return requestList.length;
    } else {
      // + 1 for the loading indicator
      return requestList.length + 1;
    }
  }

  Widget _buildLoaderListItem() {
    return Center(
      child: CircularProgressIndicator(),
    );
  }

  void showDialogDeleteCommunity(String id) async {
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
            Icon(
              Icons.delete_outline,
              size: ScreenUtil().setWidth(40),
              color: Color(0xffF46767),
            ),
            Text(
              'Do you want to delete your community?',
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              bloc!.deleteCommunity(id);
              Navigator.pop(context);
            },
            child: Text(
              'Delete community',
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

  Widget _buildDataListItem(RequestItem requestItem) {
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
        height: ScreenUtil().setWidth(206),
        margin: EdgeInsets.only(
            top: ScreenUtil().setHeight(8),
            bottom: ScreenUtil().setHeight(8),
            left: ScreenUtil().setWidth(16),
            right: ScreenUtil().setWidth(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            getViewRequest(requestItem),
            Divider(
              thickness: ScreenUtil().setWidth(1),
              height: ScreenUtil().setWidth(1),
              color: Color(0xffE8EEF4),
            ),
            Expanded(
              child: Container(
                alignment: Alignment.center,
                child: Text(
                  userProfile.id! == requestItem.userId
                      ? "You received ${requestItem.countOffers} " +
                          ((requestItem.offerCount! > 1) ? "offers" : "offer")
                      : 'You made ${requestItem.countOffers} ' +
                          ((requestItem.countOffers! > 1) ? "offers" : "offer"),
                  style: TextStyle(
                      color: Color(0xff2A6E91),
                      fontSize: ScreenUtil().setSp(12)),
                ),
              ),
            )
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
        goToDetailRequests(context, requestItem);
      },
    );
  }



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
    return Row(crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '$title',
          style: titleStyle,
        ),
        Text(
          '$text',
          style: textStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        )
      ],
    );
  }

  void showDialogDecline(ApplyDeclineUser applyDeclineUser) async {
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
            Icon(
              Icons.cancel,
              size: ScreenUtil().setWidth(40),
              color: Color(0xffF46767),
            ),
            Text(
              'Do you want to reject user?',
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              bloc!.userDecline(applyDeclineUser);
            },
            child: Text(
              'Reject',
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

  bool toBoolean(String str, [bool? strict]) {
    if (strict == true) {
      return str == '1' || str == 'true';
    }
    return str != '0' && str != 'false' && str != '';
  }

  goToEditRequest(BuildContext context, RequestItem requestItem) async {
    EditRequest editRequest = EditRequest(
      id: requestItem.id,
      title: requestItem.title,
      actionType: requestItem.actionType,
      brand: requestItem.brand,
      categoryId: requestItem.categoryId,
      description: requestItem.description,
      endTime: requestItem.endTime,
      isNew: requestItem.isNew,
      // latitude: requestItem.latitude,
      listingType: requestItem.listingType,
      // longitude: requestItem.longitude,
      //postcode: requestItem.location,
      // priceMax: requestItem.priceMax,
      //priceMin: requestItem.priceMin,
      startTime: requestItem.startTime,
      //  images: requestItem.images
    );
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: EditRequestPage(
                editRequest: editRequest,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        page = 1;
       // bloc.getCommunityListRequestPage(community.id, page);
      }
    }
  }

  void showDialogLeaveCommunity(
    String id,
  ) async {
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
            Icon(
              Icons.exit_to_app,
              size: ScreenUtil().setWidth(40),
              color: Color(0xff2A6E91),
            ),
            Text(
              'Do you want to leave this community?',
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              bloc!.leaveCommunity(id);
              Navigator.pop(context);
            },
            child: Text(
              'Leave community',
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

class _CommunityTabs extends SliverPersistentHeaderDelegate {
  final double _size;
  final TabBar _tabBar;

  _CommunityTabs(this._tabBar, this._size);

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
  bool shouldRebuild(_CommunityTabs oldDelegate) {
    return oldDelegate._size != _size;
  }
}

class Tweet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
