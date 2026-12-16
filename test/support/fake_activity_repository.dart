import 'dart:async';

import 'package:project_orange/domain/activity.dart';
import 'package:project_orange/domain/repositories.dart';

/// Repositório em memória para testes de tela, sem banco.
class FakeActivityRepository implements ActivityRepository {
  FakeActivityRepository([Iterable<Activity> initial = const []]) {
    for (final activity in initial) {
      _items[activity.id] = activity;
    }
  }

  final Map<String, Activity> _items = {};
  final StreamController<List<Activity>> _changes =
  StreamController<List<Activity>>.broadcast();

  List<Activity> _sorted() {
    return _items.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  /// Atividades salvas agora, em ordem de nome (leitura síncrona para testes).
  List<Activity> get items => _sorted();

  @override
  Future<List<Activity>> getAll() async => _sorted();

  @override
  Stream<List<Activity>> watchAll() async* {
    yield _sorted();
    yield* _changes.stream;
  }

  @override
  Future<Activity?> getById(String id) async => _items[id];

  @override
  Future<void> save(Activity activity) async {
    _items[activity.id] = activity;
    _changes.add(_sorted());
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(_sorted());
  }
}