import 'dart:ui';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:step_progress_indicator/step_progress_indicator.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';

class UserInfoPage extends StatefulWidget {
  final UserProfile userProfile;

  const UserInfoPage({Key? key, required this.userProfile}) : super(key: key);

  @override
  _UserInfoState createState() => _UserInfoState();
}

class _UserInfoState extends WidgetSate<UserInfoPage, DealsMainBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
    });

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
          icon: Icon(
            Icons.clear,
            color: Color(0xff131415),
          ),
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
                child: Container(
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Stack(
                                children: [
                                  widget.userProfile.img!.contains(".svg")
                                      ? SvgPicture.network(
                                    widget.userProfile.img!,
                                    width: ScreenUtil()
                                        .setWidth(80),
                                    height: ScreenUtil()
                                        .setWidth(80),
                                    fit: BoxFit.fill,
                                  )
                                      : ExtendedImage.network(
                                    widget.userProfile.img!=null?widget.userProfile.img!:"http",
                                    width:
                                    ScreenUtil().setWidth(80),
                                    height:
                                    ScreenUtil().setWidth(80),
                                    handleLoadingProgress: true,
                                    shape: BoxShape.circle,
                                    fit: BoxFit.fill,
                                    border: Border.all(
                                        color: Color(0xffBFCFCE),
                                        width: 1.0),
                                    cache: true,
                                    loadStateChanged:
                                        (ExtendedImageState state) {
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
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: <Widget>[
                                    Text(
                                      (widget.userProfile.type == 0)
                                          ? '${widget.userProfile.firstName} ${widget.userProfile.lastName}'
                                          : (widget.userProfile.type == 1
                                              ? '${widget.userProfile.name}'
                                              : "${widget.userProfile.name}"),
                                      style: TextStyle(
                                          color: Color(0xff131415),
                                          fontSize: ScreenUtil().setSp(17),
                                          fontWeight: FontWeight.w700),
                                    ),
                                    line("Country: ",
                                        widget.userProfile.address!),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(12),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                        Container(
                          margin:
                              EdgeInsets.only(top: ScreenUtil().setHeight(24)),
                          padding: EdgeInsets.all(ScreenUtil().setWidth(15)),
                        ),
                        Expanded(child: Container())
                      ],
                    ),
                    Positioned(
                      child: Container(
                        padding: EdgeInsets.only(
                            right: ScreenUtil().setWidth(24),
                            left: ScreenUtil().setWidth(24)),
                        width: (ScreenUtil().setWidth(346)),
                        height: ScreenUtil().setWidth(92),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.all(
                              Radius.circular(ScreenUtil().setWidth(4))),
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
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'My NPS is ',
                                      style: TextStyle(
                                        color: Color(0xff131415),
                                        fontSize: ScreenUtil().setSp(12),
                                      ),
                                    ),
                                    Text(
                                      '${widget.userProfile.nps!}',
                                      style: TextStyle(
                                          color: Color(0xff131415),
                                          fontSize: ScreenUtil().setSp(12),
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Text(
                                      'I have closed ',
                                      style: TextStyle(
                                        color: Color(0xff131415),
                                        fontSize: ScreenUtil().setSp(12),
                                      ),
                                    ),
                                    Text(
                                      '${widget.userProfile.countDeal!} Deals',
                                      style: TextStyle(
                                          color: Color(0xff131415),
                                          fontSize: ScreenUtil().setSp(12),
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ],
                            )),
                            CircularStepProgressIndicator(
                              totalSteps: 200,
                              currentStep:
                                  (widget.userProfile.nps! + 100).toInt(),
                              stepSize: 1,
                              unselectedStepSize: ScreenUtil().setWidth(4),
                              selectedStepSize: ScreenUtil().setWidth(4),
                              selectedColor: Color(0xff2BB473),
                              unselectedColor: Color(0x0D6ABD92),
                              padding: 0,
                              width: ScreenUtil().setWidth(70),
                              height: ScreenUtil().setWidth(70),
                              child: Container(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${widget.userProfile.nps!}',
                                      style: TextStyle(
                                          color: Color(0xff2BB473),
                                          fontWeight: FontWeight.w700,
                                          fontSize: ScreenUtil().setSp(18)),
                                    ),
                                    Text(
                                      'NPS',
                                      style: TextStyle(
                                          color: Color(0xff333333),
                                          fontWeight: FontWeight.w700,
                                          fontSize: ScreenUtil().setSp(10)),
                                    ),
                                  ],
                                ),
                                decoration: BoxDecoration(
                                  color: Color(0x0D6ABD92),
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(
                                          ScreenUtil().setWidth(35))),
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
                )),
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
          }),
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
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '$title',
          style: titleStyle,
        ),
        Text(
          '$text',
          style: textStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        )
      ],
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
