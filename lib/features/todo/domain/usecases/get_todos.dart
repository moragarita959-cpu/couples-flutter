import '../entities/todo_entry.dart';
import '../repositories/todo_repository.dart';

class GetTodos {
  const GetTodos(this._repository);

  final TodoRepository _repository;

  Future<List<TodoEntry>> call() {
    return _repository.getTodos();
  }
}
