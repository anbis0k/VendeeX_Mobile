import 'dart:ui';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/components/tabs/gf_tabbar_view.dart';
import 'package:getwidget/components/tabs/gf_tabs.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/ui/offers/ExpiredRejectedOffersPage.dart';
import 'package:vendeex_mobile_app/ui/offers/MyOffersPage.dart';
import 'package:vendeex_mobile_app/ui/offers/SoldOffersPage.dart';
import 'package:vendeex_mobile_app/ui/offers/offers_main_bloc.dart';
import 'package:vendeex_mobile_app/ui/request/AddRequestPage.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class OffersMainPage extends StatefulWidget {
  @override
  _OffersMainState createState() => _OffersMainState();
}

class _OffersMainState extends WidgetSate<OffersMainPage, OffersMainBloc>
    with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  late TabController tabController;

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
    });
    tabController = TabController(length: 3, vsync: this);
    super.initState();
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
            'My Bids',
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
                  "Expired/Rejected",
                  textAlign: TextAlign.center,
                ),
              ),
              Tab(
                child: Text(
                  "Sold items",
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            tabBarView: GFTabBarView(
              controller: tabController,
              children: <Widget>[
                ThemeConsumer(child: MyOffersPage()),
                ThemeConsumer(child: ExpiredRejectedOffersPage()),
                ThemeConsumer(child: SoldOffersPage()),
              ],
            ),
            controller: tabController,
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
