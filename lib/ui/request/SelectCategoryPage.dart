import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/request/select_cantry_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class SelectCategoryPage extends StatefulWidget {
  @override
  _SelectCategoryState createState() => _SelectCategoryState();
}

class _SelectCategoryState
    extends WidgetSate<SelectCategoryPage, SelectCategoryBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  bool isEnabled = false;

  List<CategoryStorage> categoriesParent = [];
  List<CategoryStorage> categoriesChildren = [];
  late CategoryStorage categoryStorage;

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is Success) {
        Navigator.of(context).pop({'isUpdate': true});
      } else if (data is CategoryParentList) {
        setState(() {
          categoriesParent = data.list.cast<CategoryStorage>();
        });
      } else if (data is CategoryChildrenList) {
        setState(() {
          categoriesChildren = data.list.cast<CategoryStorage>();
        });
      }
    });
    bloc!.getCategoriesParent();
    super.initState();
  }

  createFunction(Map<String, dynamic> json) {
    print("Value - $json");
    Navigator.of(context).pop({'idCategory': json["categoryId"]});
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

  void _onSelectedParent(String parentId) async {
    _fbKey.currentState!.fields["categoryId"]!.reset();
    bloc!.getCategoriesChildrens(parentId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: Icon(CupertinoIcons.back),
          onPressed: () => goBack(context),
        ),
        backgroundColor: Color(0xFFFFFFFF),
        centerTitle: true,
        title: Text(
          "Select category",
          style: titleStyle,
        ),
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
                                top: ScreenUtil().setHeight(18),
                                left: ScreenUtil().setWidth(24),
                                right: ScreenUtil().setWidth(24),
                                bottom: ScreenUtil().setHeight(18)),
                            child: FormBuilder(
                              key: _fbKey,
                              autovalidateMode: AutovalidateMode.always,
                              onChanged: () {
                                if (_fbKey.currentState!.saveAndValidate()) {
                                  enableButton();
                                } else {
                                  disableButton();
                                }
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  SizedBox(
                                    height: ScreenUtil().setHeight(8),
                                  ),
                                  FormBuilderDropdown<String>(
                                    name: "categoryParent",
                                    style: textRegisterStyle,
                                    valueTransformer: (value) {
                                      if (value != null)
                                        return value.toString();
                                      return "";
                                    },
                                    decoration: _getInputDecoration("Category"),
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context)
                                    ]),
                                    onChanged: (newValue) {
                                      if (newValue != null) {
                                        _onSelectedParent(newValue as String);
                                      }
                                    },
                                    items: categoriesParent.isNotEmpty
                                        ? categoriesParent.map((category) {
                                            return DropdownMenuItem(
                                                value: category.id,
                                                child:
                                                    Text('${category.name}'));
                                          }).toList()
                                        : [],
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(8),
                                  ),
                                  FormBuilderDropdown<String>(
                                    name: "categoryId",
                                    style: textRegisterStyle,
                                    valueTransformer: (value) {
                                      if (value != null)
                                        return value.toString();
                                      return "";
                                    },
                                    decoration:
                                        _getInputDecoration("Subcategory"),
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context)
                                    ]),
                                    items: categoriesChildren.isNotEmpty
                                        ? categoriesChildren.map((category) {
                                            return DropdownMenuItem(
                                                value: category.id,
                                                child:
                                                    Text('${category.name}'));
                                          }).toList()
                                        : [],
                                  ),
                                  SizedBox(height: 15),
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
                                              : null,
                                          padding: EdgeInsets.only(
                                            right: ScreenUtil().setWidth(40),
                                            left: ScreenUtil().setWidth(40),
                                          ),
                                          child: Text("Select",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                              )),
                                          shape: GFButtonShape.pills,
                                          color: Color(0xFF52B04C),
                                          size: ScreenUtil().setWidth(50),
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

  @override
  void dispose() {
    super.dispose();
  }

  InputDecoration _getInputDecoration(String hintText, {int padding = 0}) {
    return InputDecoration(
      border: OutlineInputBorder(),
      labelText: hintText,
      hintText: hintText,
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: secondPrimary),
        borderRadius: BorderRadius.circular(8.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: secondPrimary),
        borderRadius: BorderRadius.circular(8.0),
      ),
      filled: true,
      contentPadding: EdgeInsets.only(
          right: ScreenUtil().setWidth(10),
          left: ScreenUtil().setWidth(10),
          bottom: ScreenUtil().setWidth(padding),
          top: ScreenUtil().setWidth(padding)),
      fillColor: Color(0xffF0F0F0),
      hintStyle: textHintRegisterStyle,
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
