import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/ui/couple_ui.dart';
import '../../domain/entities/todo_entry.dart';
import '../../domain/entities/todo_item.dart';
import '../state/todo_state.dart';

class TodoPage extends ConsumerStatefulWidget {
  const TodoPage({super.key});

  @override
  ConsumerState<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends ConsumerState<TodoPage> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(todoControllerProvider);
    final controller = ref.read(todoControllerProvider.notifier);

    return Scaffold(
      backgroundColor: CoupleUi.pageBackground,
      appBar: AppBar(
        title: const Text('Todo Together'),
        backgroundColor: CoupleUi.surface,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateSheet(context),
        backgroundColor: CoupleUi.primary,
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('New todo'),
      ),
      body: SafeArea(
        child: DecoratedBox(
          decoration: CoupleUi.pageBackgroundDecoration(),
          child: Padding(
            padding: const EdgeInsets.all(CoupleUi.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: CoupleUi.sectionCardDecoration(),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TodoFilter.values.map((item) {
                      return ChoiceChip(
                        label: Text(_filterLabel(item)),
                        selected: state.filter == item,
                        onSelected: (_) => controller.setFilter(item),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: CoupleUi.sectionSpacing),
                _TodoSummaryCard(entries: state.filteredEntries),
                if (state.errorMessage != null && state.errorMessage!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    state.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: CoupleUi.sectionSpacing),
                Expanded(
                  child: state.filteredEntries.isEmpty
                      ? Container(
                          decoration: CoupleUi.sectionCardDecoration(),
                          child: const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'No todos in this filter yet. Tap "New todo" to add one.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: CoupleUi.textSecondary),
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: state.filteredEntries.length,
                          itemBuilder: (context, index) {
                            final entry = state.filteredEntries[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _TodoTile(
                                entry: entry,
                                ownerBadge: _ownerBadge(entry.item.owner),
                                ownerColor: _ownerColor(entry.item.owner),
                                onMyDoneChanged: (value) {
                                  controller.toggleMyDone(entry.item.id, value);
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openCreateSheet(BuildContext context) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime? dueAt;
    TodoOwner owner = TodoOwner.shared;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CoupleUi.surface,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> pickDueDateTime() async {
              final now = DateTime.now();
              final initialDate = dueAt ?? now;
              final pickedDate = await showDatePicker(
                context: context,
                initialDate: initialDate,
                firstDate: now.subtract(const Duration(days: 30)),
                lastDate: now.add(const Duration(days: 365)),
              );
              if (pickedDate == null || !context.mounted) {
                return;
              }

              final pickedTime = await showTimePicker(
                context: context,
                initialTime: dueAt == null
                    ? const TimeOfDay(hour: 21, minute: 0)
                    : TimeOfDay.fromDateTime(dueAt!),
              );
              if (!context.mounted) {
                return;
              }
              final time = pickedTime ?? const TimeOfDay(hour: 21, minute: 0);
              setSheetState(() {
                dueAt = DateTime(
                  pickedDate.year,
                  pickedDate.month,
                  pickedDate.day,
                  time.hour,
                  time.minute,
                );
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Create todo',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: CoupleUi.inputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descriptionController,
                    maxLines: 2,
                    decoration: CoupleUi.inputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TodoOwner>(
                    initialValue: owner,
                    decoration: CoupleUi.inputDecoration(labelText: 'Owner'),
                    items: TodoOwner.values
                        .map(
                          (item) => DropdownMenuItem<TodoOwner>(
                            value: item,
                            child: Text(_ownerLabel(item)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setSheetState(() {
                        owner = value;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: pickDueDateTime,
                    icon: const Icon(Icons.schedule),
                    label: Text(
                      dueAt == null
                          ? 'Pick due time'
                          : '${_dateTimeText(dueAt!)} · reminder 30 min before',
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      final ok = await ref.read(todoControllerProvider.notifier).create(
                            title: titleController.text,
                            description: descriptionController.text,
                            dueAt: dueAt,
                            owner: owner,
                          );
                      if (!ok || !mounted) {
                        return;
                      }
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    style: CoupleUi.primaryButtonStyle(),
                    child: const Text('Save todo'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
  }

  static String _filterLabel(TodoFilter filter) {
    switch (filter) {
      case TodoFilter.mine:
        return 'Mine';
      case TodoFilter.partner:
        return 'Partner';
      case TodoFilter.shared:
        return 'Shared';
    }
  }

  static String _ownerLabel(TodoOwner owner) {
    switch (owner) {
      case TodoOwner.me:
        return 'Mine';
      case TodoOwner.partner:
        return 'Partner';
      case TodoOwner.shared:
        return 'Shared';
    }
  }

  static String _ownerBadge(TodoOwner owner) {
    switch (owner) {
      case TodoOwner.me:
        return 'Me';
      case TodoOwner.partner:
        return 'TA';
      case TodoOwner.shared:
        return 'Both';
    }
  }

  static Color _ownerColor(TodoOwner owner) {
    switch (owner) {
      case TodoOwner.me:
        return const Color(0xFFE17A97);
      case TodoOwner.partner:
        return const Color(0xFF86A6E8);
      case TodoOwner.shared:
        return const Color(0xFFA46DDA);
    }
  }

  static String _dateTimeText(DateTime dateTime) {
    final y = dateTime.year.toString().padLeft(4, '0');
    final m = dateTime.month.toString().padLeft(2, '0');
    final d = dateTime.day.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hour:$minute';
  }
}

class _TodoSummaryCard extends StatelessWidget {
  const _TodoSummaryCard({required this.entries});

  final List<TodoEntry> entries;

  @override
  Widget build(BuildContext context) {
    final total = entries.length;
    final completed = entries.where((entry) => entry.progress.meDone).length;
    final dueSoon = entries.where((entry) {
      final dueAt = entry.item.dueAt;
      if (dueAt == null || entry.progress.meDone) {
        return false;
      }
      final now = DateTime.now();
      return dueAt.isAfter(now) && dueAt.difference(now) <= const Duration(hours: 12);
    }).length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: CoupleUi.sectionCardDecoration(),
      child: Row(
        children: <Widget>[
          Expanded(child: _MetricChip(label: 'Visible', value: '$total')),
          const SizedBox(width: 8),
          Expanded(child: _MetricChip(label: 'My done', value: '$completed')),
          const SizedBox(width: 8),
          Expanded(child: _MetricChip(label: 'Due soon', value: '$dueSoon')),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: CoupleUi.nestedCardDecoration(),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: CoupleUi.textTertiary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({
    required this.entry,
    required this.ownerBadge,
    required this.ownerColor,
    required this.onMyDoneChanged,
  });

  final TodoEntry entry;
  final String ownerBadge;
  final Color ownerColor;
  final ValueChanged<bool> onMyDoneChanged;

  bool get _mineEditable {
    return entry.item.owner == TodoOwner.me || entry.item.owner == TodoOwner.shared;
  }

  _DueMeta _dueMeta(DateTime? dueAt) {
    if (dueAt == null) {
      return const _DueMeta(
        text: 'No deadline',
        color: Color(0xFF8791A8),
      );
    }

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final tomorrowStart = todayStart.add(const Duration(days: 1));
    final afterTomorrowStart = todayStart.add(const Duration(days: 2));
    final hour = dueAt.hour.toString().padLeft(2, '0');
    final minute = dueAt.minute.toString().padLeft(2, '0');

    String datePrefix;
    if (dueAt.isAfter(todayStart) && dueAt.isBefore(tomorrowStart)) {
      datePrefix = 'Today';
    } else if (dueAt.isAfter(tomorrowStart) && dueAt.isBefore(afterTomorrowStart)) {
      datePrefix = 'Tomorrow';
    } else {
      final month = dueAt.month.toString().padLeft(2, '0');
      final day = dueAt.day.toString().padLeft(2, '0');
      datePrefix = '$month-$day';
    }

    final dueText = '$datePrefix $hour:$minute';
    if (dueAt.isBefore(now)) {
      return _DueMeta(
        text: '$dueText · overdue',
        color: const Color(0xFFC16474),
      );
    }
    if (dueAt.difference(now) <= const Duration(hours: 6)) {
      return _DueMeta(
        text: '$dueText · due soon',
        color: const Color(0xFFCD8A53),
      );
    }
    return _DueMeta(
      text: '$dueText · reminder 30 min before',
      color: const Color(0xFF6F7FA5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dueMeta = _dueMeta(entry.item.dueAt);
    return Container(
      decoration: CoupleUi.sectionCardDecoration(
        borderColor: ownerColor.withValues(alpha: 0.22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: ownerColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    ownerBadge,
                    style: TextStyle(
                      color: ownerColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.item.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            if (entry.item.description.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                entry.item.description,
                style: const TextStyle(color: Colors.black87),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              dueMeta.text,
              style: TextStyle(
                color: dueMeta.color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Checkbox(
                      value: entry.progress.meDone,
                      onChanged:
                          _mineEditable ? (value) => onMyDoneChanged(value ?? false) : null,
                    ),
                    Text(_mineEditable ? 'Me (editable)' : 'Me (read-only)'),
                  ],
                ),
                const SizedBox(width: 8),
                Row(
                  children: <Widget>[
                    Checkbox(
                      value: entry.progress.partnerDone,
                      onChanged: null,
                    ),
                    const Text('TA (read-only)'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DueMeta {
  const _DueMeta({required this.text, required this.color});

  final String text;
  final Color color;
}
