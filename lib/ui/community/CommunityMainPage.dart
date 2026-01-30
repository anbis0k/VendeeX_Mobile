import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/components/tabs/gf_tabbar_view.dart';
import 'package:getwidget/components/tabs/gf_tabs.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/ui/community/AddCommunityPage.dart';
import 'package:vendeex_mobile_app/ui/community/AllCommunityPage.dart';
import 'package:vendeex_mobile_app/ui/community/MyCommunityPage.dart';
import 'package:vendeex_mobile_app/ui/community/SearchCommunityPage.dart';
import 'package:vendeex_mobile_app/ui/community/community_main_bloc.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class CommunityMainPage extends StatefulWidget {
  @override
  _CommunityMainState createState() => _CommunityMainState();
}

class _CommunityMainState
    extends WidgetSate<CommunityMainPage, CommunityMainBloc>
    with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  var myCount = 0;
  var allCount = 0;

  late TabController tabController;

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }if (data is CommunitiesCountResponse) {
        setState(() {
          myCount = data.communitiesCount.my!;
          allCount = data.communitiesCount.all!;
        });
      }
    });
    tabController = TabController(length: 2, vsync: this);
    bloc!.communitiesCount();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            "Communities",
            style: TextStyle(
                color: colorText,
                fontSize: ScreenUtil().setSp(34),
                fontWeight: FontWeight.w700),
          ),
          actions: [
            IconButton(
              icon: Icon(
                Icons.search_outlined,
                color: Color(0xff131415),
                size: ScreenUtil().setWidth(32),
              ),
              onPressed: () {

                goToSearchCommunity(context);
              },
            ),
            IconButton(
              icon: Icon(
                Icons.add_circle_outline,
                color: Color(0xff131415),
                size: ScreenUtil().setWidth(32),
              ),
              onPressed: () {
                goToAddCommunity(context);
              },
            ),
          ],
        ),
        body: Container(
          child: GFTabs(
            initialIndex: 0,
            tabBarColor: Colors.white,
            tabBarHeight: ScreenUtil().setHeight(40),
            labelColor: Color(0xff131415),
            unselectedLabelColor: Color(0xffBFCFCE),
            labelStyle: TextStyle(
                fontSize: ScreenUtil().setSp(13), fontWeight: FontWeight.w700),
            length: 2,
            indicatorColor: primary,
            tabs: <Widget>[
              Tab(
                child: Text(
                  "My ($myCount)",
                ),
              ),
              Tab(
                child: Text(
                  "All list ($allCount)",
                ),
              ),
            ],
            tabBarView: GFTabBarView(
              controller: tabController,
              children: <Widget>[
                ThemeConsumer(child: MyCommunityPage(onGetCount: () {
                  bloc!.communitiesCount();
                },)),
                ThemeConsumer(child: AllCommunityPage(onGetCount: () {
                  bloc!.communitiesCount();
                },)),
                // ThemeConsumer(child: OwnRequestCommunityPage()),
              ],
            ), controller: tabController,
          ),
          height: MediaQuery.of(context).size.height,
        ));
  }

  @override
  void dispose() {
    tabController.dispose();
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

  goToAddCommunity(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: AddCommunityPage())),
    );
    if (results != null && results.containsKey('title')) {
      showDialogLeaveCommunity(results['title']);
    }
  }
  goToSearchCommunity(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: SearchCommunityPage())),
    );

  }
  void showDialogLeaveCommunity(String title) async {
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Column(
          children: [
            SvgPicture.asset("assets/icon_review.svg"),
            Text(
              'Your community \"$title\" query is under review.  It may takes up to 24 hours. \n\nThank you  VendeeX Support Team',
              textAlign: TextAlign.center,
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
              Navigator.pop(context);
            },
            child: Text(
              'Informed',
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(17),
                  fontWeight: FontWeight.w700),
            ),
          )
        ],
      ),
    );
  }
}
