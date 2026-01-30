import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/ui/request/ListChooseSubCategory.dart';

class ListChooseCategoriesNewPage extends StatefulWidget {
  final List<CategoryStorage> categories;

  const ListChooseCategoriesNewPage({Key? key, required this.categories})
      : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _ListOfGroupedState();
  }
}

class _ListOfGroupedState extends State<ListChooseCategoriesNewPage> {

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  List<CategoryStorage> groupTitles = [];

  @override
  void initState() {
    super.initState();
    groupTitles = getCategories();

  }

  List<CategoryStorage> getCategories() {
    return widget.categories
        .where((element) => element.idParent == "0")
        .toList();
  }

  List<CategoryStorage> getSubCategories(String id) {
    return widget.categories
        .where((element) => element.idParent == id)
        .toList();
  }
  goToCategories(BuildContext context, String id, String title) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
              child: ListChooseSubCategoryPage(
                categories: getSubCategories(id),title: title,
              ))),
    );
    if (results != null) {
      if (results.containsKey('selectCategories')) {
        Navigator.of(context).pop({'selectCategories': results["selectCategories"]});
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 2.0,
        backgroundColor: Colors.white,
        title: SvgPicture.asset(
          "assets/logo_VendeeX.svg",
          height: ScreenUtil().setWidth(32),
          fit: BoxFit.fitHeight,
        ),
      ),
      body: getViewCategories(),
    );
  }

  select(String id, String title) async {
    //final list = await global.currentState.getAllValues();

    goToCategories(context, id, title);
  }

  Widget getViewCategories() {
    return Container(
      padding: EdgeInsets.only(top: ScreenUtil().setHeight(50)),
      margin: EdgeInsets.only(
          right: ScreenUtil().setWidth(16), left: ScreenUtil().setWidth(16)),
      alignment: Alignment.center,
      child: GridView.builder(
        itemCount: groupTitles.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: ScreenUtil().setWidth(8),
          childAspectRatio: 0.8,
          mainAxisSpacing: ScreenUtil().setWidth(8),
        ),
        itemBuilder: (BuildContext context, int index) {
          return _buildItem(index);
        },
      ),
    );
  }

  Widget _buildItem(
    int index,
  ) {
    var category = groupTitles[index];
    return GestureDetector(
      child: Container(
          alignment: Alignment.center,
          color: Colors.white,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SvgPicture.network(
                category.img!,
                fit: BoxFit.fitWidth,
              ),
              SizedBox(
                height: ScreenUtil().setWidth(10),
              ),
              Flexible(
                child: Text(
                  category.name!,
                  style: TextStyle(
                      color: Color(0xff131415),
                      fontSize: ScreenUtil().setSp(10),
                      fontWeight: FontWeight.w700),
                ),
              )
            ],
          )),
      onTap: () {
        select(category.id!, category.name!);
      },
    );
  }
}
