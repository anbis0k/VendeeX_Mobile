import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/ui/community/DetailCommunityPage.dart';
import 'package:vendeex_mobile_app/ui/community/UserRequestCommunityPage.dart';
import 'package:vendeex_mobile_app/ui/community/all_community_bloc.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';

class AllCommunityPage extends StatefulWidget {
  final VoidCallback onGetCount;

  const AllCommunityPage({Key? key, required this.onGetCount}) : super(key: key);

  @override
  _AllCommunityState createState() => _AllCommunityState();
}

class _AllCommunityState extends WidgetSate<AllCommunityPage, AllCommunityBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  late int page;
  final _scrollController = ScrollController();
  List<Community> communityList = [];
  UserProfile? userProfile;
  late int totalItems;

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is CommunityList) {
        setState(() {
          if (page == 1) {
            communityList = data.communityListResponse.dataList!;
          } else {
            communityList.addAll(data.communityListResponse.dataList!);
          }
          page++;
          totalItems = data.communityListResponse.totalItems!;
        });
      } else if (data is JoinCommunitySuccess) {
        widget.onGetCount();
        page = 1;
        bloc!.getNextListPage(page);
      } else if (data is LeaveCommunitySuccess) {
        widget.onGetCount();
        page = 1;
        bloc!.getNextListPage(page);
      } else if (data is DeleteCommunitySuccess) {
        widget.onGetCount();
        page = 1;
        bloc!.getNextListPage(page);
      } else if (data is Profile) {
        setState(() {
          userProfile = data.userProfile;
          bloc!.getNextListPage(page);
        });
      }
    });
    page = 1;
    bloc!.getProfile();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: RefreshIndicator(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _handleScrollNotification,
                    child: ListView.builder(
                      itemCount:
                          calculateListItemCount(communityList, snapshot),
                      controller: _scrollController,
                      padding: EdgeInsets.only(top: ScreenUtil().setHeight(4)),
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return index >= communityList.length
                            ? _buildLoaderListItem()
                            : _buildDataListItem(communityList[index]);
                      },
                    ),
                  ),
                  onRefresh: _refreshList,
                ),
                inAsyncCall: ((!snapshot.hasData) ||
                    snapshot.hasData && snapshot.data is Loading && page == 1));
          }),
    );
  }

  Future<void> _refreshList() async {
    widget.onGetCount();
    page = 1;
    bloc!.getNextListPage(page);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        _scrollController.position.extentAfter == 0) {
      if (communityList.length < totalItems) bloc!.getNextListPage(page);
    }

    return false;
  }

  int calculateListItemCount(
      List<Community> communityList, AsyncSnapshot<AppState> snapshot) {
    if (!(snapshot.data is Loading)) {
      return communityList.length;
    } else {
      // + 1 for the loading indicator
      return communityList.length + 1;
    }
    return communityList.length;
  }

  Widget _buildLoaderListItem() {
    return Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildDataListItem(Community community) {
    bool isOwner = false;
    bool isEnabled = (community.status == 1 &&
        community.isActive! &&
        !community.isJoinPending!);
    isOwner = community.isOwner!;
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
        height: ScreenUtil().setWidth(172),
        margin: EdgeInsets.only(
            top: ScreenUtil().setHeight(8),
            bottom: ScreenUtil().setHeight(8),
            left: ScreenUtil().setWidth(16),
            right: ScreenUtil().setWidth(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            getViewCommunity(community),
            Divider(
              thickness: ScreenUtil().setWidth(1),
              height: ScreenUtil().setWidth(1),
              color: Color(0xffE8EEF4),
            ),
            Expanded(
                child: Container(
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Visibility(
                    child: Expanded(
                        child: (!community.isJoinPending! &&
                                    !community.isAvailability!) &&
                                (community.isPrivate! && !isOwner)
                            ? Text(
                                'Approved',
                                style: TextStyle(
                                    color: (!community.isJoinPending! &&
                                            !community.isAvailability!)
                                        ? Color(0xff2BB473)
                                        : Color(0xffF7B500),
                                    fontSize: ScreenUtil().setSp(12),
                                    fontFamily: 'Nunito',
                                    fontWeight: FontWeight.w700),
                              )
                            : (community.isJoinPending! &&
                                        community.isAvailability!) &&
                                    (community.isPrivate! && !isOwner)
                                ? Text(
                                    'Waiting',
                                    style: TextStyle(
                                        color: (!community.isJoinPending! &&
                                                !community.isAvailability!)
                                            ? Color(0xff2BB473)
                                            : Color(0xffF7B500),
                                        fontSize: ScreenUtil().setSp(12),
                                        fontFamily: 'Nunito',
                                        fontWeight: FontWeight.w700),
                                  )
                                : GestureDetector(
                                    child: Container(
                                        alignment: Alignment.centerLeft,
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Container(),
                                            ),
                                            Icon(
                                              Icons.do_not_disturb,
                                              color: Color(0xff6C757D),
                                            ),
                                            SizedBox(
                                              width: ScreenUtil().setWidth(8),
                                            ),
                                            Text(
                                              'Report       ',
                                              maxLines: 1,
                                              style: TextStyle(
                                                  color: Color(0xff6C757D),
                                                  fontSize:
                                                      ScreenUtil().setSp(12),
                                                  fontFamily: 'Nunito',
                                                  fontWeight: FontWeight.w700),
                                            ),
                                            Expanded(
                                              child: Container(),
                                            ),
                                          ],
                                        )),
                                    onTap: () {
                                      goToReport(context,
                                          report: Report(
                                              title:
                                                  "Community ${community.name} - Insufficient content",
                                              id: community.id,
                                              email: userProfile!.email,
                                              type: 2,
                                              description:
                                                  "I'd like to report this item as inappropriate content, please check"));
                                    },
                                  )),
                    visible: (community.isPrivate! &&
                            !isOwner &&
                            !(!community.isJoinPending! &&
                                community.isAvailability!)) ||
                        !(community.isPrivate! && isOwner),
                  ),
                  Visibility(
                    child: Expanded(
                      child: GestureDetector(
                          child: Container(
                              alignment: Alignment.center,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_add,
                                    size: ScreenUtil().setWidth(20),
                                    color: Color(0xff2BB473),
                                  ),
                                  SizedBox(
                                    width: ScreenUtil().setWidth(8),
                                  ),
                                  Text(
                                    'Join Requests (${community.countPrivateJoin})',
                                    style: TextStyle(
                                        color: Color(0xff131415),
                                        fontSize: ScreenUtil().setSp(12),
                                        fontFamily: 'Nunito',
                                        fontWeight: FontWeight.w700),
                                  ),
                                ],
                              )),
                          onTap: () => {
                                if (community.countPrivateJoin! > 0)
                                  goToUsersCommunity(
                                      context, community.id!, community.name!)
                              }),
                    ),
                    visible: community.isPrivate! && isOwner,
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                  ),
                  Expanded(
                      child: GestureDetector(
                    child: Container(
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            !community.isAvailability! && isEnabled
                                ? (isOwner
                                    ? Icon(
                                        Icons.delete_outline,
                                        size: ScreenUtil().setWidth(20),
                                        color: Color(0xffF46767),
                                      )
                                    : Icon(
                                        Icons.exit_to_app,
                                        size: ScreenUtil().setWidth(20),
                                        color: Color(0xff2A6E91),
                                      ))
                                : Icon(
                                    Icons.person_add,
                                    size: ScreenUtil().setWidth(20),
                                    color: Color(0xff2BB473),
                                  ),
                            SizedBox(
                              width: ScreenUtil().setWidth(8),
                            ),
                            Text(
                              !community.isAvailability! && isEnabled
                                  ? (isOwner
                                      ? "Delete community"
                                      : "Leave community")
                                  : "Join community",
                              style: TextStyle(
                                  color: Color(0xff131415),
                                  fontSize: ScreenUtil().setSp(12),
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700),
                            )
                          ],
                        )),
                    onTap: isEnabled
                        ? () => {
                              !community.isAvailability! && isEnabled
                                  ? (isOwner
                                      ? showDialogDeleteCommunity(community.id!)
                                      : showDialogLeaveCommunity(community.id!))
                                  : bloc!.joinCommunity(community.id!)
                            }
                        : null,
                  ))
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
      onTap: () {
        if (!community.isAvailability! && isEnabled)
          goToCommunityRequests(context, community);
      },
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

  goToUsersCommunity(
      BuildContext context, String id, String nameCommunity) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: UserRequestCommunityPage(
                idCommunity: id,
                nameCommunity: nameCommunity,
              ))),
    );
    widget.onGetCount();
    page = 1;
    bloc!.getNextListPage(page);
  }

  goToCommunityRequests(
    BuildContext context,
    Community community,
  ) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: DetailCommunityPage(
                community: community,
              ))),
    );
    widget.onGetCount();
    page = 1;
    bloc!.getNextListPage(page);
  }
}
