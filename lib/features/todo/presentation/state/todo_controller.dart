import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../feed/domain/entities/feed_event.dart';
import '../../../feed/domain/services/feed_summary_builder.dart';
import '../../../feed/domain/usecases/add_feed_event.dart';
import '../../data/services/todo_reminder_service.dart';
import '../../domain/entities/todo_item.dart';
import '../../domain/usecases/create_todo.dart';
import '../../domain/usecases/get_todos.dart';
import '../../domain/usecases/set_my_todo_done.dart';
import 'todo_state.dart';

class TodoController extends StateNotifier<TodoState> {
  TodoController(
    this._getTodos,
    this._createTodo,
    this._setMyTodoDone,
    this._addFeedEvent,
    this._reminderService,
  ) : super(const TodoState()) {
    load();
  }

  final GetTodos _getTodos;
  final CreateTodo _createTodo;
  final SetMyTodoDone _setMyTodoDone;
  final AddFeedEvent _addFeedEvent;
  final TodoReminderService _reminderService;

  Future<void> load() async {
    try {
      final entries = await _getTodos();
      await _reminderService.syncReminders(entries);
      state = state.copyWith(entries: entries, errorMessage: null);
    } catch (_) {
      state = state.copyWith(errorMessage: 'Failed to load todos');
    }
  }

  void setFilter(TodoFilter filter) {
    state = state.copyWith(filter: filter, errorMessage: null);
  }

  Future<bool> create({
    required String title,
    required String description,
    required DateTime? dueAt,
    required TodoOwner owner,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      state = state.copyWith(errorMessage: 'Please enter a todo title');
      return false;
    }

    try {
      final created = await _createTodo(
        title: trimmedTitle,
        description: description,
        dueAt: dueAt,
        owner: owner,
      );
      await _addFeedEvent(
        eventType: FeedEventType.todoCreated,
        actorSide: FeedActorSide.me,
        targetType: FeedTargetType.todo,
        targetId: created.item.id,
        summaryText: FeedSummaryBuilder.todoCreated(
          title: created.item.title,
          isPartnerTask: created.item.owner == TodoOwner.partner,
        ),
      );
      await load();
      return true;
    } catch (_) {
      state = state.copyWith(errorMessage: 'Failed to create todo');
      return false;
    }
  }

  Future<void> toggleMyDone(String todoId, bool done) async {
    try {
      await _setMyTodoDone(todoId, done);
      if (done) {
        String? title;
        for (final entry in state.entries) {
          if (entry.item.id == todoId) {
            title = entry.item.title;
            break;
          }
        }
        await _addFeedEvent(
          eventType: FeedEventType.todoCompleted,
          actorSide: FeedActorSide.me,
          targetType: FeedTargetType.todo,
          targetId: todoId,
          summaryText: FeedSummaryBuilder.todoCompleted(
            title: title ?? 'Todo item',
          ),
        );
      }
      await load();
    } catch (_) {
      state = state.copyWith(errorMessage: 'Failed to update todo status');
    }
  }
}
