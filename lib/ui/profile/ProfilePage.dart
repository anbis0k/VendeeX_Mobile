import 'dart:collection';
import 'package:intl/intl.dart';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';

import 'package:step_progress_indicator/step_progress_indicator.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/auth/ConfirmCodePage.dart';
import 'package:vendeex_mobile_app/ui/profile/ChangePasswordPage.dart';
import 'package:vendeex_mobile_app/ui/profile/EditMyContactsPage.dart';
import 'package:vendeex_mobile_app/ui/profile/EditVendorPage.dart';
import 'package:vendeex_mobile_app/ui/profile/EditMyInfoContactsPage.dart';
import 'package:vendeex_mobile_app/ui/profile/EditProfilePage.dart';
import 'package:vendeex_mobile_app/ui/profile/profile_bloc.dart';
import 'package:vendeex_mobile_app/ui/stripe/StripeUserWeb.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/image_picker_type.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:path/path.dart' as path;

class ProfilePage extends StatefulWidget {
  @override
  _ProfileState createState() => _ProfileState();
}

class _ProfileState extends WidgetSate<ProfilePage, ProfileBloc> {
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

  goToEditVendorInfo(
      BuildContext context, VendorEditInfo vendorEditInfo, int type) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
              child: EditVendorPage(vendorInfo: vendorEditInfo, type: type))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        bloc!.getProfile();
      }
    }
  }

  goToEditInfoContacts(BuildContext context, String email, String phone) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: EditMyInfoContactsPage(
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
  redirectToStripeWeb(
      BuildContext context, String url) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
              child: StripeUserWebPage(url: url))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {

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
            firstName = _profile!.firstName??'';
            lastName = _profile!.lastName??'';
            userName = _profile!.username??'';
            email = _profile!.email??"";
            phoneUser = _profile!.phone??"";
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
      } else if (data is RequestPhoneVerify) {
        verifyCode.token = data.token;
        goToConfirmCode(verifyCode);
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
      else if (data is StripeLink) {
        redirectToStripeWeb(context, data.url);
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

  goToConfirmCode(VerifyCode verifyCode) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: ConfirmCodePage(
                verifyCode: verifyCode,
                typeConfirm: TypeConfirm.VerifyPhone,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        bloc!.getProfile();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 3.0,
        title: Text(
          "Edit Profile",
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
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
                                      margin: EdgeInsets.only(
                                          top: ScreenUtil().setWidth(16)),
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
                                              Positioned(
                                                child: Center(
                                                  child: GFIconButton(
                                                      icon: Icon(
                                                        !_profile!.isAvatar!
                                                            ? Icons
                                                                .edit_outlined
                                                            : Icons
                                                                .upload_rounded,
                                                        color:
                                                            Color(0xff2BB473),
                                                      ),
                                                      alignment:
                                                          Alignment.center,
                                                      color: Colors.white,
                                                      borderSide: BorderSide(
                                                          color:
                                                              Color(0xff2BB473),
                                                          width: 1.0),
                                                      size: ScreenUtil()
                                                          .setWidth(32),
                                                      shape: GFIconButtonShape
                                                          .circle,
                                                      onPressed: () {
                                                        showModalBottomSheet<
                                                                void>(
                                                            context: context,
                                                            builder:
                                                                (BuildContext
                                                                    context) {
                                                              return ImagePickerHelper(
                                                                isCropped: true,
                                                                size: Size(
                                                                    300, 300),
                                                                onDone: (file) {
                                                                  if (file ==
                                                                      null) {
                                                                    print(null);
                                                                  } else {
                                                                    setState(
                                                                        () {
                                                                      bloc!.uploadAvatar(
                                                                          file
                                                                              .path,
                                                                          path.basename(
                                                                              file.path));
                                                                    });
                                                                  }
                                                                },
                                                              );
                                                            });
                                                      }),
                                                ),
                                                bottom: 0,
                                                right: 0,
                                              )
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
                                                  height: ScreenUtil()
                                                      .setHeight(2),
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                        child:
                                                        Container()),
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
                                    Container(
                                      margin: EdgeInsets.only(
                                          top: ScreenUtil().setHeight(45)),
                                      padding: EdgeInsets.all(
                                          ScreenUtil().setWidth(15)),
                                      child: _profile!.type == 0
                                          ? Column(
                                              children: [
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: <Widget>[
                                                    Expanded(
                                                      flex: 1,
                                                      child: Text(
                                                        S
                                                            .of(context)
                                                            .personalData,
                                                        maxLines: 1,
                                                        style: TextStyle(
                                                            color: Color(
                                                                0xff2A6E91),
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            fontSize:
                                                                ScreenUtil()
                                                                    .setSp(15)),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      flex: 0,
                                                      child: GFIconButton(
                                                          size: 28,
                                                          shape:
                                                              GFIconButtonShape
                                                                  .standard,
                                                          icon:
                                                              SvgPicture.asset(
                                                            icEditProfile,
                                                            color: primary,
                                                            fit: BoxFit.fill,
                                                          ),
                                                          iconSize: 28,
                                                          type: GFButtonType
                                                              .transparent,
                                                          onPressed: () {
                                                            if (!AppUtils
                                                                .isFastDoubleClick()) {
                                                              var editProfile = EditProfileData(
                                                                  firstName:
                                                                      firstName,
                                                                  lastName:
                                                                      lastName,
                                                                  username:
                                                                      userName,
                                                                  countryCode:
                                                                      countryCode,
                                                                  name: _profile!
                                                                      .name,
                                                                  address: _profile!
                                                                      .address,
                                                                  registrationNumber:
                                                                      _profile!
                                                                          .registrationNumber);
                                                              goToEditProfile(
                                                                  context,
                                                                  editProfile,
                                                                  countries,
                                                                  avatar,
                                                                  _profile!
                                                                      .type!);
                                                            }
                                                          }),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: ScreenUtil()
                                                      .setHeight(15),
                                                ),
                                                lineBasicInformation(
                                                    'assets/icon_full_name.svg',
                                                    '$firstName $lastName',
                                                    'Full Name'),
                                                SizedBox(
                                                  height: ScreenUtil()
                                                      .setHeight(15),
                                                ),
                                                lineBasicInformation(
                                                  'assets/icon_username.svg',
                                                  '$userName',
                                                  S.of(context).userName,
                                                ),
                                                SizedBox(
                                                  height: ScreenUtil()
                                                      .setHeight(15),
                                                ),
                                                lineBasicInformation(
                                                  'assets/icon_country.svg',
                                                  '$countryTitle',
                                                  S.of(context).country,
                                                ),
                                              ],
                                            )
                                          : (_profile!.type == 1
                                              ? Column(
                                                  children: [
                                                    Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: <Widget>[
                                                        Expanded(
                                                          flex: 1,
                                                          child: Text(
                                                            "Business information",
                                                            maxLines: 1,
                                                            style: TextStyle(
                                                                color: Color(
                                                                    0xff2A6E91),
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                fontSize:
                                                                    ScreenUtil()
                                                                        .setSp(
                                                                            15)),
                                                          ),
                                                        ),
                                                        Expanded(
                                                          flex: 0,
                                                          child: GFIconButton(
                                                              size: 28,
                                                              shape:
                                                                  GFIconButtonShape
                                                                      .standard,
                                                              icon: SvgPicture
                                                                  .asset(
                                                                icEditProfile,
                                                                color: primary,
                                                                fit:
                                                                    BoxFit.fill,
                                                              ),
                                                              iconSize: 28,
                                                              type: GFButtonType
                                                                  .transparent,
                                                              onPressed: () {
                                                                if (!AppUtils
                                                                    .isFastDoubleClick()) {
                                                                  var editProfile = EditProfileData(
                                                                      firstName:
                                                                          firstName,
                                                                      lastName:
                                                                          lastName,
                                                                      username:
                                                                          userName,
                                                                      countryCode:
                                                                          countryCode,
                                                                      name: _profile!
                                                                          .name,
                                                                      address:
                                                                          _profile!
                                                                              .address,
                                                                      registrationNumber:
                                                                          _profile!
                                                                              .registrationNumber);
                                                                  goToEditProfile(
                                                                      context,
                                                                      editProfile,
                                                                      countries,
                                                                      avatar,
                                                                      _profile!
                                                                          .type!);
                                                                }
                                                              }),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    lineBasicInformation(
                                                        'assets/icon_full_name.svg',
                                                        '${_profile!.name}',
                                                        'Business Name'),
                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    lineBasicInformation(
                                                      'assets/icon_number.svg',
                                                      '${_profile!.registrationNumber}',
                                                      "Business Registration Number",
                                                    ),
                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    lineBasicInformation(
                                                      'assets/icon_country.svg',
                                                      '${_profile!.address}',
                                                      "Registered Address of Business",
                                                    ),
                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    lineBasicInformation(
                                                      'assets/icon_username.svg',
                                                      '${_profile!.username}',
                                                      "Administrator of Vendeex Account",
                                                    ),
                                                  ],
                                                )
                                              : Column(
                                                  children: [
                                                    Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: <Widget>[
                                                        Expanded(
                                                          flex: 1,
                                                          child: Text(
                                                            "Charity information",
                                                            maxLines: 1,
                                                            style: TextStyle(
                                                                color: Color(
                                                                    0xff2A6E91),
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                fontSize:
                                                                    ScreenUtil()
                                                                        .setSp(
                                                                            15)),
                                                          ),
                                                        ),
                                                        Expanded(
                                                          flex: 0,
                                                          child: GFIconButton(
                                                              size: 28,
                                                              shape:
                                                                  GFIconButtonShape
                                                                      .standard,
                                                              icon: SvgPicture
                                                                  .asset(
                                                                icEditProfile,
                                                                color: primary,
                                                                fit:
                                                                    BoxFit.fill,
                                                              ),
                                                              iconSize: 28,
                                                              type: GFButtonType
                                                                  .transparent,
                                                              onPressed: () {
                                                                if (!AppUtils
                                                                    .isFastDoubleClick()) {
                                                                  var editProfile = EditProfileData(
                                                                      firstName:
                                                                          firstName,
                                                                      lastName:
                                                                          lastName,
                                                                      username:
                                                                          userName,
                                                                      countryCode:
                                                                          countryCode,
                                                                      name: _profile!
                                                                          .name,
                                                                      address:
                                                                          _profile!
                                                                              .address,
                                                                      registrationNumber:
                                                                          _profile!
                                                                              .registrationNumber);
                                                                  goToEditProfile(
                                                                      context,
                                                                      editProfile,
                                                                      countries,
                                                                      avatar ,
                                                                      _profile!
                                                                          .type!);
                                                                }
                                                              }),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    lineBasicInformation(
                                                        'assets/icon_full_name.svg',
                                                        '${_profile!.name}',
                                                        'Charity Name'),
                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    lineBasicInformation(
                                                      'assets/icon_number.svg',
                                                      '${_profile!.registrationNumber}',
                                                      "Charity Registration Number",
                                                    ),
                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    lineBasicInformation(
                                                      'assets/icon_country.svg',
                                                      '${_profile!.address}',
                                                      "Registered Address of Charity",
                                                    ),
                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    lineBasicInformation(
                                                      'assets/icon_username.svg',
                                                      '${_profile!.username}',
                                                      "Administrator of Vendeex Account",
                                                    ),
                                                  ],
                                                )),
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
                                    Container(
                                      margin: EdgeInsets.only(
                                          top: ScreenUtil().setHeight(15)),
                                      padding: EdgeInsets.all(
                                          ScreenUtil().setWidth(15)),
                                      child: Column(
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: <Widget>[
                                              Expanded(
                                                flex: 1,
                                                child: Text(
                                                  "Vendor information",
                                                  maxLines: 1,
                                                  style: TextStyle(
                                                      color: Color(0xff2A6E91),
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: ScreenUtil()
                                                          .setSp(15)),
                                                ),
                                              ),
                                              Visibility(
                                                child: Expanded(
                                                  flex: 0,
                                                  child: GFIconButton(
                                                      size: 28,
                                                      shape: GFIconButtonShape
                                                          .standard,
                                                      icon: SvgPicture.asset(
                                                        icEditProfile,
                                                        color: primary,
                                                        fit: BoxFit.fill,
                                                      ),
                                                      iconSize: 28,
                                                      type: GFButtonType
                                                          .transparent,
                                                      onPressed: () {
                                                        if (!AppUtils
                                                            .isFastDoubleClick()) {
                                                          goToEditVendorInfo(
                                                              context,
                                                              VendorEditInfo(
                                                                  address: _profile!
                                                                      .address,
                                                                  postalcode:
                                                                      _profile!
                                                                          .postalcode,

                                                                  dob: _profile!
                                                                      .dob),
                                                              _profile!.type!);
                                                        }
                                                      }),
                                                ),
                                                visible: _profile!.isVendor!,
                                              )
                                            ],
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(15),
                                          ),
                                          (_profile!.isVendor!)
                                              ? Column(
                                                  children: [
                                                    lineBasicInformation(
                                                        "assets/icon_country.svg",
                                                        _profile!.address!,
                                                        "Address"),
                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    lineBasicInformation(
                                                        "assets/icon_postal_code.svg",
                                                        _profile!.postalcode!,
                                                        "Postal Code"),

                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    lineBasicInformation(
                                                        "assets/icon_calendar_event.svg",
                                                        DateFormat("dd MMM, yyyy").format(DateFormat("dd/MM/yyyy").parse(_profile!.dob!)),
                                                        "Date of Birthday"),
                                                    SizedBox(
                                                      height: ScreenUtil()
                                                          .setHeight(15),
                                                    ),
                                                    Padding(
                                                      child: GFButton(
                                                        onPressed: () {
                                                          bloc!.getStripeLink();
                                                        },
                                                        child: Row(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                          children: [
                                                            SizedBox(
                                                              width:
                                                              ScreenUtil()
                                                                  .setWidth(
                                                                  15),
                                                            ),
                                                            SvgPicture.asset(
                                                              "assets/icon_stripe.svg",),
                                                            SizedBox(
                                                              width:
                                                              ScreenUtil()
                                                                  .setWidth(
                                                                  15),
                                                            ),
                                                            Expanded(
                                                              child: Text(
                                                                  'View Stripe Payments',
                                                                  style:
                                                                  TextStyle(
                                                                    color: Color(0xff215274),
                                                                    fontSize: ScreenUtil()
                                                                        .setSp(
                                                                        14),
                                                                    fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                  )),
                                                            ),
                                                            SvgPicture.asset(
                                                                "assets/icon_arrow_go_white.svg", color: Color(0xff215274),),
                                                            SizedBox(
                                                              width:
                                                              ScreenUtil()
                                                                  .setWidth(
                                                                  15),
                                                            ),
                                                          ],
                                                        ),
                                                        shape: GFButtonShape
                                                            .standard,
                                                        color:
                                                        Color(0xffFAFCFC),
                                                        borderSide: BorderSide(color:Color(0xffE8EEF4),width: ScreenUtil().setWidth(1) ),
                                                        size: ScreenUtil()
                                                            .setWidth(48),
                                                      ),
                                                      padding: EdgeInsets.only(
                                                          left: ScreenUtil()
                                                              .setWidth(43),
                                                          right: ScreenUtil()
                                                              .setWidth(43)),
                                                    )
                                                  ],
                                                )
                                              : Column(
                                                  children: [
                                                    GestureDetector(
                                                      child: lineBasicInformation(
                                                          "assets/icon_personal_id.svg",
                                                          "Please, provide 'Vendor Information' to have the opportunity of giving offers and make deals.",
                                                          ""),
                                                      onTap: () {},
                                                    ),
                                                    Padding(
                                                      child: GFButton(
                                                        onPressed: () {
                                                          goToEditVendorInfo(
                                                              context,
                                                              VendorEditInfo(
                                                                  address: _profile!
                                                                      .address,
                                                                  postalcode:
                                                                      _profile!
                                                                          .postalcode,

                                                                  dob: _profile!
                                                                      .dob),
                                                              _profile!.type!);
                                                        },
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            SizedBox(
                                                              width:
                                                                  ScreenUtil()
                                                                      .setWidth(
                                                                          15),
                                                            ),
                                                            Expanded(
                                                              child: Text(
                                                                  'Provide Vendor Info',
                                                                  style:
                                                                      TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize: ScreenUtil()
                                                                        .setSp(
                                                                            14),
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                  )),
                                                            ),
                                                            SvgPicture.asset(
                                                                "assets/icon_arrow_go_white.svg"),
                                                            SizedBox(
                                                              width:
                                                                  ScreenUtil()
                                                                      .setWidth(
                                                                          15),
                                                            ),
                                                          ],
                                                        ),
                                                        shape: GFButtonShape
                                                            .standard,
                                                        color:
                                                            Color(0xff215274),
                                                        size: ScreenUtil()
                                                            .setWidth(48),
                                                      ),
                                                      padding: EdgeInsets.only(
                                                          left: ScreenUtil()
                                                              .setWidth(43),
                                                          right: ScreenUtil()
                                                              .setWidth(43)),
                                                    )
                                                  ],
                                                ),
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
                                    Visibility(
                                      child: Container(
                                        margin: EdgeInsets.only(
                                            top: ScreenUtil().setHeight(15)),
                                        padding: EdgeInsets.all(
                                            ScreenUtil().setWidth(15)),
                                        child: Column(
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: <Widget>[
                                                Expanded(
                                                  flex: 1,
                                                  child: Text(
                                                    _profile!.type == 1
                                                        ? "Business Details"
                                                        : "Charity Details",
                                                    maxLines: 1,
                                                    style: TextStyle(
                                                        color:
                                                            Color(0xff2A6E91),
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: ScreenUtil()
                                                            .setSp(15)),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 0,
                                                  child: GFIconButton(
                                                      size: 28,
                                                      shape: GFIconButtonShape
                                                          .standard,
                                                      icon: SvgPicture.asset(
                                                        icEditProfile,
                                                        color: primary,
                                                        fit: BoxFit.fill,
                                                      ),
                                                      iconSize: 28,
                                                      type: GFButtonType
                                                          .transparent,
                                                      onPressed: () {
                                                        if (!AppUtils
                                                            .isFastDoubleClick()) {
                                                          goToEditInfoContacts(
                                                              context,
                                                              _profile!
                                                                  .infoEmail!,
                                                              _profile!
                                                                  .infoPhone!);
                                                        }
                                                      }),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                SvgPicture.asset(
                                                  'assets/icon_e_mail.svg',
                                                  width:
                                                      ScreenUtil().setWidth(28),
                                                  height:
                                                      ScreenUtil().setWidth(28),
                                                  fit: BoxFit.contain,
                                                ),
                                                SizedBox(
                                                  width:
                                                      ScreenUtil().setWidth(15),
                                                ),
                                                Expanded(
                                                  child: Column(
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Text(
                                                            '${_profile!.infoEmail}',
                                                            style: TextStyle(
                                                              color: Color(
                                                                  0xff131415),
                                                              fontSize:
                                                                  ScreenUtil()
                                                                      .setSp(
                                                                          15),
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            width: ScreenUtil()
                                                                .setWidth(15),
                                                          ),
                                                        ],
                                                      ),
                                                      Text(
                                                        "eMail for Official Correspondence",
                                                        style: TextStyle(
                                                          color:
                                                              Color(0xff6C757D),
                                                          fontSize: ScreenUtil()
                                                              .setSp(12),
                                                        ),
                                                      ),
                                                    ],
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height:
                                                  ScreenUtil().setHeight(15),
                                            ),
                                            GestureDetector(
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    SvgPicture.asset(
                                                      'assets/icon_phone.svg',
                                                      width: ScreenUtil()
                                                          .setWidth(28),
                                                      height: ScreenUtil()
                                                          .setWidth(28),
                                                      fit: BoxFit.contain,
                                                    ),
                                                    SizedBox(
                                                      width: ScreenUtil()
                                                          .setWidth(15),
                                                    ),
                                                    Expanded(
                                                      child: Column(
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Text(
                                                                _profile!
                                                                    .infoPhone!,
                                                                style:
                                                                    TextStyle(
                                                                  color: Color(
                                                                      0xff131415),
                                                                  fontSize:
                                                                      ScreenUtil()
                                                                          .setSp(
                                                                              15),
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                width:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            15),
                                                              ),
                                                            ],
                                                          ),
                                                          Text(
                                                            "Business Telephone Number",
                                                            style: TextStyle(
                                                              color: Color(
                                                                  0xff6C757D),
                                                              fontSize:
                                                                  ScreenUtil()
                                                                      .setSp(
                                                                          12),
                                                            ),
                                                          ),
                                                        ],
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                onTap: () {})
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
                                      visible: _profile!.type != 0,
                                    ),
                                    Container(
                                      margin: EdgeInsets.only(
                                          top: ScreenUtil().setHeight(15)),
                                      padding: EdgeInsets.all(
                                          ScreenUtil().setWidth(15)),
                                      child: Column(
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: <Widget>[
                                              Expanded(
                                                flex: 1,
                                                child: Text(
                                                  _profile!.type != 0
                                                      ? "Admin Details"
                                                      : S.of(context).contacts,
                                                  maxLines: 1,
                                                  style: TextStyle(
                                                      color: Color(0xff2A6E91),
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: ScreenUtil()
                                                          .setSp(15)),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 0,
                                                child: GFIconButton(
                                                    size: 28,
                                                    shape: GFIconButtonShape
                                                        .standard,
                                                    icon: SvgPicture.asset(
                                                      icEditProfile,
                                                      color: primary,
                                                      fit: BoxFit.fill,
                                                    ),
                                                    iconSize: 28,
                                                    type: GFButtonType
                                                        .transparent,
                                                    onPressed: () {
                                                      if (!AppUtils
                                                          .isFastDoubleClick()) {
                                                        goToEditContacts(
                                                            context,
                                                            email,
                                                            phoneUser);
                                                      }
                                                    }),
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(15),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              SvgPicture.asset(
                                                'assets/icon_e_mail.svg',
                                                width:
                                                    ScreenUtil().setWidth(28),
                                                height:
                                                    ScreenUtil().setWidth(28),
                                                fit: BoxFit.contain,
                                              ),
                                              SizedBox(
                                                width:
                                                    ScreenUtil().setWidth(15),
                                              ),
                                              Expanded(
                                                child: Column(
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Text(
                                                          '$email',
                                                          style: TextStyle(
                                                            color: Color(
                                                                0xff131415),
                                                            fontSize:
                                                                ScreenUtil()
                                                                    .setSp(15),
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          width: ScreenUtil()
                                                              .setWidth(15),
                                                        ),
                                                        isEmailVerified
                                                            ? SvgPicture.asset(
                                                                'assets/icon_verified.svg',
                                                                height:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            16),
                                                                width:
                                                                    ScreenUtil()
                                                                        .setWidth(
                                                                            16),
                                                              )
                                                            : Icon(
                                                                Icons.clear,
                                                                size: ScreenUtil()
                                                                    .setWidth(
                                                                        16),
                                                                color:
                                                                    Colors.red,
                                                              )
                                                      ],
                                                    ),
                                                    Text(
                                                      _profile!.type != 0
                                                          ? "eMail of Vx Administrator"
                                                          : S.of(context).email,
                                                      style: TextStyle(
                                                        color:
                                                            Color(0xff6C757D),
                                                        fontSize: ScreenUtil()
                                                            .setSp(12),
                                                      ),
                                                    ),
                                                  ],
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(15),
                                          ),
                                          GestureDetector(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                SvgPicture.asset(
                                                  'assets/icon_phone.svg',
                                                  width:
                                                      ScreenUtil().setWidth(28),
                                                  height:
                                                      ScreenUtil().setWidth(28),
                                                  fit: BoxFit.contain,
                                                ),
                                                SizedBox(
                                                  width:
                                                      ScreenUtil().setWidth(15),
                                                ),
                                                Expanded(
                                                  child: Column(
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Text(
                                                            '$phoneUser',
                                                            style: TextStyle(
                                                              color: Color(
                                                                  0xff131415),
                                                              fontSize:
                                                                  ScreenUtil()
                                                                      .setSp(
                                                                          15),
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            width: ScreenUtil()
                                                                .setWidth(15),
                                                          ),
                                                          isPhoneVerified
                                                              ? SvgPicture
                                                                  .asset(
                                                                  'assets/icon_verified.svg',
                                                                  height: ScreenUtil()
                                                                      .setWidth(
                                                                          16),
                                                                  width: ScreenUtil()
                                                                      .setWidth(
                                                                          16),
                                                                )
                                                              : Icon(
                                                                  Icons.clear,
                                                                  size: ScreenUtil()
                                                                      .setWidth(
                                                                          16),
                                                                  color: Colors
                                                                      .red,
                                                                )
                                                        ],
                                                      ),
                                                      Text(
                                                        _profile!.type != 0
                                                            ? "Mobile Phone for Vx Administrator"
                                                            : S
                                                                .of(context)
                                                                .yourPhoneNumber,
                                                        style: TextStyle(
                                                          color:
                                                              Color(0xff6C757D),
                                                          fontSize: ScreenUtil()
                                                              .setSp(12),
                                                        ),
                                                      ),
                                                    ],
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            onTap: !isPhoneVerified
                                                ? () {
                                                    if (!AppUtils
                                                        .isFastDoubleClick()) {
                                                      bloc!.phoneVerification();
                                                    }
                                                  }
                                                : null,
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
                                    Container(
                                      margin: EdgeInsets.only(
                                          top: ScreenUtil().setHeight(15)),
                                      padding: EdgeInsets.all(
                                          ScreenUtil().setWidth(15)),
                                      child: Column(
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: <Widget>[
                                              Expanded(
                                                flex: 1,
                                                child: Text(
                                                  S.of(context).changePassword,
                                                  maxLines: 1,
                                                  style: TextStyle(
                                                      color: Color(0xff2A6E91),
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: ScreenUtil()
                                                          .setSp(15)),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 0,
                                                child: GFIconButton(
                                                    size: 28,
                                                    shape: GFIconButtonShape
                                                        .standard,
                                                    icon: SvgPicture.asset(
                                                      icEditProfile,
                                                      color: primary,
                                                      fit: BoxFit.fill,
                                                    ),
                                                    iconSize: 28,
                                                    type: GFButtonType
                                                        .transparent,
                                                    onPressed: () {
                                                      if (!AppUtils
                                                          .isFastDoubleClick()) {
                                                        goToChangePassword(
                                                            context);
                                                      }
                                                    }),
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(15),
                                          ),
                                          lineBasicInformation(
                                              'assets/icon_password.svg',
                                              '************',
                                              S.of(context).password),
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
                                    // Container(
                                    //   margin: EdgeInsets.only(
                                    //       top: ScreenUtil().setHeight(10)),
                                    //   padding: EdgeInsets.all(
                                    //       ScreenUtil().setWidth(15)),
                                    //   child: Column(
                                    //     children: [
                                    //       GestureDetector(
                                    //         child: Row(
                                    //           mainAxisAlignment:
                                    //               MainAxisAlignment.start,
                                    //           crossAxisAlignment:
                                    //               CrossAxisAlignment.start,
                                    //           children: [
                                    //             Expanded(
                                    //               child: Text(
                                    //                 'Log Out',
                                    //                 style: TextStyle(
                                    //                   color: Color(0xff131415),
                                    //                   fontWeight:
                                    //                       FontWeight.w700,
                                    //                   fontSize: ScreenUtil()
                                    //                       .setSp(15),
                                    //                 ),
                                    //               ),
                                    //             ),
                                    //             SvgPicture.asset(
                                    //               'assets/icon_log_out_new.svg',
                                    //               width:
                                    //                   ScreenUtil().setWidth(24),
                                    //               height:
                                    //                   ScreenUtil().setWidth(24),
                                    //               fit: BoxFit.contain,
                                    //             ),
                                    //           ],
                                    //         ),
                                    //         onTap: () {
                                    //           showDialogExit();
                                    //         },
                                    //       )
                                    //     ],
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
                                        top: ScreenUtil().setHeight(10),
                                        bottom: ScreenUtil().setHeight(10),
                                      ),
                                      padding: EdgeInsets.all(
                                          ScreenUtil().setWidth(15)),
                                      child: GestureDetector(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'Delete Account',
                                                style: TextStyle(
                                                  color: Color(0xff131415),
                                                  fontWeight: FontWeight.w700,
                                                  fontSize:
                                                      ScreenUtil().setSp(15),
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: ScreenUtil().setWidth(15),
                                            ),
                                            SvgPicture.asset(
                                              'assets/icon_log_out.svg',
                                              width: ScreenUtil().setWidth(24),
                                              height: ScreenUtil().setWidth(24),
                                              fit: BoxFit.contain,
                                            ),
                                          ],
                                        ),
                                        onTap: () {
                                          showDialogDeleteAccount();
                                        },
                                      ),
                                    )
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

  void showDialogDeleteAccount() async {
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
            SvgPicture.asset('assets/icon_delete_account_dialog.svg',  ),
            Text(
              'Are you sure you want to delete account?',
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        message: Text(
          'Once you confirm, all of your account data will be permanently deleted',
          style: TextStyle(
            color: Color(0xff333333),
            fontSize: ScreenUtil().setWidth(14),
          ),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              bloc!.deleteAccount(VerifyCode());
            },
            child: Text(
              'Delete Account',
              style: TextStyle(
                  color: Color(0xffF46767),
                  fontSize: ScreenUtil().setWidth(17),
                  fontWeight: FontWeight.w700),
            ),
          )
        ],
      ),
    );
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
}
