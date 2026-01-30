
import 'package:vendeex_mobile_app/data/dao/interface/common_dao.dart';
import 'package:vendeex_mobile_app/data/database/database.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';

class CategoryDao implements CommonDao<CategoryStorage>{
  final dbProvider = DatabaseProvider.dbProvider;

  @override
  Future<bool> add(CategoryStorage categoryStorage) async {
    final db = await dbProvider.database;
    int result = await db!.insert(categoryTABLE, categoryStorage.toJson());
//    await db.close();
    return result == 1;
  }

  @override
  Future<bool> addAll(List<CategoryStorage> list) async {
    final db = await dbProvider.database;
    int result = 0;
    for (CategoryStorage categoryStorage in list) {
      List<Map<String, dynamic>> rawCategory =
      await db!.query(categoryTABLE, where: 'id = ?', whereArgs: [categoryStorage.id]);
      if(rawCategory.isNotEmpty){
        await db.update(categoryTABLE, categoryStorage.toJson(), where: 'id = ?', whereArgs: [categoryStorage.id]);
      }else{
        await db.insert(categoryTABLE, categoryStorage.toJson());
      }
      result++;
    }
//    await db.close();
    return result != list.length;
  }

  @override
  Future<CategoryStorage?> find(String id) async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> rawPromotions =
    await db!.query(categoryTABLE, where: 'id = ?', whereArgs: [id]);

//    await db.close();

    return rawPromotions.isNotEmpty?CategoryStorage.fromJson(rawPromotions[0]):null;
  }
  @override
  Future<List<CategoryStorage>> findAll(String id) async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> rawCategories = await db!.query(categoryTABLE, where: 'id_parent = ?', whereArgs: [id]);
    List<CategoryStorage> list = rawCategories.isNotEmpty ? rawCategories.map((promo) => CategoryStorage.fromJson(promo)).toList() : [];
    //    await db.close();

    return list;
  }

  @override
  Future<bool> removeAll() async {
    final db = await dbProvider.database;
    int result = await db!.delete(categoryTABLE);

//    await db.close();

    return result == 1;
  }

  Future<bool> updateAll(List<CategoryStorage> list) async {
    final db = await dbProvider.database;
    int result = 0;

    list.map((category) async {
      await db!.update(categoryTABLE, category.toJson(), where: 'id = ?', whereArgs: [category.id]);
      result++;
    });

//    await db.close();
    return result != list.length;
  }

  @override
  Future<bool> update(CategoryStorage categoryStorage) async {
    final db = await dbProvider.database;

    int result = await db!
        .update(categoryTABLE, categoryStorage.toJson(), where: 'id = ?', whereArgs: [categoryStorage.id]);

//    await db.close();

    return result == 1;
  }

  @override
  Future<List<CategoryStorage>> getAll() async {
    final db = await dbProvider.database;
    List<Map<String, dynamic>> rawCategories = await db!.query(categoryTABLE, where: 'name != ?',whereArgs: ["-"]);
    List<CategoryStorage> list = rawCategories.isNotEmpty ? rawCategories.map((promo) => CategoryStorage.fromJson(promo)).toList() : [];
    //    await db.close();

    return list;
  }

}