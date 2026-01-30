
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/dao/interface/common_dao.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';

abstract class SelectCategoryState extends AppState {}

class CategoryParentList extends SelectCategoryState {
  List<CategoryStorage> list;
  CategoryParentList(this.list);
}
class CategoryChildrenList extends SelectCategoryState {
  List<CategoryStorage> list;
  CategoryChildrenList(this.list);
}

class SelectCategoryBloc extends Bloc {
  final CommonDao<CategoryStorage> _category;

  SelectCategoryBloc(this._category);

  getCategoriesParent() async {
    var parents = await _category.findAll("0");
    streamController.sink.add(CategoryParentList(parents));
  }
  getCategoriesChildrens(String id) async {
    var children = await _category.findAll(id);
    streamController.sink.add(CategoryChildrenList(children));
  }
}