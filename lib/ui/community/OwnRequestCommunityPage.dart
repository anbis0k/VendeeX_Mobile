import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/ui/community/UserRequestCommunityPage.dart';
import 'package:vendeex_mobile_app/ui/community/own_request_community_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';

class OwnRequestCommunityPage extends StatefulWidget {
  @override
  _OwnRequestCommunityState createState() => _OwnRequestCommunityState();
}

class _OwnRequestCommunityState
    extends WidgetSate<OwnRequestCommunityPage, OwnRequestCommunityBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  late int page;
  final _scrollController = ScrollController();
  List<Community> communityList = [];
  late int totalItems;
  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is OwnRequestCommunityList) {
        setState(() {
          if (page == 1) {
            communityList = data.communityListResponse.dataList!;
          } else {
            communityList.addAll(data.communityListResponse.dataList!);
          }
          page++;
          totalItems = data.communityListResponse.totalItems!;
        });
      }
    });
    page = 1;
    bloc!.getNextListPage(page);
    super.initState();
  }
  goToUsersCommunity(BuildContext context, String id) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: UserRequestCommunityPage(idCommunity: id,))),
    );
    page = 1;
    bloc!.getNextListPage(page);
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
                child: RefreshIndicator( child: communityList.isEmpty
                    ? Container(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center,crossAxisAlignment: CrossAxisAlignment.center,mainAxisSize: MainAxisSize.max,children: [
                    SvgPicture.asset("assets/placeholderEmpty.svg"),
                    Text("There are no data to display.")
                  ],),
                )
                    : NotificationListener<ScrollNotification>(
                  onNotification: _handleScrollNotification,
                  child: ListView.builder(
                    itemCount: calculateListItemCount(communityList,snapshot),
                    controller: _scrollController,
                    padding:
                    EdgeInsets.only(top: ScreenUtil().setHeight(4)),
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      return index >= communityList.length
                          ? _buildLoaderListItem()
                          : _buildDataListItem(communityList[index]);
                    },
                  ),
                ), onRefresh: _refreshList,),

                inAsyncCall: ((!snapshot.hasData) ||
                    snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  Future<void> _refreshList() async {
    page = 1;
    bloc!.getNextListPage(page);
  }
  Widget _buildLoaderListItem() {
    return Center(
      child: CircularProgressIndicator(),
    );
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

  Widget _buildDataListItem(Community community) {
    return GestureDetector(
      onTap: () {
        goToUsersCommunity(context, community.id!);
      },
      child: GFCard(
          boxFit: BoxFit.cover,
          margin: EdgeInsets.only(
              top: ScreenUtil().setHeight(8),
              bottom: ScreenUtil().setHeight(8),
              left: ScreenUtil().setWidth(16),
              right: ScreenUtil().setWidth(16)),
          title: GFListTile(
            margin: EdgeInsets.all(2.0),
            title: Text(
              community.name!,
              style: TextStyle(fontSize: ScreenUtil().setSp(16)),
            ),
            icon: Icon(
                community.isPrivate! ? Icons.lock_outline : Icons.lock_open),
            padding: EdgeInsets.all(ScreenUtil().setWidth(8)),
            description: Text(
              community.description!,
              textAlign: TextAlign.start,
            ),
          ),
          content: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Join requests: ',
                    textAlign: TextAlign.start,
                  ),
                  Text(
                    '${community.countPrivateJoin}',
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ],
          )),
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
}
