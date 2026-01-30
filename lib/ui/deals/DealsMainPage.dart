import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/components/tabs/gf_tabbar_view.dart';
import 'package:getwidget/components/tabs/gf_tabs.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/ui/deals/MyClaimDealsPage.dart';
import 'package:vendeex_mobile_app/ui/deals/NewDealsPage.dart';
import 'package:vendeex_mobile_app/ui/deals/PastDealsPage.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/ui/request/AddRequestPage.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class DealsMainPage extends StatefulWidget {
  final String? userId;

  const DealsMainPage({Key? key, this.userId}) : super(key: key);
  @override
  _DealsMainState createState() => _DealsMainState();
}

class _DealsMainState extends WidgetSate<DealsMainPage, DealsMainBloc>
    with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  static  String? userId;
  late TabController tabController;

  @override
  void initState() {
    userId= widget.userId;
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if(data is Profile){
        setState(() {
          userId = data.userProfile.id!;
        });
      }
    });
    if(userId==null){
      bloc!.getProfile();
    }
    tabController = TabController(length: 3, vsync: this);
    super.initState();
  }

  static void setUserId(String id) {
    userId = id;
  }

  goToAddRequest(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) =>
              ThemeConsumer(child: AddRequestPage(androidFusedLocation: true))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {}
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          elevation: 0.0,
          backgroundColor: Colors.white,
          actions: [
            IconButton(
              icon: SvgPicture.asset('assets/icon_create.svg'),
              onPressed: () {
                goToAddRequest(context);
              },
            ),
          ],
          title: Text(
            'My Deals',
            style: TextStyle(
                color: colorText,
                fontSize: ScreenUtil().setSp(34),
                fontWeight: FontWeight.w700),
          ),
        ),
        body: Container(
          child: GFTabs(
            initialIndex: 0,
            tabBarColor: Colors.white,
            indicatorColor: Color(0xff2BB473),
            labelColor: Color(0xff131415),
            tabBarHeight: ScreenUtil().setHeight(40),
            labelPadding: EdgeInsets.all(0),
            unselectedLabelColor: Color(0xffBFCFCE),
            labelStyle: TextStyle(
                fontSize: ScreenUtil().setSp(13), fontWeight: FontWeight.w500),
            length: 3,
            tabs: <Widget>[
              Tab(
                child: Text(
                  "Active",
                  textAlign: TextAlign.center,
                ),
              ),
              Tab(
                child: Text(
                  "Past",
                  textAlign: TextAlign.center,
                ),
              ),
              Tab(
                child: Text(
                  "Claims",
                  textAlign: TextAlign.center,
                ),
              ),

            ],
            tabBarView: GFTabBarView(
              controller: tabController,
              children: <Widget>[
                ThemeConsumer(child: NewDealsPage()),
                ThemeConsumer(child: PastDealsPage(userId: widget.userId,)),
                ThemeConsumer(child: MyClaimDealsPage(userId: widget.userId,)),
               // ThemeConsumer(child: DisputeDealsPage()),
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
}
