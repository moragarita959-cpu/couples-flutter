import '../../domain/entities/todo_entry.dart';
import '../../domain/entities/todo_item.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/todo_mock_data_source.dart';

class TodoRepositoryImpl implements TodoRepository {
  const TodoRepositoryImpl(this._dataSource);

  final TodoMockDataSource _dataSource;

  @override
  Future<List<TodoEntry>> getTodos() {
    return _dataSource.getTodos();
  }

  @override
  Future<TodoEntry> createTodo({
    required String title,
    required String description,
    required DateTime? dueAt,
    required TodoOwner owner,
  }) {
    return _dataSource.createTodo(
      title: title,
      description: description,
      dueAt: dueAt,
      owner: owner,
    );
  }

  @override
  Future<void> setMyDone(String todoId, bool done) {
    return _dataSource.setMyDone(todoId, done);
  }
}
