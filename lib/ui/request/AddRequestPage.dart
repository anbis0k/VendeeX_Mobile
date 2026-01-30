import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/ui/request/AddRequestTwoPage.dart';
import 'package:vendeex_mobile_app/ui/request/SelectCategoryPage.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:vendeex_mobile_app/ui/request/add_request_bloc.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';

class AddRequestPage extends StatefulWidget {
  const AddRequestPage({
    Key? key,

    /// If set, enable the FusedLocationProvider on Android
    required this.androidFusedLocation,
    this.communityId,
  }) : super(key: key);

  final bool androidFusedLocation;
  final String? communityId;

  @override
  _AddRequestState createState() => _AddRequestState();
}

class _AddRequestState extends WidgetSate<AddRequestPage, AddRequestBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  final TextEditingController _controllerCategory = TextEditingController();
  bool isEnabled = false;

  List<dynamic> images = [];
  late CategoryStorage categoryStorage;
  List<CommunityShot> activeCommunities = [];
  List<CategoryStorage> categories = [];
  List<CategoryStorage> subCategories = [];
  CreateRequest mCreateRequest = CreateRequest();
  String subCategoryId = "df7a45158b90660011ff85cc";

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is CreateRequestSuccess) {
        if (images.isNotEmpty) {
          bloc!.uploadImages(images, data.requestItem.id!);
        } else {
          Navigator.of(context).pop({'isUpdate': true});
        }
      } else if (data is Success) {
        Navigator.of(context).pop({'isUpdate': true});
      } else if (data is CommunityShotList) {
        activeCommunities = data.list;
      } else if (data is CategoryFromId) {
        categoryStorage = data.categoryStorage!;
        setState(() {
          _controllerCategory.text = categoryStorage.name!;
        });
      } else if (data is CategoryList) {
        categories = data.list.cast<CategoryStorage>();
        _onSelectedCategory('df6a45158b90660011ff85cc');
      } else if (data is SubCategoryList) {
        setState(() {
          // subCategoryId = data.firstId;
          if (data.firstId == subCategoryId) {
            _fbKey.currentState!.fields["subCategoryId"]!
                .didChange(subCategoryId);
          }
          subCategories = data.list.cast<CategoryStorage>();
        });
      }
    });
    bloc!.getCommunity();
    bloc!.getCategories();
    super.initState();
  }

  selectCategory(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: SelectCategoryPage())),
    );
    if (results != null && results.containsKey('idCategory')) {
      String id = results['idCategory'];
      bloc!.getCategoriesFromId(id);
    }
  }

  openStepTwo(CreateRequest createRequest) async {
    final results = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => ThemeConsumer(
                    child: AddRequestTwoPage(
                  createRequest: createRequest,
                ))));

    if (results != null && results.containsKey('createRequest')) {
      setState(() {
        mCreateRequest = results['createRequest'];
      });
    }
  }

  nextFunction(Map<String, dynamic> json) {
    print("Value - $json");
    if (_fbKey.currentState!.saveAndValidate()) {
      mCreateRequest.categoryId = json["categoryId"];
      mCreateRequest.subCategoryId = json["subCategoryId"];
      mCreateRequest.communityId =
          json["communityId"] != null ? json["communityId"] : "";
      mCreateRequest.title = json["title"];
      mCreateRequest.description = json["description"];
      mCreateRequest.actionType = json["actionType"];
      openStepTwo(mCreateRequest);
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

  void _onSelectedCategory(String? categoryId) async {
    if (categoryId != null) bloc!.getSubCategories(categoryId);
  }

  @override
  Widget build(BuildContext context) {
    TextStyle titleStyle = TextStyle(
        color: Color(0xff215274),
        fontSize: ScreenUtil().setSp(14),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700);
    TextStyle fieldStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(16),
        fontWeight: FontWeight.w300,
        fontFamily: 'Nunito');
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: <Widget>[
          Container(
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text: "1",
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(22),
                  color: Color(0xFF131415),
                ),
                children: <TextSpan>[
                  TextSpan(
                      text: '/3',
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(17),
                        color: Color(0xFF131415),
                      ))
                ],
              ),
            ),
            alignment: Alignment.center,
            padding: EdgeInsets.only(right: ScreenUtil().setWidth(16)),
          )
        ],
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: Column(
                  children: <Widget>[
                    Container(
                      height: ScreenUtil().setHeight(8),
                      color: Color(0xffE8EEF4),
                      width: MediaQuery.of(context).size.width,
                      alignment: Alignment.centerLeft,
                      child: Container(
                          height: ScreenUtil().setHeight(8),
                          width: (MediaQuery.of(context).size.width / 3),
                          decoration: BoxDecoration(
                            color: Color(0xff215274),
                            borderRadius: BorderRadius.only(
                                bottomRight:
                                    Radius.circular(ScreenUtil().setWidth(4)),
                                topRight:
                                    Radius.circular(ScreenUtil().setWidth(4))),
                          )),
                    ),
                    Container(
                      padding: EdgeInsets.only(
                          left: ScreenUtil().setWidth(16),
                          top: ScreenUtil().setHeight(23),
                          right: ScreenUtil().setWidth(16)),
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(
                            "Create new request",
                            style: TextStyle(
                                color: colorText,
                                fontSize: ScreenUtil().setSp(34),
                                fontWeight: FontWeight.w700),
                          ))
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: EdgeInsets.only(
                                  top: ScreenUtil().setHeight(24),
                                  left: ScreenUtil().setWidth(16),
                                  right: ScreenUtil().setWidth(16),
                                  bottom: ScreenUtil().setHeight(24)),
                              child: FormBuilder(
                                key: _fbKey,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                initialValue: {
                                  "communityId": widget.communityId,
                                },
                                onChanged: () {
                                  if (_fbKey.currentState!.saveAndValidate()) {
                                    enableButton();
                                  } else {
                                    disableButton();
                                  }
                                },
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Category',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderDropdown<String>(
                                      name: "categoryId",
                                      style: fieldStyle,
                                      initialValue: "df6a45158b90660011ff85cc",
                                      decoration: _getInputDecoration(
                                          "Select Category"),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context)
                                      ]),
                                      onChanged: (newValue) {
                                        if (newValue != null) {
                                          _fbKey.currentState!
                                              .fields["subCategoryId"]!
                                              .reset();
                                          _onSelectedCategory(newValue as String);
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
                                      style: titleStyle,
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
                                      'Community',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderDropdown<String>(
                                      name: "communityId",
                                      style: textRegisterStyle,
                                      valueTransformer: (value) {
                                        if (value != null)
                                          return value.toString();
                                        return "";
                                      },
                                      allowClear: true,
                                      decoration:
                                          _getInputDecoration("Community"),
                                      items: activeCommunities.isNotEmpty
                                          ? activeCommunities.map((community) {
                                              return DropdownMenuItem(
                                                  value: community.id,
                                                  child: Text(
                                                      '${community.name}'));
                                            }).toList()
                                          : [],
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),

                                    Text(
                                      'Title/Heading',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderTextField(
                                      name: "title",
                                      style: fieldStyle,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      maxLength: 80,
                                      decoration: _getInputDecoration(
                                          "Title of Request"),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context),
                                        FormBuilderValidators.maxLength(
                                          context,
                                          80,
                                        ),
                                      ]),
                                      keyboardType: TextInputType.text,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(8),
                                    ),
                                    Text(
                                      'Description of item',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderTextField(
                                      name: "description",
                                      style: textRegisterStyle,
                                      textAlign: TextAlign.start,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      maxLength: 256,
                                      minLines: 4,
                                      maxLines: 4,
                                      decoration: _getInputDecoration(
                                        "Describe your request...",
                                      ),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context),
                                        FormBuilderValidators.maxLength(
                                          context,
                                          256,
                                        ),
                                      ]),
                                      keyboardType: TextInputType.text,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(8),
                                    ),
                                    Text(
                                      'I want to:',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderRadioGroup(
                                      decoration: _getInputDecoration(''),
                                      activeColor: primary,
                                      orientation: OptionsOrientation.vertical,
                                      name: 'actionType',
                                      initialValue: 0,
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context)
                                      ]),
                                      options: actionTypeOptions
                                          .map((actionType) =>
                                              FormBuilderFieldOption(
                                                value: actionType.id,
                                                child: Text(
                                                  '${actionType.name}',
                                                  style: fieldStyle,
                                                ),
                                              ))
                                          .toList(growable: false),
                                    ),

                                    // FormBuilderImagePicker(
                                    //   attribute: 'images',
                                    //   maxHeight: 600,
                                    //   maxWidth: 600,
                                    //   imageQuality: 80,
                                    //   imageMargin: EdgeInsets.all(
                                    //       ScreenUtil().setWidth(8)),
                                    //   decoration: const InputDecoration(
                                    //     labelText: 'Images',
                                    //   ),
                                    //   maxImages: 5,
                                    //   iconColor: secondPrimary,
                                    //   // readOnly: true,
                                    //   validators: [],
                                    // ),
                                    // SizedBox(height: 15),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: ScreenUtil().setHeight(100),
                      padding: EdgeInsets.only(
                        left: ScreenUtil().setWidth(16),
                        right: ScreenUtil().setWidth(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          GFButton(
                            onPressed: isEnabled
                                ? () => nextFunction(_fbKey.currentState!.value)
                                : null,
                            fullWidthButton: true,
                            child: Text('Next',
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
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  InputDecoration _getInputDecoration(String hintText, {int padding = 0}) {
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
      fillColor: Colors.white,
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

  String _fusedLocationNote() {
    if (widget.androidFusedLocation) {
      return 'Geolocator is using the Android FusedLocationProvider. This requires Google Play Services to be installed on the target device.';
    }

    return 'Geolocator is using the raw location manager classes shipped with the operating system.';
  }
}
