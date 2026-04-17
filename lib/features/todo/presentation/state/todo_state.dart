import '../../domain/entities/todo_entry.dart';
import '../../domain/entities/todo_item.dart';

enum TodoFilter { mine, partner, shared }

class TodoState {
  const TodoState({
    this.entries = const <TodoEntry>[],
    this.filter = TodoFilter.mine,
    this.errorMessage,
  });

  static const Object _noChange = Object();

  final List<TodoEntry> entries;
  final TodoFilter filter;
  final String? errorMessage;

  List<TodoEntry> get filteredEntries {
    switch (filter) {
      case TodoFilter.mine:
        return entries
            .where(
              (e) =>
                  e.item.owner == TodoOwner.me ||
                  e.item.owner == TodoOwner.shared,
            )
            .toList();
      case TodoFilter.partner:
        return entries
            .where(
              (e) =>
                  e.item.owner == TodoOwner.partner ||
                  e.item.owner == TodoOwner.shared,
            )
            .toList();
      case TodoFilter.shared:
        return entries.where((e) => e.item.owner == TodoOwner.shared).toList();
    }
  }

  TodoState copyWith({
    List<TodoEntry>? entries,
    TodoFilter? filter,
    Object? errorMessage = _noChange,
  }) {
    return TodoState(
      entries: entries ?? this.entries,
      filter: filter ?? this.filter,
      errorMessage: identical(errorMessage, _noChange)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}
