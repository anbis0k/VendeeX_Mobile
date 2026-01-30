import 'dart:async';

abstract class CommonDao<Entity> {
  Future<bool> add(Entity e);

  Future<bool> addAll(List<Entity> e);

  Future<bool> removeAll();

  Future<bool> update(Entity model);

  Future<Entity?> find(String id);

  Future<List<Entity>> findAll(String id);

  Future<List<Entity>> getAll();
}