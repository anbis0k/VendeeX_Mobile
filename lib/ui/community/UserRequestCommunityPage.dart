import 'dart:ui';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';

import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/ui/community/user_request_community_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class UserRequestCommunityPage extends StatefulWidget {
  final String? idCommunity;
  final String? nameCommunity;
  const UserRequestCommunityPage({Key? key, this.idCommunity, this.nameCommunity}) : super(key: key);

  @override
  _UserRequestCommunityState createState() =>
      _UserRequestCommunityState(idCommunity,nameCommunity);
}

class _UserRequestCommunityState
    extends WidgetSate<UserRequestCommunityPage, UserRequestCommunityBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final String? idCommunity;
  final String? nameCommunity;
  final _scrollController = ScrollController();
  List<UserRequestData> userRequestDataList = [];
  late int totalItems;
  late int page;

  _UserRequestCommunityState(this.idCommunity, this.nameCommunity);

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is UserRequestCommunityList) {
        setState(() {
          if (page == 1) {
            userRequestDataList = data.communityListUsers.dataList!;
          } else {
            userRequestDataList.addAll(data.communityListUsers.dataList!);
          }
          page++;
          totalItems = data.communityListUsers.totalItems!;
        });
      } else if (data is Success) {
        page = 1;
        bloc!.getUsers(idCommunity!, page);
      }
    });
    page = 1;
    bloc!.getUsers(idCommunity!, page);
    super.initState();
  }

  goBack(BuildContext context) {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: Icon(Icons.clear, color: Color(0xff131415),),
          onPressed: () => goBack(context),
        ),
        backgroundColor: Color(0xFFFFFFFF),

      ),
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: RefreshIndicator(child: userRequestDataList.isEmpty
                    ? Center(
                  child: Text("There are no data to display."),
                )
                    : Column(children: [
                  Container(color: Colors.white,
                    padding: EdgeInsets.only(
                        left: ScreenUtil().setWidth(16),
                        top: ScreenUtil().setHeight(16),
                        bottom: ScreenUtil().setHeight(4),
                        right: ScreenUtil().setWidth(16)),
                    child: Row(
                      children: [
                        Expanded(
                            child: Text(
                              'Join Requests ($totalItems)',
                              style: TextStyle(
                                  color: colorText,
                                  fontSize: ScreenUtil().setSp(34),
                                  fontWeight: FontWeight.w700),
                            ))
                      ],
                    ),
                  ),
                  Container(color: Colors.white,
                    padding: EdgeInsets.only(
                        left: ScreenUtil().setWidth(16),
                        bottom: ScreenUtil().setHeight(16),
                        right: ScreenUtil().setWidth(16)),
                    child: Row(
                      children: [
                        Expanded(
                            child: Text(
                              '$nameCommunity',
                              style: TextStyle(
                                  color: Color(0xff131415),
                                  fontSize: ScreenUtil().setSp(15),
                                  fontWeight: FontWeight.w700),
                            ))
                      ],
                    ),
                  ),
                  NotificationListener<ScrollNotification>(
                    onNotification: _handleScrollNotification,
                    child: ListView.builder(
                      itemCount:
                      calculateListItemCount(userRequestDataList, snapshot),
                      controller: _scrollController,
                      padding:
                      EdgeInsets.only(top: ScreenUtil().setHeight(4)),
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return index >= userRequestDataList.length
                            ? _buildLoaderListItem()
                            : _buildDataListItem(
                            userRequestDataList[index]);
                      },
                    ),
                  )
                ],), onRefresh: _refreshList,),

                inAsyncCall: ((!snapshot.hasData) ||
                    snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }


  Future<void> _refreshList() async {
    page = 1;
    bloc!.getUsers(idCommunity!, page);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        _scrollController.position.extentAfter == 0) {
      if (userRequestDataList.length < totalItems) bloc!.getUsers(
          idCommunity!, page);
    }

    return false;
  }

  int calculateListItemCount(List<UserRequestData> usersList,
      AsyncSnapshot<AppState> snapshot) {
    if (!(snapshot.data is Loading)) {
      return usersList.length;
    } else {
      // + 1 for the loading indicator
      return usersList.length + 1;
    }
  }

  Widget _buildLoaderListItem() {
    return Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildDataListItem(UserRequestData userRequestData) {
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
            right: ScreenUtil().setWidth(16)),padding: EdgeInsets.only(left: ScreenUtil().setWidth(8),
          right: ScreenUtil().setWidth(8)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: ScreenUtil().setWidth(80),
              child: Row(crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ExtendedImage.network(
                    (userRequestData.img != null && userRequestData.img!
                        .isNotEmpty)
                        ? userRequestData.img!
                        : "assets/no_photo.png",
                    width: ScreenUtil().setWidth(48),
                    height: ScreenUtil().setWidth(48),
                    handleLoadingProgress: true,
                    shape: BoxShape.circle,
                    fit: BoxFit.cover,
                    cache: true,
                    loadStateChanged: (ExtendedImageState state) {
                      if (state.extendedImageLoadState == LoadState.failed) {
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
                                    '${userRequestData
                                        .firstName} ${userRequestData
                                        .lastName}',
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
                        onTap: () =>
                        {
                          bloc!.userApply(ApplyDeclineUser(
                              communityId: idCommunity,
                              userId: userRequestData.id))
                        },
                      ),
                      VerticalDivider(color: Color(0xffEDEDED),
                        width: 1,
                        thickness: 1,),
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
                        showDialogDecline(ApplyDeclineUser(communityId: idCommunity, userId: userRequestData.id))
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
      onTap: () {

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

  void showDialogDecline(ApplyDeclineUser applyDeclineUser) async{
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
        Expanded(child: Text(
          '$text',
          style: textStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),)
      ],
    );
  }

}
