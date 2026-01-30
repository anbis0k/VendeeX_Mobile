import 'dart:collection';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:getwidget/getwidget.dart';
import 'package:image_picker/image_picker.dart';

import 'package:sprintf/sprintf.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/profile/edit_profile_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class EditProfilePage extends StatefulWidget {
  final EditProfileData editProfileData;
  final String avatar;
  final int type;
  final HashMap<String, dynamic> countries;

  EditProfilePage(this.editProfileData, this.countries, this.avatar, this.type);

  @override
  _EditProfileState createState() =>
      _EditProfileState(editProfileData, countries, avatar);
}

class _EditProfileState extends WidgetSate<EditProfilePage, EditProfileBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  final String assetBack = 'assets/ic_back.svg';
  late final EditProfileData editProfileData;
  late final HashMap<String, dynamic> countries;

  final String? avatar;

  // Group Value for Radio Button.
  int id = 2;
  bool isEnabled = true;
  late String myCountryCode;

  _EditProfileState(this.editProfileData, this.countries, this.avatar);

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message ?? '');
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {
          goToLogin(context);
        }
      }
      if (data is Success) {
        Navigator.of(context).pop({'isUpdate': true});
      }
    });
    myCountryCode = editProfileData.countryCode!.isNotEmpty
        ? editProfileData.countryCode!
        : 'AU';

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
    print("Value - $json");
    if (_fbKey.currentState!.saveAndValidate()) {
      EditProfileData editProfileData =
          EditProfileData.fromJson(_fbKey.currentState!.value);
      bloc!.editProfile(editProfileData);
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
      key: _scaffoldKey,
      appBar: AppBar(
        elevation: 3.0,
        title: Text(
          "Edit Basic Information",
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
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
                              child: widget.type == 0
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          S.of(context).firstName,
                                          style: titleStyle,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(4),
                                        ),
                                        FormBuilderTextField(
                                          name: "firstName",
                                          style: fieldStyle,
                                          initialValue:
                                              editProfileData.firstName ?? '',
                                          textCapitalization:
                                              TextCapitalization.words,
                                          decoration:
                                              _getInputDecoration('e.g. Alex'),
                                          inputFormatters: [
                                            LengthLimitingTextInputFormatter(
                                                30),
                                          ],
                                          validator:
                                              FormBuilderValidators.compose([
                                            FormBuilderValidators.required(
                                                context,
                                                errorText: S
                                                    .of(context)
                                                    .fieldCannotBeEmpty),
                                            FormBuilderValidators.maxLength(
                                              context,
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
                                        Text(
                                          S.of(context).lastName,
                                          style: titleStyle,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(4),
                                        ),
                                        FormBuilderTextField(
                                          name: "lastName",
                                          style: fieldStyle,
                                          initialValue:
                                              editProfileData.lastName ?? '',
                                          textCapitalization:
                                              TextCapitalization.words,
                                          decoration:
                                              _getInputDecoration('e.g. Smith'),
                                          validator:
                                              FormBuilderValidators.compose([
                                            FormBuilderValidators.required(
                                                context,
                                                errorText: S
                                                    .of(context)
                                                    .fieldCannotBeEmpty),
                                            FormBuilderValidators.maxLength(
                                              context,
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
                                        Text(
                                          S.of(context).userNameForDisplay,
                                          style: titleStyle,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(4),
                                        ),
                                        FormBuilderTextField(
                                          name: "username",
                                          style: fieldStyle,
                                          initialValue:
                                              editProfileData.username ?? '',
                                          maxLines: 1,
                                          decoration:
                                              _getInputDecoration('alexsmith'),
                                          inputFormatters: [
                                            LengthLimitingTextInputFormatter(
                                                20),
                                          ],
                                          validator:
                                              FormBuilderValidators.compose([
                                            FormBuilderValidators.required(
                                                context,
                                                errorText: S
                                                    .of(context)
                                                    .fieldCannotBeEmpty),
                                          ]),
                                          keyboardType: TextInputType.text,
                                        ),
                                        SizedBox(
                                            height: ScreenUtil().setWidth(14)),
                                        Text(
                                          S.of(context).country,
                                          style: titleStyle,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(4),
                                        ),
                                        FormBuilderDropdown(
                                          name: "countryCode",
                                          style: fieldStyle,
                                          decoration: _getInputDecoration(
                                              S.of(context).country),
                                          validator:
                                              FormBuilderValidators.compose([
                                            FormBuilderValidators.required(
                                                context,
                                                errorText: S
                                                    .of(context)
                                                    .fieldCannotBeEmpty)
                                          ]),
                                          initialValue: myCountryCode,
                                          // hint: Text(S.of(context).country),
                                          items: countries.entries
                                              .map(
                                                  (country) => DropdownMenuItem(
                                                        value: country.key,
                                                        child: Text(
                                                            '${country.value}'),
                                                      ))
                                              .toList()
                                                ..sort((e1, e2) => e1.value!
                                                    .compareTo(e2.value!)),
                                          // isExpanded: false,
                                          icon: Icon(
                                            Icons.keyboard_arrow_down,
                                            color: Color(0xff2A6E91),
                                          ),
                                          allowClear: true,
                                        ),
                                      ],
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          (widget.type == 0)
                                              ? S.of(context).firstName
                                              : (widget.type == 1
                                                  ? "Business Name"
                                                  : "Charity Name"),
                                          style: titleStyle,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(4),
                                        ),
                                        FormBuilderTextField(
                                          name: (widget.type == 0)
                                              ? "firstName"
                                              : "name",
                                          style: fieldStyle,
                                          initialValue: (widget.type == 0)
                                              ? editProfileData.firstName ?? ''
                                              : editProfileData.name,
                                          maxLines: 1,
                                          autofocus: true,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          decoration: _getInputDecoration(
                                            (widget.type == 0)
                                                ? 'e.g. Alex'
                                                : (widget.type == 1
                                                    ? "e.g. VendeeX"
                                                    : "e.g. VendeeX"),
                                          ),
                                          inputFormatters: [
                                            LengthLimitingTextInputFormatter(
                                                30),
                                          ],
                                          validator:
                                              FormBuilderValidators.compose([
                                            FormBuilderValidators.required(
                                                context,
                                                errorText: S
                                                    .of(context)
                                                    .fieldCannotBeEmpty),
                                            FormBuilderValidators.maxLength(
                                              context,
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
                                        Text(
                                          (widget.type == 0)
                                              ? S.of(context).lastName
                                              : (widget.type == 1
                                                  ? "Business Registration Number"
                                                  : "Charity Registration Number"),
                                          style: titleStyle,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(4),
                                        ),
                                        FormBuilderTextField(
                                          name: (widget.type == 0)
                                              ? "lastName"
                                              : "registrationNumber",
                                          style: fieldStyle,
                                          maxLines: 1,
                                          initialValue: (widget.type == 0)
                                              ? editProfileData.lastName ?? ''
                                              : editProfileData
                                                  .registrationNumber,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          decoration: _getInputDecoration(
                                            (widget.type == 0)
                                                ? 'e.g. Smith'
                                                : (widget.type == 1
                                                    ? "e.g. 9012345678"
                                                    : "e.g. 9012345678"),
                                          ),
                                          validator:
                                              FormBuilderValidators.compose([
                                            FormBuilderValidators.required(
                                                context,
                                                errorText: S
                                                    .of(context)
                                                    .fieldCannotBeEmpty),
                                            FormBuilderValidators.maxLength(
                                              context,
                                              30,
                                              errorText: sprintf(
                                                  S.of(context).lessThanOrEqual,
                                                  [30]),
                                            ),
                                          ]),
                                          keyboardType: TextInputType.text,
                                        ),
                                        Visibility(
                                          visible: true,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              SizedBox(
                                                height:
                                                    ScreenUtil().setHeight(14),
                                              ),
                                              Text(
                                                S
                                                    .of(context)
                                                    .userNameForDisplay,
                                                style: titleStyle,
                                              ),
                                              SizedBox(
                                                height:
                                                    ScreenUtil().setHeight(4),
                                              ),
                                              FormBuilderTextField(
                                                name: "username",
                                                style: fieldStyle,
                                                maxLines: 1,
                                                initialValue:
                                                    editProfileData.username,
                                                decoration: _getInputDecoration(
                                                    'alexsmith'),
                                                inputFormatters: [
                                                  LengthLimitingTextInputFormatter(
                                                      20),
                                                ],
                                                validator: FormBuilderValidators
                                                    .compose([
                                                  FormBuilderValidators.required(
                                                      context,
                                                      errorText: S
                                                          .of(context)
                                                          .fieldCannotBeEmpty),
                                                ]),
                                                keyboardType:
                                                    TextInputType.text,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Visibility(
                                          visible: widget.type != 0,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              SizedBox(
                                                height:
                                                    ScreenUtil().setHeight(14),
                                              ),
                                              Text(
                                                widget.type == 1
                                                    ? "Registered Address of Business"
                                                    : "Registered Address of Charity",
                                                style: titleStyle,
                                              ),
                                              SizedBox(
                                                height:
                                                    ScreenUtil().setHeight(4),
                                              ),
                                              FormBuilderTextField(
                                                name: "address",
                                                style: fieldStyle,
                                                minLines: 2,
                                                maxLines: 2,
                                                initialValue:
                                                    editProfileData.address,
                                                decoration: _getInputDecoration(
                                                    'Country, state/area, street name, office/house number'),
                                                inputFormatters: [
                                                  LengthLimitingTextInputFormatter(
                                                      20),
                                                ],
                                                validator: FormBuilderValidators
                                                    .compose([
                                                  FormBuilderValidators.required(
                                                      context,
                                                      errorText: S
                                                          .of(context)
                                                          .fieldCannotBeEmpty),
                                                ]),
                                                keyboardType:
                                                    TextInputType.text,
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                            height: ScreenUtil().setWidth(14)),
                                        Text(
                                          S.of(context).country,
                                          style: titleStyle,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(4),
                                        ),
                                        FormBuilderDropdown(
                                          name: "countryCode",
                                          style: fieldStyle,
                                          decoration: _getInputDecoration(
                                              S.of(context).country),
                                          validator:
                                              FormBuilderValidators.compose([
                                            FormBuilderValidators.required(
                                                context,
                                                errorText: S
                                                    .of(context)
                                                    .fieldCannotBeEmpty)
                                          ]),
                                          initialValue: 'AU',
                                          // hint: Text(S.of(context).country),
                                          items: countries.entries
                                              .map(
                                                  (country) => DropdownMenuItem(
                                                        value: country.key,
                                                        child: Text(
                                                            '${country.value}'),
                                                      ))
                                              .toList()
                                                ..sort((e1, e2) => e1.value!
                                                    .compareTo(e2.value!)),
                                          // isExpanded: false,
                                          icon: Icon(
                                            Icons.keyboard_arrow_down,
                                            color: Color(0xff2A6E91),
                                          ),
                                          allowClear: true,
                                        ),
                                        SizedBox(
                                            height: ScreenUtil().setWidth(14)),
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

  InputDecoration _getInputDecoration(String hintText) {
    return  InputDecoration(
      border: OutlineInputBorder(),
      filled: true,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
            color: Color(0xffBFCFCE), width: ScreenUtil().setWidth(1)),
        borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
      ),
      contentPadding: EdgeInsets.only(
        right: ScreenUtil().setWidth(16.0),
        left: ScreenUtil().setWidth(16.0),
      ),
      fillColor: Colors.white,
      hintText: hintText,
      focusColor: Color(0xffffffff),
      labelStyle: TextStyle(
          fontSize: 16.0, color: Color(0xffBFCFCE), fontFamily: 'Nunito'),
      hintStyle: TextStyle(
          fontSize: 16.0, color: Color(0xffBFCFCE), fontFamily: 'Nunito'),
    );
  }

  void showError(String? message) {
    _scaffoldKey.currentState!.showSnackBar(SnackBar(
      content: Text(
        message != null ? message : "",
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
  final Function(File)? onImageSelected;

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
    this.onImageSelected,
  })  : assert(null != onImageSelected),
        super(key: key);

  Future<void> _onPickImage(ImageSource source) async {
    final imagePicker = ImagePicker();
    final pickedFile = await imagePicker.getImage(
      source: source,
    );
    if (null != pickedFile) {
      final imageFile = File(pickedFile.path);
      assert(null != imageFile);
      onImageSelected!(imageFile);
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
