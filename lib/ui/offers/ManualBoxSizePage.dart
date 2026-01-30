import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:getwidget/getwidget.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/utils/custom_number_picker.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class ManualBoxSizePage extends StatelessWidget {
  final OfferBoxItem manualSize;

  const ManualBoxSizePage({Key? key, required this.manualSize}) : super(key: key);

  goBack(BuildContext context) {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    OfferBoxItem newSize = manualSize;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 3,
        title: Text(
          "Complete Other Details",
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => goBack(context),
        ),
      ),
      body: Container(
        padding: EdgeInsets.all(ScreenUtil().setWidth(24)),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                children: [
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: "Length",
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(16),
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF215274),
                      ),
                      children: <TextSpan>[
                        TextSpan(
                            text: ' (cm)',
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(16),
                              color: Color(0xFF6C757D),
                            ))
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(),
                  ),
                  Container(
                    height: ScreenUtil().setHeight(50),
                    width: ScreenUtil().setWidth(170),
                    child: CustomNumberPicker(
                      initialValue: num.tryParse(newSize.length!),
                      maxValue: 100,
                      minValue: 1,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(
                              Radius.circular(ScreenUtil().setWidth(2))),
                          side: BorderSide(
                              width: 1.0, color: Color(0xffBFCFCE))),
                      valueTextStyle: TextStyle(
                          color: Color(0xff333333),
                          fontSize: ScreenUtil().setSp(16),
                          fontWeight: FontWeight.w700),
                      step: 1,
                      onValue: (value) {
                        newSize.length=value.toString();

                      },
                    )
                  ),
                ],
              ),
              SizedBox(height: ScreenUtil().setHeight(24),),
              Row(
                children: [
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: "Width",
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(16),
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF215274),
                      ),
                      children: <TextSpan>[
                        TextSpan(
                            text: ' (cm)',
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(16),
                              color: Color(0xFF6C757D),
                            ))
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(),
                  ),
                  Container(
                      height: ScreenUtil().setHeight(50),
                      width: ScreenUtil().setWidth(170),
                      child: CustomNumberPicker(
                        initialValue: num.tryParse(newSize.width!),
                        maxValue: 100,
                        minValue: 1,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                                Radius.circular(ScreenUtil().setWidth(2))),
                            side: BorderSide(
                                width: 1.0, color: Color(0xffBFCFCE))),
                        valueTextStyle: TextStyle(
                            color: Color(0xff333333),
                            fontSize: ScreenUtil().setSp(16),
                            fontWeight: FontWeight.w700),
                        step: 1,
                        onValue: (value) {
                          newSize.width=value.toString();
                        },
                      )
                  ),
                ],
              ),
              SizedBox(height: ScreenUtil().setHeight(24),),
              Row(
                children: [
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: "Height",
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(16),
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF215274),
                      ),
                      children: <TextSpan>[
                        TextSpan(
                            text: ' (cm)',
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(16),
                              color: Color(0xFF6C757D),
                            ))
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(),
                  ),
                  Container(
                      height: ScreenUtil().setHeight(50),
                      width: ScreenUtil().setWidth(170),
                      child: CustomNumberPicker(
                        initialValue: num.tryParse(newSize.height!),
                        maxValue: 100,
                        minValue: 1,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                                Radius.circular(ScreenUtil().setWidth(2))),
                            side: BorderSide(
                                width: 1.0, color: Color(0xffBFCFCE))),
                        valueTextStyle: TextStyle(
                            color: Color(0xff333333),
                            fontSize: ScreenUtil().setSp(16),
                            fontWeight: FontWeight.w700),
                        step: 1,
                        onValue: (value) {
                          newSize.height=value.toString();
                        },
                      )
                  ),
                ],
              ),
              SizedBox(height: ScreenUtil().setHeight(24),),
              Row(
                children: [
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: "Weight",
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(16),
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF215274),
                      ),
                      children: <TextSpan>[
                        TextSpan(
                            text: ' (kg)',
                            style: TextStyle(
                              fontSize: ScreenUtil().setSp(16),
                              color: Color(0xFF6C757D),
                            ))
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(),
                  ),
                  Container(
                      height: ScreenUtil().setHeight(50),
                      width: ScreenUtil().setWidth(170),
                      child: CustomNumberPicker(
                        initialValue: num.tryParse(newSize.weight!),
                        maxValue: 100,
                        minValue: 1,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                                Radius.circular(ScreenUtil().setWidth(2))),
                            side: BorderSide(
                                width: 1.0, color: Color(0xffBFCFCE))),
                        valueTextStyle: TextStyle(
                            color: Color(0xff333333),
                            fontSize: ScreenUtil().setSp(16),
                            fontWeight: FontWeight.w700),
                        step: 1,
                        onValue: (value) {
                          newSize.weight=value.toString();
                        },
                      )
                  ),
                ],
              ),
              SizedBox(height: ScreenUtil().setHeight(24),),
              Container(
                width: MediaQuery.of(context).size.width,
                height: ScreenUtil().setHeight(100),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    GFButton(

                      onPressed: () {
                        Navigator.of(context).pop({"manualSize": newSize});
                      },
                      fullWidthButton: true,
                      child: Text('Apply',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: ScreenUtil().setSp(17),
                            fontWeight: FontWeight.w700,
                          )),
                      shape: GFButtonShape.standard,
                      color: primary,
                      size: ScreenUtil().setWidth(50),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        width: double.infinity,
        height: double.infinity,
        color: Colors.white,
      ),
    );
  }
}
