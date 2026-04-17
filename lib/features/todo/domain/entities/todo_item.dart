enum TodoOwner { me, partner, shared }

class TodoItem {
  const TodoItem({
    required this.id,
    required this.title,
    required this.description,
    required this.dueAt,
    required this.owner,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final DateTime? dueAt;
  final TodoOwner owner;
  final DateTime createdAt;
}
