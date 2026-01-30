import 'package:extended_image/extended_image.dart';
import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart'
    as extended;
import 'package:flutter/cupertino.dart'
    hide NestedScrollView, NestedScrollViewState;
import 'package:flutter/material.dart'
    hide NestedScrollView, NestedScrollViewState;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';
import 'package:loading_more_list/loading_more_list.dart';

import 'package:share/share.dart';
import 'package:theme_provider/theme_provider.dart';
import 'dart:ui';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/contants.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/ui/community/UserRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/AddRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/EditRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/my_request_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'dart:ui' as ui;

import 'package:vendeex_mobile_app/utils/styles.dart';

class DetailCommunityPage extends StatefulWidget {
  final Community community;

  const DetailCommunityPage({Key? key, required this.community})
      : super(key: key);

  @override
  _CommunityRequestState createState() => _CommunityRequestState(community);
}

class _CommunityRequestState
    extends WidgetSate<DetailCommunityPage, MyRequestBloc> {
  static double avatarMaximumRadius = 40.0;
  static double avatarMinimumRadius = 15.0;
  double avatarRadius = avatarMaximumRadius;

  double translate = -avatarMaximumRadius;
  bool isExpanded = true;
  double offset = 0.0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<extended.ExtendedNestedScrollViewState> _key =
      GlobalKey<extended.ExtendedNestedScrollViewState>();
  final Community community;
  late int page;
  final _scrollController = ScrollController();
  List<RequestItem> requestList = [];
  UserProfile? userProfile;
  int totalRequest = 0;
  List<MemberItem> memberList = [];
  List<UserRequestData> userRequestDataList = [];

  late int totalUsers;
  late int pageUsers;

  late int totalMembers;
  late int pageMembers;

  _CommunityRequestState(this.community);

  goToAddRequest(BuildContext context, String id) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: AddRequestPage(
                androidFusedLocation: true,
                communityId: id,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {}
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
      if (data is AllRequestList) {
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
      if (data is MemberRequestCommunityList) {
        setState(() {
          if (pageMembers == 1) {
            memberList = data.communityListMember.dataList!;
          } else {
            memberList.addAll(data.communityListMember.dataList!);
          }
          pageMembers++;
          totalMembers = data.communityListMember.totalItems!;
        });
      } else if (data is Success) {
        bloc!.getCommunityListRequestPage(community.id!, page);
      } else if (data is Profile) {
        setState(() {
          userProfile = data.userProfile;
        });
      } else if (data is LeaveCommunitySuccess) {
        Navigator.pop(context);
      } else if (data is DeleteCommunitySuccess) {
        Navigator.pop(context);
      } else if (data is UserApplyCommunity) {
        pageUsers = 1;
        bloc!.getUsers(community.id!, pageUsers);
      }
      if (data is UserRequestCommunityList) {
        setState(() {
          if (pageUsers == 1) {
            userRequestDataList = data.communityListUsers.dataList!;
          } else {
            userRequestDataList.addAll(data.communityListUsers.dataList!);
          }
          pageUsers++;
          totalUsers = data.communityListUsers.totalItems!;
        });
      }
    });
    pageUsers = 1;
    if (community.isOwner! && community.isPrivate!) {
      bloc!.getUsers(community.id!, pageUsers);
    }
    page = 1;
    bloc!.getProfile();
    bloc!.getCommunityListRequestPage(community.id!, page);

    pageMembers = 1;
    bloc!.getMembers(community.id!, pageMembers);
    super.initState();
  }

  _onShare(BuildContext context) async {
    final RenderBox box = context.findRenderObject() as RenderBox;
    await Share.share("${Constants.urlShareCommunity}${community.id}",
        subject: 'Look what I found!',
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size);
  }

  @override
  Widget build(BuildContext context) {
    double expandedHeader = ScreenUtil().setWidth(355);
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double pinnedHeaderHeight =
        //statusBar height
        kToolbarHeight + ScreenUtil().setWidth(40);
    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        floatingActionButton: FloatingActionButton(
            child: Icon(Icons.add),
            backgroundColor: primary,
            onPressed: () {
              goToAddRequest(context, community.id!);
            }),
        backgroundColor: Colors.white,
        body: StreamBuilder(
            stream: bloc!.streamController.stream,
            builder: (context, AsyncSnapshot<AppState> snapshot) {
              return ModalProgressHUD(
                  color: Colors.white,
                  opacity: 0.8,
                  progressIndicator: LoadingWidget(),
                  child: DefaultTabController(
                    length: community.isOwner! && community.isPrivate! ? 3 : 2,
                    child: extended.ExtendedNestedScrollView(
                      key: _key,
                      headerSliverBuilder: (context, value) {
                        return [
                          SliverAppBar(
                            expandedHeight: expandedHeader,
                            backgroundColor: Colors.white,
                            elevation: 0.0,
                            shadowColor: Colors.white,
                            title: Text(community.name!),
                            leading: BackButton(
                              color: Colors.black,
                            ),
                            pinned: true,
                            forceElevated: false,
                            flexibleSpace: FlexibleSpaceBar(
                                //centerTitle: true,
                                collapseMode: CollapseMode.pin,
                                background: Container(
                                  decoration: BoxDecoration(
                                      image: isExpanded
                                          ? DecorationImage(
                                              fit: BoxFit.cover,
                                              alignment: Alignment.bottomCenter,
                                              image:
                                                  ExtendedNetworkImageProvider(
                                                (community.photo != null &&
                                                        community
                                                            .photo!.isNotEmpty)
                                                    ? community.photo!
                                                    : "assets/no_photo.png",
                                                cache: true,
                                              ))
                                          : null),
                                  child: Container(
                                    child: isExpanded
                                        ? Column(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Flexible(
                                                  child: Container(
                                                height:
                                                    ScreenUtil().setWidth(158),
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Color(0x91ffffff),
                                                      Color(0x00ffffff),
                                                    ],
                                                  ),
                                                ),
                                              )),
                                              Flexible(child: Container()),
                                              Flexible(
                                                child: Container(
                                                  alignment:
                                                      Alignment.bottomCenter,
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
                                                          child: Icon(
                                                            community.isPrivate!
                                                                ? Icons
                                                                    .lock_rounded
                                                                : Icons
                                                                    .lock_open,
                                                            color: Color(
                                                                0xff131415),
                                                            size: ScreenUtil()
                                                                .setWidth(19),
                                                          ),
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
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        : SizedBox.shrink(),
                                  ),
                                )),
                            actions: [
                              IconButton(
                                icon: Icon(
                                  Icons.search,
                                  color: Colors.black,
                                ),
                                onPressed: () {
                                  goToFilterRequestsCommunity(
                                      context, community);
                                },
                              ),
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
                                  Tab(
                                    text: "Members",
                                  ),
                                  if (community.isOwner! &&
                                      community.isPrivate!)
                                    Tab(
                                      text:
                                          "Join Requests (${totalUsers != null ? totalUsers : community.countPrivateJoin})",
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
                      //2.[inner scrollables in tabview sync issue](https://github.com/flutter/flutter/issues/21868)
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
                                        // Key('request'),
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
                                memberList.isEmpty
                                    ? emptyList()
                                    : GlowNotificationWidget(ListView.builder(
                                        physics:
                                            AlwaysScrollableScrollPhysics(),
                                        itemCount: calculateListMember(
                                            memberList, snapshot),
                                        padding: EdgeInsets.only(
                                            top: ScreenUtil().setHeight(4)),
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) {
                                          return index >= memberList.length
                                              ? _buildLoaderListItem()
                                              : _buildDataListItemMember(
                                                  memberList[index]);
                                        },
                                      )),
                                // ListView.builder(
                                //   physics: AlwaysScrollableScrollPhysics(),
                                //   itemCount: calculateListItemCount(
                                //       requestList, snapshot),
                                //   padding: EdgeInsets.only(
                                //       top: ScreenUtil().setHeight(4)),
                                //   shrinkWrap: true,
                                //   itemBuilder: (context, index) {
                                //     return index >= requestList.length
                                //         ? _buildLoaderListItem()
                                //         : _buildDataListItem(
                                //             requestList[index]);
                                //   },
                                // ),
                                if (community.isOwner! && community.isPrivate!)
                                  userRequestDataList.isEmpty
                                      ? emptyList()
                                      : GlowNotificationWidget(
                                          // Key('users'),
                                          ListView.builder(
                                          physics:
                                              AlwaysScrollableScrollPhysics(),
                                          itemCount:
                                              calculateListItemCountUsers(
                                                  userRequestDataList,
                                                  snapshot),
                                          padding: EdgeInsets.only(
                                              top: ScreenUtil().setHeight(4)),
                                          shrinkWrap: true,
                                          itemBuilder: (context, index) {
                                            return index >=
                                                    userRequestDataList.length
                                                ? _buildLoaderListItem()
                                                : _buildDataListItemUsers(
                                                    userRequestDataList[index]);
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
    return Padding(
      padding: EdgeInsets.only(
          left: ScreenUtil().setWidth(16), right: ScreenUtil().setWidth(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Text(
            community.name!,
            style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setSp(24),
                fontWeight: FontWeight.w700),
            maxLines: 1,
          ),
          SizedBox(
            height: ScreenUtil().setHeight(8),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset('assets/icon_location.svg'),
              SizedBox(
                height: ScreenUtil().setWidth(8),
              ),
              Expanded(
                  child: Text(
                community.location!,
                style: TextStyle(
                    color: Color(0xff131415), fontSize: ScreenUtil().setSp(12)),
                maxLines: 1,
              )),
            ],
          ),
          SizedBox(
            height: ScreenUtil().setHeight(18),
          ),
          Align(
            child: Text(
              community.description!.trim(),
              style: TextStyle(
                  color: Color(0xff333333),
                  fontWeight: FontWeight.w300,
                  height: 1.44,
                  fontSize: ScreenUtil().setSp(16)),
              maxLines: 2,
              textAlign: TextAlign.start,
            ),
            alignment: Alignment.centerLeft,
          ),
          SizedBox(
            height: ScreenUtil().setHeight(16),
          ),
          Row(
            children: [
              Container(
                padding: EdgeInsets.only(
                    left: ScreenUtil().setWidth(8),
                    right: ScreenUtil().setWidth(8),
                    bottom: ScreenUtil().setHeight(4),
                    top: ScreenUtil().setHeight(4)),
                color: Color(0xffF5FBFF),
                child: Text(
                  community.categoryName!,
                  style: TextStyle(
                      color: Color(0xff2A6E91),
                      fontWeight: FontWeight.w700,
                      height: 1.44,
                      fontSize: ScreenUtil().setSp(12)),
                ),
              ),
              SizedBox(
                width: ScreenUtil().setWidth(16),
              ),
              Container(
                padding: EdgeInsets.only(
                    left: ScreenUtil().setWidth(8),
                    right: ScreenUtil().setWidth(8),
                    bottom: ScreenUtil().setHeight(4),
                    top: ScreenUtil().setHeight(4)),
                color: Color(0xffF5FBFF),
                child: Text(
                  community.subCategoryName!,
                  style: TextStyle(
                      color: Color(0xff2BB473),
                      fontWeight: FontWeight.w700,
                      height: 1.44,
                      fontSize: ScreenUtil().setSp(12)),
                ),
              ),
            ],
          ),
          SizedBox(
            height: ScreenUtil().setHeight(16),
          ),
          (community.isOwner!)
              ? GFButton(
                  onPressed: () {
                    showDialogDeleteCommunity(community.id!);
                  },
                  type: GFButtonType.outline,
                  size: ScreenUtil().setHeight(48),
                  borderSide: BorderSide(
                      color: Color(0xffE8EEF4),
                      width: ScreenUtil().setWidth(2)),
                  fullWidthButton: true,
                  icon: SvgPicture.asset("assets/icon_admin.svg"),
                  child: Text(
                    "Created by Me",
                    style: TextStyle(
                        color: Color(0xff131415),
                        fontSize: ScreenUtil().setSp(17),
                        fontWeight: FontWeight.w700),
                  ),
                )
              : Column(
                  children: [
                    GFButton(
                      onPressed: () {
                        showDialogLeaveCommunity(community.id!);
                      },
                      type: GFButtonType.outline,
                      size: ScreenUtil().setHeight(48),
                      borderSide: BorderSide(
                          color: Color(0xffE8EEF4),
                          width: ScreenUtil().setWidth(2)),
                      fullWidthButton: true,
                      icon: SvgPicture.asset("assets/icon_joined.svg"),
                      child: Text(
                        "Joined",
                        style: TextStyle(
                            color: Color(0xff131415),
                            fontSize: ScreenUtil().setSp(17),
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    SizedBox(
                      height: ScreenUtil().setHeight(8),
                    ),
                    GFButton(
                      onPressed: () {
                        goToReport(context,
                            report: Report(
                                title:
                                    "Community ${community.name} - Insufficient content",
                                id: community.id,
                                email: userProfile?.email,
                                type: 2,
                                description:
                                    "I'd like to report this item as inappropriate content, please check"));
                      },
                      type: GFButtonType.outline,
                      size: ScreenUtil().setHeight(48),
                      borderSide: BorderSide(
                          color: Color(0xffE8EEF4),
                          width: ScreenUtil().setWidth(2)),
                      fullWidthButton: true,
                      icon: Icon(
                        Icons.do_not_disturb,
                        color: Color(0xff6C757D),
                      ),
                      child: Text(
                        "Report",
                        style: TextStyle(
                            color: Color(0xff131415),
                            fontSize: ScreenUtil().setSp(17),
                            fontWeight: FontWeight.w700),
                      ),
                    )
                  ],
                )
        ],
      ),
    );
  }

  void showError(String? message) {
    _scaffoldKey.currentState!.showSnackBar(SnackBar(
      content: Text(
        message != null ? message : "",
        style: TextStyle(
          fontSize: 20,
        ),
        textAlign: TextAlign.center,
      ),
    ));
  }

  Future<void> _refreshList() async {
    page = 1;
    bloc!.getCommunityListRequestPage(community.id!, page);
  }

  bool _handleScrollNotification(OverscrollIndicatorNotification notification) {
    if (notification is OverscrollNotification &&
        _key.currentState!.innerController.position.extentAfter == 0) {
      if (requestList.length < totalRequest)
        bloc!.getCommunityListRequestPage(community.id!, page);
    }

    return false;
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
                  userProfile?.id == requestItem.userId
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

  Widget _buildDataListItemUsers(UserRequestData userRequestData) {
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
        height: ScreenUtil().setWidth(110),
        margin: EdgeInsets.only(
            top: ScreenUtil().setHeight(4),
            bottom: ScreenUtil().setHeight(4),
            left: ScreenUtil().setWidth(16),
            right: ScreenUtil().setWidth(16)),
        padding: EdgeInsets.only(
            left: ScreenUtil().setWidth(8), right: ScreenUtil().setWidth(8)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: ScreenUtil().setWidth(80),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  userRequestData.img!.contains(".svg")
                      ? SvgPicture.network(
                          userRequestData.img!,
                          width: ScreenUtil().setWidth(48),
                          height: ScreenUtil().setWidth(48),
                          fit: BoxFit.fill,
                        )
                      : ExtendedImage.network(
                          (userRequestData.img != null &&
                                  userRequestData.img!.isNotEmpty)
                              ? userRequestData.img!
                              : "assets/no_photo.png",
                          width: ScreenUtil().setWidth(48),
                          height: ScreenUtil().setWidth(48),
                          handleLoadingProgress: true,
                          shape: BoxShape.circle,
                          fit: BoxFit.cover,
                          cache: true,
                          loadStateChanged: (ExtendedImageState state) {
                            if (state.extendedImageLoadState ==
                                LoadState.failed) {
                              return ExtendedImage.asset(
                                'assets/no_photo.png',
                                width: ScreenUtil().setWidth(84),
                                height: ScreenUtil().setWidth(84),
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              child: Text(
                                (userRequestData.type == 0)
                                    ? '${userRequestData.firstName} ${userRequestData.lastName}'
                                    : (userRequestData.type == 1
                                        ? '${userRequestData.name}'
                                        : "${userRequestData.name}"),
                                style: titleStyle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                      line("Country: ", userRequestData.country!),
                      line('Username: ', userRequestData.username!)
                    ],
                  ))
                ],
              ),
            ),
            Divider(
              thickness: ScreenUtil().setWidth(1),
              height: ScreenUtil().setWidth(1),
              color: Color(0xffE8EEF4),
            ),
            Expanded(
                child: Container(
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  GestureDetector(
                    child: Container(
                        alignment: Alignment.center,
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: ScreenUtil().setWidth(20),
                              color: Color(0xff2BB473),
                            ),
                            SizedBox(
                              width: ScreenUtil().setWidth(8),
                            ),
                            Text(
                              "Allow",
                              style: TextStyle(
                                  color: Color(0xff131415),
                                  fontSize: ScreenUtil().setSp(12),
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700),
                            )
                          ],
                        )),
                    onTap: () => {
                      bloc!.userApply(ApplyDeclineUser(
                          communityId: community.id,
                          userId: userRequestData.id))
                    },
                  ),
                  VerticalDivider(
                    color: Color(0xffEDEDED),
                    width: 1,
                    thickness: 1,
                  ),
                  GestureDetector(
                    child: Container(
                        alignment: Alignment.center,
                        child: Row(
                          children: [
                            Icon(
                              Icons.cancel,
                              size: ScreenUtil().setWidth(20),
                              color: Color(0xffF46767),
                            ),
                            SizedBox(
                              width: ScreenUtil().setWidth(8),
                            ),
                            Text(
                              "Reject",
                              style: TextStyle(
                                  color: Color(0xff131415),
                                  fontSize: ScreenUtil().setSp(12),
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700),
                            )
                          ],
                        )),
                    onTap: () => {
                      showDialogDecline(ApplyDeclineUser(
                          communityId: community.id,
                          userId: userRequestData.id))
                    },
                  )
                ],
              ),
              padding: EdgeInsets.only(
                  left: ScreenUtil().setWidth(24),
                  right: ScreenUtil().setWidth(24)),
            ))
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
      onTap: () {},
    );
  }

  Widget _buildDataListItemMember(MemberItem memberItem) {
    TextStyle titleStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(12),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700);
    TextStyle descriptionsStyle = TextStyle(
        color: Color(0xff6C757D),
        fontSize: ScreenUtil().setSp(12),
        fontWeight: FontWeight.normal,
        fontFamily: 'Nunito');
    return InkWell(
      child: Container(
        height: ScreenUtil().setWidth(80),
        margin: EdgeInsets.only(
          top: ScreenUtil().setHeight(8),
          bottom: ScreenUtil().setHeight(8),
        ),
        padding: EdgeInsets.only(
            left: ScreenUtil().setWidth(24), right: ScreenUtil().setWidth(24)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    memberItem.img!.contains(".svg")
                        ? SvgPicture.network(
                            memberItem.img!,
                            width: ScreenUtil().setWidth(40),
                            height: ScreenUtil().setWidth(40),
                            fit: BoxFit.fill,
                          )
                        : ExtendedImage.network(
                            (memberItem.img != null &&
                                    memberItem.img!.isNotEmpty)
                                ? memberItem.img!
                                : "assets/no_photo.png",
                            width: ScreenUtil().setWidth(40),
                            height: ScreenUtil().setWidth(40),
                            handleLoadingProgress: true,
                            shape: BoxShape.circle,
                            fit: BoxFit.cover,
                            cache: true,
                            loadStateChanged: (ExtendedImageState state) {
                              if (state.extendedImageLoadState ==
                                  LoadState.failed) {
                                return ExtendedImage.asset(
                                  'assets/no_photo.png',
                                  width: ScreenUtil().setWidth(84),
                                  height: ScreenUtil().setWidth(84),
                                );
                              }
                              return null;
                            },
                          ),
                    SizedBox(
                      width: ScreenUtil().setWidth(8),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (memberItem.type == 0)
                              ? '${memberItem.firstName} ${memberItem.lastName}'
                              : (memberItem.type == 1
                                  ? '${memberItem.name}'
                                  : "${memberItem.name}"),
                          style: titleStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        line("Country: ", memberItem.country!),
                        if (memberItem.isOwner!)
                          Container(
                            decoration: BoxDecoration(
                                color: Color(0xffF5FBFF),
                                borderRadius: BorderRadius.all(
                                    Radius.circular(ScreenUtil().setWidth(2))),
                                border: Border.all(
                                    color: Color(0xffd4e2e9),
                                    width: ScreenUtil().setWidth(1))),
                            padding: EdgeInsets.only(
                                left: ScreenUtil().setWidth(8),
                                right: ScreenUtil().setWidth(8),
                                bottom: ScreenUtil().setHeight(1),
                                top: ScreenUtil().setHeight(1)),
                            margin:
                                EdgeInsets.only(top: ScreenUtil().setWidth(8)),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  "assets/icon_admin.svg",
                                  width: ScreenUtil().setWidth(12),
                                  height: ScreenUtil().setWidth(12),
                                ),
                                SizedBox(
                                  width: ScreenUtil().setWidth(8),
                                ),
                                Text(
                                  "Admin",
                                  style: TextStyle(
                                      color: Color(0xff2A6E91),
                                      fontSize: ScreenUtil().setSp(12),
                                      fontFamily: 'Nunito',
                                      fontWeight: FontWeight.w700),
                                )
                              ],
                            ),
                          ),
                        if (!memberItem.isOwner! && memberItem.iAm!)
                          Container(
                            decoration: BoxDecoration(
                                color: Color(0xffF5FBFF),
                                borderRadius: BorderRadius.all(
                                    Radius.circular(ScreenUtil().setWidth(2))),
                                border: Border.all(
                                    color: Color(0xffd4e2e9),
                                    width: ScreenUtil().setWidth(1))),
                            padding: EdgeInsets.only(
                                left: ScreenUtil().setWidth(8),
                                right: ScreenUtil().setWidth(8),
                                bottom: ScreenUtil().setHeight(1),
                                top: ScreenUtil().setHeight(1)),
                            margin:
                                EdgeInsets.only(top: ScreenUtil().setWidth(8)),
                            child: Row(
                              children: [
                                Text(
                                  "Me",
                                  style: TextStyle(
                                      color: Color(0xff2A6E91),
                                      fontSize: ScreenUtil().setSp(12),
                                      fontFamily: 'Nunito',
                                      fontWeight: FontWeight.w700),
                                )
                              ],
                            ),
                          )
                      ],
                    )
                  ],
                ),
              ),
            ),
            VerticalDivider(
              color: Color(0xffE8EEF4),
              width: 1,
              endIndent: ScreenUtil().setWidth(22),
              indent: ScreenUtil().setWidth(22),
              thickness: 1,
            ),
            Container(
              margin: EdgeInsets.only(left: ScreenUtil().setWidth(8)),
              width: ScreenUtil().setWidth(132),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'NPS: ',
                              style: titleStyle,
                            ),
                            Text(
                              '${memberItem.nps}',
                              style: TextStyle(
                                  color: Color(0xff2BB473),
                                  fontSize: ScreenUtil().setSp(12),
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          ],
                        ),
                        line("Closed: ", "${memberItem.countDeal} Deals"),
                      ],
                    ),
                  ),
                  SvgPicture.asset(
                    "assets/forward_arrow.svg",
                    color: Color(0xff2A6E91),
                  )
                ],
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
        goToUserRequest(context, memberItem, community.id!);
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
    return Row(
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

  goToUserRequest(
      BuildContext context, MemberItem memberItem, String communityId) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: UserRequestPage(
                memberItem: memberItem,
                communityId: communityId,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        page = 1;
        bloc!.getCommunityListRequestPage(community.id!, page);
      }
    }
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
        bloc!.getCommunityListRequestPage(community.id!, page);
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
