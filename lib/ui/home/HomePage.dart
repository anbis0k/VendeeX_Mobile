import 'dart:ui';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/ui/deals/DealsMainPage.dart';
import 'package:vendeex_mobile_app/ui/home/home_bloc.dart';
import 'package:vendeex_mobile_app/ui/community/CommunityMainPage.dart';
import 'package:vendeex_mobile_app/ui/offers/OfferMainPage.dart';
import 'package:vendeex_mobile_app/ui/request/AllRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/RequestMainPage.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class HomePage extends StatefulWidget {
  final int mPage;

  const HomePage({Key? key, this.mPage = 0}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState(mPage);
}

class _HomePageState extends WidgetSate<HomePage, HomeBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  PageController? _pageController;
  final int mPage;
  int _page = 0;
  String? _token;
  Stream<String>? _tokenStream;

  _HomePageState(this.mPage);

  void setToken(String? token) {
    print('FCM Token: $token');
    if (token != null) {
      setState(() {
        _token = token;
        bloc!.setFCMToken(_token!);
      });
    }
  }

  @override
  void initState() {
    _page = mPage;

    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {
          goToLogin(context);
        }
      }
    });
    bloc!.getCategories();
    bloc!.getProfile();
    _pageController = PageController(initialPage: _page);

    super.initState();
    FirebaseMessaging.instance.getToken().then(setToken);
    _tokenStream = FirebaseMessaging.instance.onTokenRefresh;
    _tokenStream!.listen(setToken);
    FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {
      if (message != null) {
        showDialogNotify(
            context, message.notification!.title!, message.notification!.body!);
      }
    });
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification notification = message.notification!;
      AndroidNotification android = message.notification!.android!;
      showDialogNotify(
          context, message.notification!.title!, message.notification!.body!);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('A new onMessageOpenedApp event was published!');
      showDialogNotify(
          context, message.notification!.title!, message.notification!.body!);
    });
  }

  void showDialogNotify(
      BuildContext context, String title, String content) async {
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'Close',
            style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setWidth(17),
                fontWeight: FontWeight.w700),
          ),
        ),
        title: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        message: Text(
          content,
          style: TextStyle(
            color: Color(0xff333333),
            fontSize: ScreenUtil().setWidth(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      floatingActionButton: FloatingActionButton(
          child: Icon(Icons.headset_mic),
          backgroundColor: primary,
          onPressed: () {
            initPlugin();
          }),
      body: Container(
        child: PageView(
          children: _getBottomMenuList(),
          pageSnapping: true,
          controller: _pageController,
          onPageChanged: (int index) {
            setState(() {
              _page = index;
            });
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: _getNavBarItems(),
        onTap: _navigationTapped,
        backgroundColor: Colors.white,
        showUnselectedLabels: true,
        selectedItemColor: Color(0xff2BB473),
        unselectedItemColor: Color(0xff6C757D),
        unselectedLabelStyle: TextStyle(
            fontSize: ScreenUtil().setSp(10), color: Color(0xff6C757D)),
        selectedLabelStyle: TextStyle(
            fontSize: ScreenUtil().setSp(10), color: Color(0xff2BB473)),
        currentIndex: _page,
      ),
    );
  }

  void _navigationTapped(int page) {
    _pageController?.animateToPage(page,
        duration: const Duration(milliseconds: 300), curve: Curves.ease);
  }

  List<Widget> _getBottomMenuList() {
    return <Widget>[
      ThemeConsumer(child: AllRequestPage()),
      ThemeConsumer(child: RequestMainPage()),
      ThemeConsumer(child: OffersMainPage()),
      ThemeConsumer(child: CommunityMainPage()),
      ThemeConsumer(
          child: DealsMainPage(
        userId: '',
      )),

      // ThemeConsumer(child: ProfilePage()),
    ];
  }

  @override
  void dispose() {
    super.dispose();
    _pageController?.dispose();
  }

  List<BottomNavigationBarItem> _getNavBarItems() {
    return [
      BottomNavigationBarItem(
          activeIcon: SvgPicture.asset('assets/icon_home_active.svg'),
          icon: SvgPicture.asset('assets/icon_home.svg'),
          title: Text('Home')),
      BottomNavigationBarItem(
          activeIcon: SvgPicture.asset('assets/icon_requests_active.svg'),
          icon: SvgPicture.asset('assets/icon_requests.svg'),
          title: Text('Requests')),
      BottomNavigationBarItem(
          activeIcon: SvgPicture.asset('assets/icon_offers_active.svg'),
          icon: SvgPicture.asset('assets/icon_offers.svg'),
          title: Text('Bids')),
      BottomNavigationBarItem(
          activeIcon: SvgPicture.asset('assets/icon_communities_active.svg'),
          icon: SvgPicture.asset('assets/icon_communities.svg'),
          title: Text('Communities')),
      BottomNavigationBarItem(
          activeIcon:
              SvgPicture.asset('assets/icon_profile_my_deals_active.svg'),
          icon: SvgPicture.asset('assets/icon_profile_my_deals.svg'),
          title: Text('My Deals')),
      // BottomNavigationBarItem(
      //     activeIcon: SvgPicture.asset('assets/icon_profile_active.svg'),
      //     icon: SvgPicture.asset('assets/icon_profile.svg'),
      //     title: Text('My VendeeX')),

      // BottomNavigationBarItem(icon: Icon(Icons.chat), title: Text('Chat'))
    ];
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
