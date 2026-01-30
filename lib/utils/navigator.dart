import 'package:flutter/material.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/register_user.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/ui/PhotoViewPage.dart';
import 'package:vendeex_mobile_app/ui/auth/AllRequestUnloginUserPage.dart';
import 'package:vendeex_mobile_app/ui/auth/DetailRequestUnLoginUserPage.dart';
import 'package:vendeex_mobile_app/ui/auth/ForgotPasswordPage.dart';
import 'package:vendeex_mobile_app/ui/auth/MainPage.dart';
import 'package:vendeex_mobile_app/ui/auth/RegisterPage.dart';
import 'package:vendeex_mobile_app/ui/auth/RegisterStepTwoPage.dart';
import 'package:vendeex_mobile_app/ui/deals/DealsMainPage.dart';
import 'package:vendeex_mobile_app/ui/home/HomePage.dart';
import 'package:vendeex_mobile_app/ui/profile/FaqWeb.dart';
import 'package:vendeex_mobile_app/ui/profile/HowItWorksPage.dart';
import 'package:vendeex_mobile_app/ui/profile/MainProfilePage.dart';
import 'package:vendeex_mobile_app/ui/profile/SettingsPage.dart';
import 'package:vendeex_mobile_app/ui/report/ReportPage.dart';
import 'package:vendeex_mobile_app/ui/request/DetailRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/FilterRequestInCommunityPage.dart';
import 'package:vendeex_mobile_app/ui/request/FilterRequestPage.dart';
import 'package:vendeex_mobile_app/ui/auth/WelcomePage.dart';

goToAgreement(BuildContext context) {
  //_pushWidgetWithFade(context, LicenseAgreementPage());
}

goToDeals(BuildContext context, {required String userId}) {
  _pushWidgetWithFade(
      context,
      DealsMainPage(
        userId: userId,
      ));
}

_pushReplacementNamed(BuildContext context, Widget widget) {
  //Navigator.pushReplacementNamed(context, routeName);
  Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
          pageBuilder: (BuildContext context, Animation animation,
              Animation secondaryAnimation) {
            return ThemeConsumer(child: widget);
          }),
      (route) => false);
}

goToRegister(BuildContext context) {
  _pushReplacementNamed(context, RegisterPage(type: 0,));
}

goToRegisterStepTwo(BuildContext context, RegisterUser registerUser, int type) {
  _pushWidgetWithFade(
      context,
      RegisterStepTwoPage(
        registerUser: registerUser,
        type: type,
      ));
}

goToSettings(BuildContext context) {
  _pushWidgetWithFade(context, SettingsPage());
}

goResetPassword(BuildContext context) {
  _pushWidgetWithFade(context, ForgotPasswordPage());
}

goToFaq(BuildContext context, String url) {
  _pushWidgetWithFade(
      context,
      FaqWebPage(
        url: url,
      ));
}

goToHowItWorks(BuildContext context) {
  _pushWidgetWithFade(context, HowItWorksPage());
}

goToFilterRequest(BuildContext context) {
  _pushWidgetWithFade(context, FilterRequestPage());
}

goToProfile(BuildContext context) {
  _pushWidgetWithFade(context, MainProfilePage());
}

goToFilterRequestsCommunity(BuildContext context, Community community) {
  _pushWidgetWithFade(
      context,
      FilterRequestInCommunityPage(
        community: community,
      ));
}

goToLogin(BuildContext context) {
  _pushReplacementNamed(context, MainPage());
}

goToWelcomePage(BuildContext context) {
  _pushReplacementNamed(context, WelcomePage());
}

goToLoginNew(BuildContext context) {
  _pushWidgetWithFade(context, MainAuthPage());
}

goToReport(BuildContext context, {required Report report}) {
  _pushWidgetWithFade(
      context,
      ReportPage(
        report: report,
      ));
}

goToHome(BuildContext context, {int page = 0}) {
  _pushReplacementNamed(
      context,
      HomePage(
        mPage: page,
      ));
}

goToDetailRequests(BuildContext context, RequestItem requestItem) {
  _pushWidgetWithFade(
      context,
      DetailRequestPage(
        requestItem: requestItem,
      ));
}

goToDetailRequestsUnLogin(BuildContext context, RequestItem requestItem) {
  _pushWidgetWithFade(
      context,
      DetailRequestUnLoginUserPage(
        requestItem: requestItem,
      ));
}

goToPhotoView(BuildContext context, String image) {
  _pushWidgetWithFade(
      context,
      PhotoViewPage(
        image: image,
      ));
}

//goToCodeScreen(BuildContext context, ActivationCode activationCode) {
//  _pushWidgetWithFade(context, ActivationConfirmPage(activationCode));
//}
//
//goToCreateProfile(BuildContext context, String deviceId) {
//  _pushReplacementNamed(context, CreateProfilePage(deviceId));
//}

//_pushWidgetWithFade(BuildContext context, Widget widget) {
//  Navigator.of(
//    context,
//  ).push(
//    PageRouteBuilder(
//        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
//            FadeTransition(opacity: animation, child: child),
//        pageBuilder: (BuildContext context, Animation animation,
//            Animation secondaryAnimation) {
//          return ThemeConsumer(child: widget);
//        }),
//  );
//}
_pushWidgetWithFade(BuildContext context, Widget widget) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => ThemeConsumer(child: widget)),
  );
}
