import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/ui/profile/profile_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:path/path.dart' as path;

class SettingsPage extends StatefulWidget {
  @override
  _SettingsState createState() => _SettingsState();
}

class _SettingsState extends WidgetSate<SettingsPage, ProfileBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();

  @override
  void dispose() {
    super.dispose();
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
      if (data is DeleteAccount) {
        goToLogin(context);
      }
    });
    bloc!.getProfile();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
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
                child: Stack(
                  children: [
                    Container(
                      padding: EdgeInsets.only(
                          top: MediaQuery
                              .of(context)
                              .padding
                              .top),
                      width: (MediaQuery
                          .of(context)
                          .size
                          .width),
                      height: MediaQuery
                          .of(context)
                          .size
                          .height,
                      decoration: BoxDecoration(
                        color: Color(0x0D6ABD92),
                      ),
                    ),
                    ListView(
                      children: [
                        Container(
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
                          padding: EdgeInsets.only(
                              right: ScreenUtil().setWidth(15),
                              left: ScreenUtil().setWidth(15)),
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                    left: ScreenUtil().setWidth(16),
                                    top: ScreenUtil().setHeight(23),
                                    bottom: ScreenUtil().setHeight(15),
                                    right: ScreenUtil().setWidth(16)),
                                child: Row(
                                  children: [
                                    Expanded(
                                        child: Text(
                                          'Settings',
                                          style: TextStyle(
                                              color: colorText,
                                              fontSize: ScreenUtil().setSp(34),
                                              fontWeight: FontWeight.w700),
                                        ))
                                  ],
                                ),
                              ),
                              lineInformation("FAQ's"),
                              Divider(
                                color: Color(0xffEDEDED),
                                thickness: ScreenUtil().setWidth(1),
                                height: ScreenUtil().setWidth(1),
                              ),
                              lineInformation('Legal Stuff'),
                              Divider(
                                color: Color(0xffEDEDED),
                                thickness: ScreenUtil().setWidth(1),
                                height: ScreenUtil().setWidth(1),
                              ),
                              lineInformation('How it Works'),
                              Divider(
                                color: Color(0xffEDEDED),
                                thickness: ScreenUtil().setWidth(1),
                                height: ScreenUtil().setWidth(1),
                              ),
                              lineInformation('Feedback')
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.only(
                              right: ScreenUtil().setWidth(15),
                              left: ScreenUtil().setWidth(15)),
                          child: GestureDetector(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Delete Account',
                                    style: TextStyle(
                                      color: Color(0xff131415),
                                      fontSize: ScreenUtil().setSp(15),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: ScreenUtil().setWidth(15),
                                ),
                                IconButton(
                                  icon: SvgPicture.asset(
                                      'assets/icon_log_out.svg'),
                                  onPressed: () => Navigator.pop(context),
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
                  ],
                ),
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


  void showDialogDeleteAccount() async {

    await showCupertinoModalPopup(context: context, builder: (context) =>
        CupertinoActionSheet(
          cancelButton: CupertinoActionSheetAction(onPressed: () {
            Navigator.pop(context);
          }, child: Text('Cancel', style: TextStyle(color: Color(0xff131415),
              fontSize: ScreenUtil().setWidth(17),
              fontWeight: FontWeight.w700),),),
          title: Column(children: [
            SvgPicture.asset('assets/icon_delete_account_dialog.svg'),
            Text('Are you sure you want to delete account?', style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setWidth(20),
                fontWeight: FontWeight.w700),)
          ],),
          message: Text(
            'Once you confirm, all of your account data will be permanently deleted',
            style: TextStyle(color: Color(0xff333333),
                fontSize: ScreenUtil().setWidth(14),
                 ),),
          actions: [
            CupertinoActionSheetAction(onPressed: () {
              bloc!.deleteAccount(VerifyCode());
            },
              child: Text('Delete Account', style: TextStyle(
                  color: Color(0xff2BB473),
                  fontSize: ScreenUtil().setWidth(17),
                  fontWeight: FontWeight.w700),),)
          ],
        ),);
  }

  Widget lineInformation(String text,) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Color(0xff333333),
              fontSize: ScreenUtil().setSp(17),
            ),
          ),
        ),
        SizedBox(
          width: ScreenUtil().setWidth(15),
        ),
        IconButton(
          icon: Icon(Icons.arrow_forward_ios, color: Color(0xff2A6E91)),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
