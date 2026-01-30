
import 'dart:io';
import 'dart:ui';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';
import 'package:image_cropper/image_cropper.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/create_community.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/GooglePlacePage.dart';
import 'package:vendeex_mobile_app/ui/community/add_community_bloc.dart';
import 'package:vendeex_mobile_app/utils/image_picker_type.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:path/path.dart' as path;

class AddCommunityPage extends StatefulWidget {
  @override
  _AddCommunityState createState() => _AddCommunityState();
}

class _AddCommunityState extends WidgetSate<AddCommunityPage, AddCommunityBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  final TextEditingController _controllerLocation = TextEditingController();
  bool isEnabled = false;
  File? _image;
  double lat = 0.0;
  double lng = 0.0;
  String location = "";
  List<CategoryStorage> categories = [];
  List<CategoryStorage> subCategories = [];
  String subCategoryId = "df7a45158b90660011ff85cc";
  CreateCommunity createCommunity = CreateCommunity();
  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is CreateCommunitySuccess) {
        bloc!.uploadPhoto(_image!.path,
            path.basename(_image!.path), data.idCommunity!);
      }
      if (data is Success) {

        Navigator.of(context).pop({'title': createCommunity.name});
      } else if (data is CategoryList) {
        categories = data.list.cast<CategoryStorage>();
        _onSelectedCategory('df6a45158b90660011ff85cc');
      } else if (data is SubCategoryList) {
        setState(() {
          // subCategoryId = data.firstId;
          if(data.firstId == subCategoryId){
            _fbKey.currentState!.fields["subCategoryId"]!.didChange(subCategoryId);
          }
          subCategories = data.list.cast<CategoryStorage>();
        });
      }
    });
    bloc!.getCategories();
    super.initState();
  }

  createFunction(Map<String, dynamic> json) {
    print("Value - $json");
    if (_fbKey.currentState!.saveAndValidate()) {
      createCommunity =
          CreateCommunity.fromJson(_fbKey.currentState!.value);
      createCommunity.location = location;
      createCommunity.lng = lng;
      createCommunity.lat = lat;
      bloc!.create(createCommunity);
    }
  }

  goToGooglePlace(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: GooglePlacePage())),
    );
    if (results != null) {
      if (results.containsKey('lat')) {
        lat = results['lat'];
      }
      if (results.containsKey('lng')) {
        lng = results['lng'];
      }
      if (results.containsKey('location')) {
        setState(() {
          location = results['location'];
          _controllerLocation.text = location;
        });
      }
    }
  }

  goBack(BuildContext context) {
    Navigator.pop(context);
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
  void _onSelectedCategory(String categoryId) async {
    bloc!.getSubCategories(categoryId);
  }
  @override
  Widget build(BuildContext context) {

    TextStyle fieldStyle = TextStyle(
        color: phoneCodeColor,
        fontSize: ScreenUtil().setSp(16),
        fontFamily: 'Nunito');
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,color: btnBack),
          onPressed: () => goBack(context),
        ),
        backgroundColor: Color(0xFFFFFFFF),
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
                        color: Colors.white,
                      ),
                    ),
                    SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(
                                left: ScreenUtil().setWidth(16),
                                top: ScreenUtil().setHeight(16),
                                right: ScreenUtil().setWidth(16)),
                            child: Row(
                              children: [
                                Expanded(
                                    child: Text(
                                  "Create New Community",
                                  style: TextStyle(
                                      color: colorText,
                                      fontSize: ScreenUtil().setSp(34),
                                      fontWeight: FontWeight.w700),
                                ))
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(
                                top: ScreenUtil().setHeight(16),
                                left: ScreenUtil().setWidth(16),
                                right: ScreenUtil().setWidth(16),
                                bottom: ScreenUtil().setHeight(18)),
                            child: FormBuilder(
                              key: _fbKey,
                              autovalidateMode: AutovalidateMode.always,
                              onChanged: () {
                                if (_fbKey.currentState!.saveAndValidate()&&_image!=null&&location.isNotEmpty) {
                                  enableButton();
                                } else {
                                  disableButton();
                                }
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Category',
                                    style: styleTitle(context,
                                        sizeText: ScreenUtil().setSp(12)),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  FormBuilderDropdown<String>(
                                    name: "categoryId",
                                    style: fieldStyle,
                                    initialValue: "df6a45158b90660011ff85cc",
                                    valueTransformer: (value) {
                                      if (value != null)
                                        return value.toString();
                                      return "";
                                    },
                                    decoration: _getInputDecoration(
                                        "Select Category"),
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context)
                                    ]),
                                    onChanged: (newValue) {
                                      if (newValue != null) {
                                        _fbKey.currentState!.fields["subCategoryId"]!.reset();
                                        _onSelectedCategory(newValue);
                                      }
                                    },
                                    items: categories.isNotEmpty
                                        ? categories.map((category) {
                                      return DropdownMenuItem(
                                          value: category.id,
                                          child:
                                          Text('${category.name}'));
                                    }).toList()
                                        : [],
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(24),
                                  ),
                                  Text(
                                    'Subcategory',
                                    style: styleTitle(context,
                                        sizeText: ScreenUtil().setSp(12)),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  FormBuilderDropdown<String>(
                                    name: "subCategoryId",
                                    style: fieldStyle,
                                    valueTransformer: (value) {
                                      if (value != null)
                                        return value.toString();
                                      return "";
                                    },
                                    decoration: _getInputDecoration(
                                        "Select Subcategory"),
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context)
                                    ]),
                                    items: subCategories.isNotEmpty
                                        ? subCategories.map((category) {
                                      return DropdownMenuItem(
                                          value: category.id,
                                          child:
                                          Text('${category.name}'));
                                    }).toList()
                                        : [],
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(24),
                                  ),
                                  Text(
                                    "Create New Community",
                                    style: styleTitle(context,
                                        sizeText: ScreenUtil().setSp(12)),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  FormBuilderTextField(
                                    name: "name",
                                    style: fieldStyle,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    maxLines: 1,
                                    onChanged: (value) {
                                      print(value);
                                    },
                                    decoration: _getInputDecoration(
                                      'I can provide...',
                                    ),
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(20),
                                    ],
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context,
                                          errorText:
                                              S.of(context).fieldCannotBeEmpty),
                                    ]),
                                    keyboardType: TextInputType.text,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(24),
                                  ),
                                  Text(
                                    "Logo Community",
                                    style: styleTitle(context,
                                        sizeText: ScreenUtil().setSp(12)),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  GestureDetector(
                                    child: Container(
                                      width: ScreenUtil().setWidth(85),
                                      height: ScreenUtil().setWidth(85),
                                      child: _image != null
                                          ? ExtendedImage.file(
                                              _image!,
                                              width: ScreenUtil().setWidth(85),
                                              height: ScreenUtil().setWidth(85),
                                              shape: BoxShape.rectangle,
                                              fit: BoxFit.fill,
                                              border: Border.all(
                                                  color: Color(0xffBFCFCE),
                                                  width:
                                                      ScreenUtil().setWidth(1)),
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
                                            )
                                          : Container(
                                              alignment: Alignment.center,
                                              width: ScreenUtil().setWidth(85),
                                              height: ScreenUtil().setWidth(85),
                                              decoration: BoxDecoration(
                                                color: Color(0x80E8EEF4),
                                                border: Border.all(
                                                    color: Color(0xffBFCFCE),
                                                    width: ScreenUtil()
                                                        .setWidth(1)),
                                                borderRadius: BorderRadius.all(
                                                  Radius.circular(
                                                      ScreenUtil().setWidth(2)),
                                                ),
                                              ),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  SvgPicture.asset(
                                                      'assets/icon_upload_image.svg'),
                                                  Text(
                                                    'Upload',
                                                    style: TextStyle(
                                                        color:
                                                            Color(0xff215274),
                                                        fontSize: ScreenUtil()
                                                            .setSp(12),
                                                        fontWeight:
                                                            FontWeight.w700),
                                                  )
                                                ],
                                              ),
                                            ),
                                    ),
                                    onTap: () {
                                      showModalBottomSheet<void>(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return ImagePickerHelper(
                                              isCropped: true,
                                              cropStyle: CropStyle.rectangle,
                                              size: Size(400, 400),
                                              onDone: (file) {
                                                if (file == null) {
                                                  print(null);
                                                } else {
                                                  setState(() {
                                                    _image = file;
                                                  });
                                                }
                                              },
                                            );
                                          });
                                    },
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(24),
                                  ),
                                  Text(
                                    "Community Description",
                                    style: styleTitle(context,
                                        sizeText: ScreenUtil().setSp(12)),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  Container(
                                    padding: EdgeInsets.only(
                                        right: ScreenUtil().setWidth(15),
                                        left: ScreenUtil().setWidth(15),
                                        top: ScreenUtil().setHeight(12),
                                        bottom: ScreenUtil().setHeight(12)),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                          color: Color(0xffBFCFCE),
                                          width: ScreenUtil().setWidth(1)),
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(
                                            ScreenUtil().setWidth(2)),
                                      ),
                                    ),
                                    child: FormBuilderTextField(
                                      name: "description",
                                      style: fieldStyle,
                                      textAlign: TextAlign.start,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      maxLength: 256,
                                      minLines: 3,
                                      maxLines: 3,
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        hintText: 'Describe your community...',
                                        hintStyle: TextStyle(
                                            fontSize:ScreenUtil().setSp(16),
                                            color: Color(0xffBFCFCE),
                                            fontFamily: 'Nunito'),
                                      ),
                                      inputFormatters: [
                                        LengthLimitingTextInputFormatter(256),
                                      ],
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context,
                                            errorText: S
                                                .of(context)
                                                .fieldCannotBeEmpty),
                                      ]),
                                      keyboardType: TextInputType.text,
                                    ),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(24),
                                  ),
                                  Text(
                                    "In",
                                    style: styleTitle(context,
                                        sizeText: ScreenUtil().setSp(12)),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  FormBuilderTextField(
                                    name: "location",
                                    controller: _controllerLocation,
                                    onTap: () {
                                      FocusScope.of(context)
                                          .requestFocus(new FocusNode());
                                      goToGooglePlace(context);
                                    },
                                    style: fieldStyle,
                                    readOnly: true,
                                    showCursor: false,
                                    maxLines: 1,
                                    decoration: _getInputDecoration(
                                      'Location/Suburb',
                                    ),
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context,
                                          errorText:
                                              S.of(context).fieldCannotBeEmpty),
                                    ]),
                                    keyboardType: TextInputType.text,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(24),
                                  ),
                                  FormBuilderCheckbox(
                                      name: 'isPrivate',
                                      initialValue: false,
                                      activeColor: primary,
                                      decoration: InputDecoration(
                                          border: InputBorder.none),
                                      title: Text(
                                          'I’d like to create this community as Private',
                                          style: TextStyle(
                                              color: Color(0xff131415),
                                              fontWeight: FontWeight.w300,
                                              fontSize:
                                                  ScreenUtil().setSp(14)))),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(16),
                                  ),
                                  Container(
                                    width: MediaQuery.of(context).size.width,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        GFButton(
                                          onPressed: isEnabled
                                              ? () => createFunction(
                                                  _fbKey.currentState!.value)
                                              : null,fullWidthButton: true,
                                          padding: EdgeInsets.only(
                                            right: ScreenUtil().setWidth(40),
                                            left: ScreenUtil().setWidth(40),
                                          ),
                                          child: Text('Create',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                              )),
                                          shape: GFButtonShape.standard,
                                          color: primary,
                                          size: ScreenUtil().setWidth(48),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  TextStyle styleTitle(BuildContext context, {double sizeText = 13}) {
    return TextStyle(
        fontSize: ScreenUtil().setSp(sizeText),
        color: Color(0xff215274),
        fontWeight: FontWeight.w700);
  }

  @override
  void dispose() {
    _controllerLocation.dispose();
    super.dispose();
  }

  InputDecoration _getInputDecoration(String hintText, {int leftPadding = 16}) {
    return new InputDecoration(
      border: OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
            color: Color(0xffBFCFCE), width: ScreenUtil().setWidth(1)),
        borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
            color: Color(0xffBFCFCE), width: ScreenUtil().setWidth(1)),
        borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
      ),
      contentPadding: EdgeInsets.only(
        right: ScreenUtil().setWidth(16.0),
        left: ScreenUtil().setWidth(leftPadding),
      ),
      fillColor: Colors.white,
      hintText: hintText,
      hintStyle: TextStyle(
          fontSize: 16.0, color: Color(0xffBFCFCE), fontFamily: 'Nunito'),
    );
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
