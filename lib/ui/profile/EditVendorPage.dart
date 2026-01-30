import 'dart:collection';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:getwidget/getwidget.dart';
import 'package:image_picker/image_picker.dart';

import 'package:sprintf/sprintf.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/profile/edit_profile_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:vendeex_mobile_app/ui/stripe/CreateVendorWeb.dart';

import 'package:flutter_svg/flutter_svg.dart';

class EditVendorPage extends StatefulWidget {
  final VendorEditInfo vendorInfo;
  final int type;

  EditVendorPage({required this.vendorInfo, required this.type});

  @override
  _EditVendorState createState() => _EditVendorState(vendorInfo);
}

class _EditVendorState extends WidgetSate<EditVendorPage, EditProfileBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  final String assetBack = 'assets/ic_back.svg';
  final VendorEditInfo vendorInfo;

  // Group Value for Radio Button.
  int id = 2;
  bool isEnabled = true;
  String? myCountryCode;

  _EditVendorState(this.vendorInfo);

  @override
  void dispose() {
    super.dispose();
  }

  redirectToVendorWeb(
      BuildContext context, String url) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
              child: CreateVendorWebPage(url: url))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        Navigator.of(context).pop({'isUpdate': true});
      }
    }
  }
  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message??'');
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {
          goToLogin(context);
        }
      }
      if (data is Success) {
        Navigator.of(context).pop({'isUpdate': true});
      }
      if (data is CreateVendor) {
        redirectToVendorWeb(context, data.url);
      }
    });


    super.initState();
  }

  enableButton() {
    setState(() {
      isEnabled = true;
    });
  }

  disableButton() {
    setState(() {
      isEnabled = false;
    });
  }

  editFunction(Map<String, dynamic> json) {

    if (_fbKey.currentState!.saveAndValidate()) {
      VendorEditInfo vendorEditInfo =
      VendorEditInfo.fromJson(_fbKey.currentState!.value);
      print(_fbKey.currentState!.value);
      bloc!.createVendor(vendorEditInfo);
    }
  }

  @override
  Widget build(BuildContext context) {
    TextStyle titleStyle = TextStyle(
        color: Color(0xff215274),
        fontSize: ScreenUtil().setSp(14),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700);
    TextStyle fieldStyle = TextStyle(
        color: phoneCodeColor,
        fontSize: ScreenUtil().setSp(16),
        fontFamily: 'Nunito');

    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      appBar: AppBar(
        elevation: 3.0,
        title: Text(
          "Vendor Information",
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: Stack(
                  fit: StackFit.passthrough,
                  children: <Widget>[
                    Container(
                      width: (MediaQuery.of(context).size.width),
                      height: MediaQuery.of(context).size.height,
                      decoration: BoxDecoration(
                        color: Color(0xffFAFCFC),
                      ),
                    ),
                    SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(
                                top: ScreenUtil().setHeight(16),
                                left: ScreenUtil().setWidth(16),
                                right: ScreenUtil().setWidth(16),
                                bottom: ScreenUtil().setHeight(16)),
                            child: FormBuilder(
                              key: _fbKey,
                              autovalidateMode: AutovalidateMode.disabled,
                              onChanged: () {
                                if (_fbKey.currentState!.saveAndValidate()) {
                                  enableButton();
                                } else {
                                  disableButton();
                                }
                              },
                              initialValue: {
                                if (vendorInfo.dob != null)
                                  "dob": getDateFromString(vendorInfo.dob!),
                                if (vendorInfo.address != null)
                                  "address": vendorInfo.address,

                                if (vendorInfo.postalcode != null)
                                  "postalcode": vendorInfo.postalcode
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text("Address",
                                    style: titleStyle,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  FormBuilderTextField(
                                    name: "address",
                                    style: fieldStyle,
                                    maxLines: 2,
                                    minLines: 2,
                                    autofocus: true,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: _getInputDecoration(
                                        'Country, state/area, street name, office/house number'),
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(30),
                                    ],
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context,
                                          errorText:
                                              S.of(context).fieldCannotBeEmpty),
                                      FormBuilderValidators.maxLength(context,
                                        30,
                                        errorText: sprintf(
                                            S.of(context).lessThanOrEqual,
                                            [30]),
                                      ),
                                    ]),
                                    keyboardType: TextInputType.text,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(14),
                                  ),
                                  Text("ZIP / Postal Code",
                                    style: titleStyle,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  FormBuilderTextField(
                                    name: "postalcode",
                                    style: fieldStyle,
                                    maxLines: 1,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: _getInputDecoration(
                                        "E.g. 10010"
                                    ),
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context,
                                          errorText:
                                              S.of(context).fieldCannotBeEmpty),
                                      FormBuilderValidators.maxLength(context,
                                        15,
                                        errorText: "Invalid code",
                                      ),
                                      FormBuilderValidators.minLength(context,
                                        4,
                                        errorText: "Invalid code",
                                      ),
                                    ]),
                                    keyboardType: TextInputType.numberWithOptions(signed: true),
                                  ),

                                  SizedBox(
                                    height: ScreenUtil().setHeight(14),
                                  ),
                                  Text(
                                    'Date of Birthday',
                                    style: titleStyle,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  FormBuilderDateTimePicker(
                                      name: "dob",
                                      inputType: InputType.date,
                                      resetIcon: Icon(null),
                                      decoration: _getInputDecoration(
                                          "DD/MM/YYYY",
                                          isDate: true),

                                    validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context),
                                      ]),

                                      lastDate: DateTime.now(),
                                      format: DateFormat('dd/MM/yyyy'),
                                      valueTransformer: (value) {
                                        if (value != null) {
                                          return getDate(value);
                                        }
                                        return value;
                                      }),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(24),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width,
                            margin: EdgeInsets.only(
                                top: ScreenUtil().setHeight(32),
                                left: ScreenUtil().setWidth(16),
                                bottom: ScreenUtil().setHeight(32),
                                right: ScreenUtil().setWidth(16)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                GFButton(
                                  onPressed: isEnabled
                                      ? () => editFunction(
                                          _fbKey.currentState!.value)
                                      : null,
                                  fullWidthButton: true,
                                  padding: EdgeInsets.only(
                                    right: ScreenUtil().setWidth(40),
                                    left: ScreenUtil().setWidth(40),
                                  ),
                                  child: Text(S.of(context).change,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      )),
                                  shape: GFButtonShape.standard,
                                  color: Color(0xFF2BB473),
                                  size: ScreenUtil().setWidth(50),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                inAsyncCall: ((snapshot.hasData && snapshot.data is Loading)));
          }),
    );
  }

  InputDecoration _getInputDecoration(String hintText,
      {int padding = 0,
        bool isPrice = false,
        bool isDate = false,
        bool isEnabled = true}) {
    return new InputDecoration(
      border: OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
            color: Color(0xffBFCFCE), width: ScreenUtil().setWidth(1)),
        borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
      ),
      contentPadding: EdgeInsets.only(
        right: ScreenUtil().setWidth(16.0),
        top: ScreenUtil().setWidth(8),
        bottom: ScreenUtil().setWidth(8),
        left: ScreenUtil().setWidth(16.0),
      ),
      filled: true,
      fillColor: (!isEnabled) ? Color(0xffE8EEF4) : Colors.white,
      counterStyle: TextStyle(
          fontSize: ScreenUtil().setSp(12),
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
      hintText: hintText,
      labelStyle: TextStyle(
          fontSize: ScreenUtil().setSp(16),
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
      hintStyle: TextStyle(
          fontSize: ScreenUtil().setSp(16),
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
      prefixText: isPrice ? '\$' : '',
      prefixStyle: TextStyle(
          color: Color(0xff131415),
          fontSize: ScreenUtil().setSp(16),
          fontWeight: FontWeight.w300,
          fontFamily: 'Nunito'),
      suffix: isDate
          ? SvgPicture.asset(
        'assets/icon_date_range.svg',
        fit: BoxFit.contain,
        height: ScreenUtil().setWidth(18),
        width: ScreenUtil().setWidth(18),
      )
          : null,
    );
  }
  String getDate(DateTime dateTime) {
    return DateFormat("dd/MM/yyyy").format(dateTime);
  }
  DateTime getDateFromString(String dateTime) {
    var dateFormat = DateFormat("dd/MM/yyyy");
    return dateFormat.parse(dateTime);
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

class ImageSourceBottomSheet extends StatelessWidget {
  /// Callback when an image is selected.
  ///
  /// **Warning**: This will _NOT_ work on web platform because [File] is not
  /// available.
  final Function(File)  onImageSelected;

  final Widget cameraIcon;
  final Widget galleryIcon;
  final Widget cameraLabel;
  final Widget galleryLabel;
  final EdgeInsets bottomSheetPadding;

  ImageSourceBottomSheet({
    Key? key,
    this.cameraIcon = const Icon(Icons.camera_enhance),
    this.galleryIcon = const Icon(Icons.image),
    this.cameraLabel = const Text('Camera'),
    this.galleryLabel = const Text('Gallery'),
    this.bottomSheetPadding = const EdgeInsets.all(0),
    required this.onImageSelected,
  })  :
        super(key: key);

  Future<void> _onPickImage(ImageSource source) async {
    final imagePicker = ImagePicker();
    final pickedFile = await imagePicker.getImage(
      source: source,
    );
    if (null != pickedFile) {
      final imageFile = File(pickedFile.path);
      assert(null != imageFile);
      onImageSelected(imageFile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: bottomSheetPadding,
      child: Wrap(
        children: <Widget>[
          ListTile(
            leading: cameraIcon,
            title: cameraLabel,
            onTap: () => _onPickImage(ImageSource.camera),
          ),
          ListTile(
            leading: galleryIcon,
            title: galleryLabel,
            onTap: () => _onPickImage(ImageSource.gallery),
          )
        ],
      ),
    );
  }
}
