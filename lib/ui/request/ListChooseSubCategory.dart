import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';
import 'package:getwidget/types/gf_button_type.dart';
import 'package:multiselect_scope/multiselect_scope.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class ListChooseSubCategoryPage extends StatefulWidget {
  ListChooseSubCategoryPage({Key? key, required this.categories, required this.title})
      : super(key: key);

  final List<CategoryStorage> categories;
  final String title;

  @override
  _ListChooseSubCategoryState createState() => _ListChooseSubCategoryState();
}

class _ListChooseSubCategoryState extends State<ListChooseSubCategoryPage> {
  late List<CategoryStorage> _items;
  late List<CategoryStorage> selected;
  late MultiselectController _multiselectController;

  @override
  void initState() {
    super.initState();
    _items = widget.categories;
    _multiselectController = MultiselectController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 2.0,
        backgroundColor: Colors.white,
        title: Text(
          widget.title,
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            padding: EdgeInsets.all(ScreenUtil().setWidth(12)),
            height: ScreenUtil().setHeight(24),
            child: GFButton(
              onPressed: () {
                Navigator.of(context).pop({'selectCategories': selected});
              },
              type: GFButtonType.solid,
              color: Color(0xFF52B04C),
              text: "Search",
              size: ScreenUtil().setWidth(24),
            ),
          )
        ],
      ),

      body: MultiselectScope<CategoryStorage>(
        controller: _multiselectController,
        dataSource: _items,
        clearSelectionOnPop: true,
        keepSelectedItemsBetweenUpdates: false,
        onSelectionChanged: (indexes, items) {
          selected = items;
          return;
          //
        },
        child: Padding(
          padding: EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: ListView.separated(
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final controller = MultiselectScope.controllerOf(context);
                    final itemIsSelected = controller.isSelected(index);
                    return InkWell(
                      onLongPress: () {
                        if (!controller.selectionAttached) {
                          controller.select(index);
                        }
                      },
                      onTap: () {
                        debugPrint('Item is selected: $itemIsSelected');

                        controller.select(index);
                      },
                      child: Container(
                          padding: EdgeInsets.only(
                              right: ScreenUtil().setWidth(16),
                              left: ScreenUtil().setWidth(4),
                              bottom: ScreenUtil().setHeight(8),
                              top: ScreenUtil().setHeight(8)),
                          child: Row(
                            children: [
                              SvgPicture.network(
                                _items[index].img!,
                                height: ScreenUtil().setWidth(32),
                                width: ScreenUtil().setWidth(32),
                              ),
                              SizedBox(
                                width: ScreenUtil().setWidth(4),
                              ),
                              Expanded(
                                child: Text(
                                  _items[index].name!,
                                  style: TextStyle(
                                      fontWeight: itemIsSelected
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      fontSize: ScreenUtil().setSp(16),
                                      color: itemIsSelected
                                          ? Color(0xff215274)
                                          : Color(0xff131415)),
                                ),
                              ),
                              if (itemIsSelected)
                                Icon(
                                  Icons.check,
                                  color: Color(0xff215274),
                                )
                            ],
                          )),
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return Divider(
                      color: Color(0xffE8EEF4),
                      height: ScreenUtil().setWidth(1),
                      thickness: ScreenUtil().setWidth(1),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: GFButton(
                      onPressed: () {
                        setState(() {
                          _multiselectController.selectAll();
                        });
                      },
                      padding: EdgeInsets.symmetric(
                        horizontal: ScreenUtil().setWidth(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.select_all,
                            color: Colors.white,
                          ),
                          SizedBox(
                            width: ScreenUtil().setWidth(4),
                          ),
                          Text('Select all',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              )),
                        ],
                      ),
                      shape: GFButtonShape.standard,
                      color: Color(0xFF52B04C),
                    ),
                  ),
                  SizedBox(
                    width: ScreenUtil().setWidth(16),
                  ),
                  Expanded(
                    child: GFButton(
                      onPressed: () {
                        setState(() {
                          _multiselectController.clearSelection();
                        });
                      },
                      padding: EdgeInsets.symmetric(
                        horizontal: ScreenUtil().setWidth(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.clear_all,
                            color: Colors.white,
                          ),
                          SizedBox(
                            width: ScreenUtil().setWidth(4),
                          ),
                          Text('Clear',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              )),
                        ],
                      ),
                      shape: GFButtonShape.standard,
                      color: Colors.redAccent,
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
