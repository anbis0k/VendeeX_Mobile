import 'dart:ui';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getwidget/getwidget.dart';
import 'package:image_cropper/image_cropper.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/image_object.dart';
import 'package:vendeex_mobile_app/ui/request/AddRequestTwoPage.dart';
import 'package:vendeex_mobile_app/ui/request/SelectCategoryPage.dart';
import 'package:vendeex_mobile_app/utils/image_picker_type.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:vendeex_mobile_app/ui/request/add_request_bloc.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';

class AddRequestThreePage extends StatefulWidget {
  const AddRequestThreePage({
    Key? key,
    required this.createRequest,
  }) : super(key: key);

  final CreateRequest createRequest;


  @override
  _AddRequestThreeState createState() => _AddRequestThreeState(createRequest);
}

class _AddRequestThreeState
    extends WidgetSate<AddRequestThreePage, AddRequestBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  final _scrollImages = ScrollController();
  bool isEnabled = false;
  CreateRequest createRequest;
  List<dynamic> images = [];
  late CategoryStorage categoryStorage;
  List<CommunityShot> activeCommunities = [];
  List<CategoryStorage> categories = [];
  List<CategoryStorage> subCategories = [];
  int countImage = 0;
  List<ImageObject> _listImage = [
    ImageObject(),
    ImageObject(),
    ImageObject(),
    ImageObject(),
    ImageObject(),
    ImageObject(),
  ];

  _AddRequestThreeState(this.createRequest);

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is CreateRequestSuccess) {
        images=[];
        _listImage.where((element) => element.imgFile!=null).forEach((element) {
          images.add(element.imgFile);
        });
        if (images.isNotEmpty) {
          bloc!.uploadImages(images, data.requestItem.id!);
        } else {
          showDialogSuccess();
        }
      } else if (data is Success) {
        showDialogSuccess();
      } else if (data is CommunityShotList) {
        activeCommunities = data.list;
      } else if (data is CategoryList) {
        setState(() {
          categories = data.list.cast<CategoryStorage>();
        });
      } else if (data is SubCategoryList) {
        setState(() {
          subCategories = data.list.cast<CategoryStorage>();
        });
      }
    });
    if (createRequest.listImage != null) {
      _listImage = createRequest.listImage!;
      countImage =
          _listImage.where((element) => element.imgFile != null).length;
    }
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

  openStepTwo(CreateRequest createRequest) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => ThemeConsumer(
                    child: AddRequestTwoPage(
                  createRequest: createRequest,
                ))));
  }

  nextFunction() {

    bloc!.create(createRequest);
  }

  goBack(BuildContext context) {
    createRequest.listImage = _listImage;
    Navigator.of(context).pop({'createRequest': createRequest});
  }


  @override
  Widget build(BuildContext context) {

    TextStyle titleStyle = TextStyle(
        color: Color(0xff215274),
        fontSize: ScreenUtil().setSp(14),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700);
    TextStyle fieldStyle = TextStyle(
        color: Color(0xff6C757D),
        fontSize: ScreenUtil().setSp(14),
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
                text: "3",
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
          onPressed: () => goBack(context),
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
                          width: (MediaQuery.of(context).size.width -
                              ScreenUtil().setWidth(30)),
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
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.only(
                          left: ScreenUtil().setWidth(16),
                          top: ScreenUtil().setHeight(23),
                          right: ScreenUtil().setWidth(16)),
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(
                            "Request photos ($countImage)",
                            style: TextStyle(
                                color: colorText,
                                fontSize: ScreenUtil().setSp(34),
                                fontWeight: FontWeight.w700),
                          ))
                        ],
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.only(
                              top: ScreenUtil().setHeight(24),
                              left: ScreenUtil().setWidth(16),
                              right: ScreenUtil().setWidth(16),
                              bottom: ScreenUtil().setHeight(24)),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Images',
                                style: titleStyle,
                              ),
                              SizedBox(
                                height: ScreenUtil().setHeight(8),
                              ),
                              Text(
                                'Upload to 5 photos. Make be a .jpg, .png, .pdf or .tiff file smaller than 10MB and at least 400px by 400px',
                                style: fieldStyle,
                              ),
                              SizedBox(
                                height: ScreenUtil().setHeight(8),
                              ),
                              //
                            ],
                          ),
                        ),
                      ],
                    ),
                    Expanded(child: getListViewImages()),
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
                            onPressed: () =>
                                nextFunction(),
                            fullWidthButton: true,
                            child: Text('Create',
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
    _scrollImages.dispose();
    super.dispose();
  }

  void showDialogSuccess() async {
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            goToHome(
              context,
            );
          },
          child: Text(
            'Back to Home',
            style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setWidth(17),
                fontWeight: FontWeight.w700),
          ),
        ),
        title: Column(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              color: primary,
              size: ScreenUtil().setWidth(48),
            ),
            Text(
              "Success!",
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        message: Text(
          "Your Request  ${createRequest.title} was successfully created!",
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setWidth(20),
              fontWeight: FontWeight.w700),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              goToHome(context, page: 1);
            },
            child: Text(
              'View My Request',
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

  Widget getListViewImages() {
    return Container(
      margin: EdgeInsets.only(
          right: ScreenUtil().setWidth(16), left: ScreenUtil().setWidth(16)),
      alignment: Alignment.center,
      child: GridView.builder(
        itemCount: _listImage.length,
        controller: _scrollImages,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: ScreenUtil().setWidth(16),
          childAspectRatio: 1,
          mainAxisSpacing: ScreenUtil().setWidth(16),
        ),
        itemBuilder: (BuildContext context, int index) {
          return _buildImageItem(index);
        },
      ),
    );
  }

  Widget _buildImageItem(
    int index,
  ) {
    ImageObject image = _listImage[index];
    return index != 5
        ? Container(
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.topRight,
              children: <Widget>[
                Container(
                  margin: EdgeInsets.all(ScreenUtil().setWidth(5)),
                  alignment: Alignment.center,
                  child: image.imgFile != null
                      ? Container(
                          padding: EdgeInsets.all(ScreenUtil().setWidth(3)),
                          width: double.infinity,
                          height: double.infinity,
                          child: ExtendedImage.file(
                            image.imgFile!,
                            fit: BoxFit.contain,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0x80E8EEF4),
                            border: Border.all(
                                color: Color(0xffBFCFCE),
                                width: ScreenUtil().setWidth(1)),
                            borderRadius: BorderRadius.all(
                                Radius.circular(ScreenUtil().setWidth(2))),
                          ),
                        )
                      : SvgPicture.asset(
                          image.urlAssets!,
                          fit: BoxFit.fill,
                        ),
                ),
                if (image.imgFile != null)
                  InkWell(
                    onTap: () {
                      setState(() {
                        image.imgFile = null;
                        _listImage.sort((a, b) => (b.imgFile != null)
                            .toString()
                            .compareTo((a.imgFile != null).toString()));
                        countImage = _listImage
                            .where((element) => element.imgFile != null)
                            .length;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      height: ScreenUtil().setWidth(24),
                      width: ScreenUtil().setWidth(24),
                      child: Icon(
                        CupertinoIcons.clear_circled,
                        size: ScreenUtil().setWidth(20),
                        color: Color(0xff215274),
                      ),
                    ),
                  ),
              ],
            ),
          )
        : Container(
            child: GFIconButton(
              onPressed: countImage != 5
                  ? () => {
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
                                      _listImage[_listImage.indexWhere(
                                              (element) =>
                                                  element.imgFile == null)]
                                          .imgFile = file;
                                      countImage = _listImage
                                          .where((element) =>
                                              element.imgFile != null)
                                          .length;
                                    });
                                  }
                                },
                              );
                            })
                      }
                  : null,
              color: Color(0x80E8EEF4),
              borderSide: BorderSide(width: 1, color: Color(0xffBFCFCE)),
              icon: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.enhance_photo_translate_outlined,
                    color:
                        countImage == 5 ? Color(0xffBFCFCE) : Color(0xff215274),
                    size: ScreenUtil().setWidth(31),
                  ),
                  Text(
                    'Add Photos',
                    style: TextStyle(
                        color: countImage == 5
                            ? Color(0xffBFCFCE)
                            : Color(0xff215274),
                        fontSize: ScreenUtil().setSp(12),
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700),
                  )
                ],
              ),
            ),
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
