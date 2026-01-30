import 'dart:collection';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:step_progress_indicator/step_progress_indicator.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/contants.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/ui/profile/ChangePasswordPage.dart';
import 'package:vendeex_mobile_app/ui/profile/EditMyContactsPage.dart';
import 'package:vendeex_mobile_app/ui/profile/EditProfilePage.dart';
import 'package:vendeex_mobile_app/ui/profile/profile_bloc.dart';
import 'package:vendeex_mobile_app/ui/profile/ProfilePage.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:path/path.dart' as path;

class MainProfilePage extends StatefulWidget {
  @override
  _MainProfileState createState() => _MainProfileState();
}

class _MainProfileState extends WidgetSate<MainProfilePage, ProfileBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  final String assetIcUser = 'assets/ic_user.svg';
  final String icEditProfile = 'assets/ic_edit.svg';
  final String icContact = 'assets/ic_contact.svg';
  final String icogOut = 'assets/logout.svg';
  final String icSecurity = 'assets/ic_security.svg';
  final String forwardArrow = 'assets/forward_arrow.svg';
  VerifyCode verifyCode = VerifyCode();
  UserProfile? _profile;
  String firstName = '';
  String lastName = '';
  String userName = "";
  String? countryCode;
  String countryTitle = "";
  String email = "";
  String phoneUser = "";
  String avatar = "";
  bool isEmailVerified = false;
  bool isPhoneVerified = false;
  bool isVendor = false;
  bool isActive = true;
  bool isAvatar = true;
  int myScore = 0;
  HashMap<String, dynamic> countries = HashMap();

  @override
  void dispose() {
    super.dispose();
  }

  goToEditProfile(BuildContext context, EditProfileData editProfileData,
      HashMap<String, dynamic> countries, String avatar, int type) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
              child:
                  EditProfilePage(editProfileData, countries, avatar, type))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        bloc!.getProfile();
      }
    }
  }

  goToEditContacts(BuildContext context, String email, String phone) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: EditMyContactsPage(
                email: email,
                phoneUser: phone,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        bloc!.getProfile();
      }
    }
  }

  goToChangePassword(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: ChangePasswordPage())),
    );
    if (results != null && results.containsKey('passwordChange')) {
      if (results['passwordChange']) {
        // showDialogChangePassword(context);
        showError("Password has been changed");
      }
    }
  }

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message??'');
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {
          goToLogin(context);
        }
      }
      if (data is RequestProfile) {
        setState(() {
          _profile = data.userProfile;
          if(_profile!=null){
            firstName = _profile!.firstName!;
            lastName = _profile!.lastName!;
            userName = _profile!.username!;
            email = _profile!.email!;
            phoneUser = _profile!.phone!;
            isEmailVerified = _profile!.isEmailVerified!;
            isPhoneVerified = _profile!.isPhoneVerified!;
            isVendor = _profile!.isVendor!;
            isActive = _profile!.isActive!;
            countryCode = _profile!.countryCode;
            isAvatar = _profile!.isAvatar!;
            myScore = (isEmailVerified ? 25 : 0) +
                (isPhoneVerified ? 25 : 0) +(isVendor ? 40 : 0) +
                (isAvatar ? 10 : 0);
            avatar = _profile!.img!;
          }

        });
        bloc!.countries();
      } else if (data is RequestVerify) {
        bloc!.getProfile();
      } else if (data is DeleteAccount) {
        goToLogin(context);
      } else if (data is Countries) {
        setState(() {
          countries = data.countries;
          countryTitle =
              countries.containsKey(countryCode) ? countries[countryCode] : "";
        });
      } else if (data is MyAvatar) {
        setState(() {
          avatar = data.url;
        });
      }
    });
    bloc!.getProfile();
    super.initState();
  }

  verifyFunction(String code) {
    verifyCode.code = code;
    bloc!.verifyCodePhone(verifyCode);
  }

  deleteFunction(String code) {
    verifyCode.code = code;
    bloc!.deleteAccount(verifyCode);
  }

  goToViewProfile() async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: ProfilePage())),
    );
    bloc!.getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "My VendeeX",
          style: TextStyle(
              color: colorText,
              fontSize: ScreenUtil().setSp(34),
              fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      key: _scaffoldKey,
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: _profile != null
                    ? Stack(
                        fit: StackFit.passthrough,
                        children: <Widget>[
                          Container(
                            padding: EdgeInsets.only(
                                top: MediaQuery.of(context).padding.top),
                            width: (MediaQuery.of(context).size.width),
                            height: MediaQuery.of(context).size.height,
                            decoration: BoxDecoration(
                              color: Color(0x0D6ABD92),
                            ),
                          ),
                          SingleChildScrollView(
                            child: Stack(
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
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Stack(
                                            children: [
                                              avatar.contains(".svg")
                                                  ? SvgPicture.network(
                                                      avatar,
                                                      width: ScreenUtil()
                                                          .setWidth(100),
                                                      height: ScreenUtil()
                                                          .setWidth(100),
                                                      fit: BoxFit.fill,
                                                    )
                                                  : ExtendedImage.network(
                                                      avatar,
                                                      width: ScreenUtil()
                                                          .setWidth(100),
                                                      height: ScreenUtil()
                                                          .setWidth(100),
                                                      handleLoadingProgress:
                                                          true,
                                                      shape: BoxShape.circle,
                                                      fit: BoxFit.fill,
                                                      border: Border.all(
                                                          color:
                                                              Color(0xffBFCFCE),
                                                          width: 1.0),
                                                      cache: true,
                                                      loadStateChanged:
                                                          (ExtendedImageState
                                                              state) {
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
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  (_profile!.type == 0)
                                                      ? '$firstName $lastName'
                                                      : (_profile!.type == 1
                                                          ? '${_profile!.name}'
                                                          : "${_profile!.name}"),
                                                  style: TextStyle(
                                                      color: Color(0xff131415),
                                                      fontSize: ScreenUtil()
                                                          .setSp(17),
                                                      fontWeight:
                                                          FontWeight.w700),
                                                ),
                                                SizedBox(
                                                  height: ScreenUtil()
                                                      .setHeight(12),
                                                ),
                                                Row(
                                                  children: [
                                                    Text(
                                                      '$myScore% ',
                                                      style: TextStyle(
                                                          color:
                                                              Color(0xff2A6E91),
                                                          fontSize: ScreenUtil()
                                                              .setSp(12),
                                                          fontWeight:
                                                              FontWeight.w700),
                                                    ),
                                                    Expanded(
                                                        child:
                                                            StepProgressIndicator(
                                                      totalSteps: 100,
                                                      currentStep: myScore,
                                                      size: ScreenUtil()
                                                          .setWidth(8),
                                                      padding: 0,
                                                      selectedColor:
                                                          Color(0xff2A6E91),
                                                      unselectedColor:
                                                          Color(0xffEDEDED),
                                                      roundedEdges:
                                                          Radius.circular(
                                                        ScreenUtil()
                                                            .setWidth(10),
                                                      ),
                                                    ))
                                                  ],
                                                ),
                                                SizedBox(
                                                  height:
                                                      ScreenUtil().setHeight(2),
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                        child: Container()),
                                                    Text(
                                                      'Score',
                                                      style: TextStyle(
                                                          color:
                                                              Color(0xff6C757D),
                                                          fontSize: ScreenUtil()
                                                              .setSp(12),
                                                          fontWeight:
                                                              FontWeight.w700),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    // Container(
                                    //   margin: EdgeInsets.only(
                                    //       top: ScreenUtil().setHeight(61)),
                                    //   padding: EdgeInsets.all(
                                    //       ScreenUtil().setWidth(15)),
                                    //   child: GestureDetector(
                                    //     child: lineTitle(
                                    //         "assets/icon_profile_my_deals.svg",
                                    //         "My Deals"),
                                    //     onTap: () {
                                    //       goToDeals(context,
                                    //           userId: _profile.id);
                                    //     },
                                    //   ),
                                    //   decoration: BoxDecoration(
                                    //     color: Colors.white,
                                    //     boxShadow: [
                                    //       BoxShadow(
                                    //         color: Color(0x80BFCFCE),
                                    //         offset: Offset(0, 1),
                                    //         blurRadius: 4,
                                    //       ),
                                    //     ],
                                    //   ),
                                    // ),

                                    Container(
                                      margin: EdgeInsets.only(
                                          top: ScreenUtil().setHeight(61)),
                                      padding: EdgeInsets.all(
                                          ScreenUtil().setWidth(15)),
                                      child: Column(
                                        children: [
                                          GestureDetector(
                                            child: lineTitle(
                                                "assets/icon_edit_profile.svg",
                                                "Edit Profile"),
                                            onTap: () {
                                              goToViewProfile();
                                            },
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(15),
                                          ),
                                          Divider(
                                            thickness: ScreenUtil().setWidth(1),
                                            height: ScreenUtil().setWidth(1),
                                            color: Color(0xffEDEDED),
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(15),
                                          ),
                                          // GestureDetector(
                                          //   child: lineTitle(
                                          //       "assets/icon_profile_notifications.svg",
                                          //       "Notifications"),
                                          //   onTap: () {},
                                          // ),
                                          // SizedBox(
                                          //   height: ScreenUtil().setHeight(15),
                                          // ),
                                          // Divider(
                                          //   thickness: ScreenUtil().setWidth(1),
                                          //   height: ScreenUtil().setWidth(1),
                                          //   color: Color(0xffEDEDED),
                                          // ),
                                          // SizedBox(
                                          //   height: ScreenUtil().setHeight(15),
                                          // ),
                                          GestureDetector(
                                            child: lineTitle(
                                                "assets/icon_profile_faq_s.svg",
                                                "FAQ’s"),
                                            onTap: () {
                                              goToFaq(context,
                                                  "${Constants.urlServer}/faq");
                                            },
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(15),
                                          ),
                                          Divider(
                                            thickness: ScreenUtil().setWidth(1),
                                            height: ScreenUtil().setWidth(1),
                                            color: Color(0xffEDEDED),
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(15),
                                          ),
                                          GestureDetector(
                                            child: lineTitle(
                                                "assets/icon_profile_how_works.svg",
                                                "How it Works"),
                                            onTap: () {
                                              goToHowItWorks(context);
                                            },
                                          ),
                                          // SizedBox(
                                          //   height: ScreenUtil().setHeight(15),
                                          // ),
                                          // Divider(
                                          //   thickness: ScreenUtil().setWidth(1),
                                          //   height: ScreenUtil().setWidth(1),
                                          //   color: Color(0xffEDEDED),
                                          // ),
                                          // SizedBox(
                                          //   height: ScreenUtil().setHeight(15),
                                          // ),
                                          // GestureDetector(
                                          //   child: lineTitle(
                                          //       "assets/icon_profile_about.svg",
                                          //       "Feedback about App"),
                                          //   onTap: () {},
                                          // ),
                                          // SizedBox(
                                          //   height: ScreenUtil().setHeight(15),
                                          // ),
                                          // Divider(
                                          //   thickness: ScreenUtil().setWidth(1),
                                          //   height: ScreenUtil().setWidth(1),
                                          //   color: Color(0xffEDEDED),
                                          // ),
                                          // SizedBox(
                                          //   height: ScreenUtil().setHeight(15),
                                          // ),
                                          // GestureDetector(
                                          //   child: lineTitle(
                                          //       "assets/icon_profile_contact.svg",
                                          //       "Contact Us"),
                                          //   onTap: () {},
                                          // ),
                                        ],
                                      ),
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
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(15),
                                    ),
                                    Container(
                                      margin: EdgeInsets.only(
                                          top: ScreenUtil().setHeight(10)),
                                      padding: EdgeInsets.all(
                                          ScreenUtil().setWidth(15)),
                                      child: Column(
                                        children: [
                                          GestureDetector(
                                            child: Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment.start,
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'Log Out',
                                                    style: TextStyle(
                                                      color: Color(0xff131415),
                                                      fontWeight:
                                                      FontWeight.w700,
                                                      fontSize: ScreenUtil()
                                                          .setSp(15),
                                                    ),
                                                  ),
                                                ),
                                                SvgPicture.asset(
                                                  'assets/icon_log_out_new.svg',
                                                  width:
                                                  ScreenUtil().setWidth(24),
                                                  height:
                                                  ScreenUtil().setWidth(24),
                                                  fit: BoxFit.contain,
                                                ),
                                              ],
                                            ),
                                            onTap: () {
                                              showDialogExit();
                                            },
                                          )
                                        ],
                                      ),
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
                                    ),
                                  ],
                                ),
                                Positioned(
                                  child: Container(
                                    padding: EdgeInsets.only(
                                        right: ScreenUtil().setWidth(24),
                                        left: ScreenUtil().setWidth(24)),
                                    width: (ScreenUtil().setWidth(346)),
                                    height: ScreenUtil().setHeight(92),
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
                                                  '${_profile!.nps!}',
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
                                                  '${_profile!.countDeal!} Deals',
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
                                          currentStep:
                                              (_profile!.nps! + 100).toInt(),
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
                                                  '${_profile!.nps!}',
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
                            ),
                          ),
                        ],
                      )
                    : Container(),
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  void showError(String? message) {
    _scaffoldKey.currentState!.showSnackBar(SnackBar(
      content: Text(
        message ?? 'error',
        style: TextStyle(
          fontSize: 16,
        ),
        textAlign: TextAlign.center,
      ),
    ));
  }

  void showDialogExit() async {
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
            SvgPicture.asset('assets/icon_log_out_new.svg', width: ScreenUtil().setWidth(48),height: ScreenUtil().setWidth(48), color: Color(0xff2BB473),),
            Text(
              "Are you sure you want to log out?",
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        message: Text("Come back soon",
          style: TextStyle(
              color: Color(0xff333333),
              fontSize: ScreenUtil().setWidth(14),
              fontWeight: FontWeight.w400),),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              bloc!.clearUserData();
              goToLogin(context);
            },
            child: Text(
              'Log Out',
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

  TextStyle styleTitle(BuildContext context) {
    return TextStyle(
        fontSize: ScreenUtil().setSp(13), color: Color(0xff505050));
  }

  TextStyle styleFieldData(BuildContext context) {
    return TextStyle(
        fontSize: ScreenUtil().setSp(15),
        fontWeight: FontWeight.w700,
        color: Color(0xff101010));
  }

  InputDecoration _getInputDecoration(String hintText) {
    return InputDecoration(
      border: OutlineInputBorder(),
      hintText: hintText,
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xfff0f0f0)),
        borderRadius: BorderRadius.circular(8.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xfff0f0f0)),
        borderRadius: BorderRadius.circular(8.0),
      ),
      filled: true,
      contentPadding: EdgeInsets.only(
        right: ScreenUtil().setWidth(26.0),
        left: ScreenUtil().setWidth(26.0),
      ),
      fillColor: Color(0xffF0F0F0),
      hintStyle: textHintRegisterStyle,
    );
  }

  void showDialogDeleteAccount() {
    AwesomeDialog(
        context: context,
        dialogType: DialogType.WARNING,
        animType: AnimType.SCALE,
        btnOkText: "Yes",
        btnCancelText: "Cancel",
        title: "Warning",
        btnOkOnPress: () {
          bloc!.phoneVerification(type: "delete");
        },
        btnCancelOnPress: () {},
        desc:
            "Do you want to delete your account and all data associated with it?")
      ..show();
  }

  Widget lineBasicInformation(
    String icon,
    String text,
    String title,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(
          icon,
          width: ScreenUtil().setWidth(28),
          height: ScreenUtil().setWidth(28),
          fit: BoxFit.contain,
        ),
        SizedBox(
          width: ScreenUtil().setWidth(15),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                text,
                style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setSp(15),
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  color: Color(0xff6C757D),
                  fontSize: ScreenUtil().setSp(12),
                ),
              ),
            ],
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
          ),
        )
      ],
    );
  }

  Widget lineTitle(
    String icon,
    String title,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          icon,
          color: Color(0xff2A6E91),
          width: ScreenUtil().setWidth(28),
          height: ScreenUtil().setWidth(28),
          fit: BoxFit.contain,
        ),
        SizedBox(
          width: ScreenUtil().setWidth(15),
        ),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(15),
            ),
          ),
        )
      ],
    );
  }
}
