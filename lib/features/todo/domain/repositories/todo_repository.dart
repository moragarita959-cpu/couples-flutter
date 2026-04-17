import '../entities/todo_entry.dart';
import '../entities/todo_item.dart';

abstract class TodoRepository {
  Future<List<TodoEntry>> getTodos();

  Future<TodoEntry> createTodo({
    required String title,
    required String description,
    required DateTime? dueAt,
    required TodoOwner owner,
  });

  Future<void> setMyDone(String todoId, bool done);
}
