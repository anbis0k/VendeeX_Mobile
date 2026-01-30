import 'dart:math';

import 'package:checkbox_grouped/checkbox_grouped.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class ListOfGrouped extends StatefulWidget {
  final List<CategoryStorage> categories;

  const ListOfGrouped({Key? key, required this.categories}) : super(key: key);
  @override
  State<StatefulWidget> createState() {
    return _ListOfGroupedState();
  }
}

class _ListOfGroupedState extends State<ListOfGrouped> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  List<CategoryStorage> groupTitles = [];
  late ListGroupController controller;
  var list = [];

  @override
  void initState() {
    super.initState();
    groupTitles=getCategories();
    controller = ListGroupController(
      isMultipleSelectionPerGroup: List.generate(groupTitles.length, (index) => true)
    );
  }
   List<CategoryStorage> getCategories(){
    return widget.categories.where((element) => element.idParent=="0").toList();
   }
  List<CategoryStorage> getSubCategories(String id){
    return widget.categories.where((element) => element.idParent==id).toList();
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
        actions: [
          IconButton(
            icon: Icon(Icons.check,color: primary,),
            onPressed: ()  {
              select();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ListGroupedCheckbox<CategoryStorage>(
              controller: controller,
              groupTitles: List.generate(groupTitles.length, (index) => groupTitles[index].name!),
              values: List.generate(
                groupTitles.length,
                    (i) =>
                    getSubCategories(groupTitles[i].id!),
              ),
              titles: List.generate(
                groupTitles.length,
                    (i) => List.generate(getSubCategories(groupTitles[i].id!).length, (j) => getSubCategories(groupTitles[i].id!)[j].name!),
              ),
             // isMultipleSelectionPerGroup: List.generate(groupTitles.length, (index) => true),
              onSelectedGroupChanged: (list) {
                this.list = list;
              },

            ),

          ],
        ),
      ),
    );
  }
  select()async{
    //final list = await global.currentState.getAllValues();
    Navigator.of(context).pop({'selectCategories': this.list});
  }
}
