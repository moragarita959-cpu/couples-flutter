import '../../domain/entities/todo_item.dart';

class TodoItemModel extends TodoItem {
  const TodoItemModel({
    required super.id,
    required super.title,
    required super.description,
    required super.dueAt,
    required super.owner,
    required super.createdAt,
  });
}
