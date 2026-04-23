import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_manager/domain/entities/task_item.dart';
import 'package:task_manager/domain/repositories/auth_repository.dart';
import 'package:task_manager/domain/repositories/task_repository.dart';
import 'package:task_manager/presentation/providers.dart';
import 'package:task_manager/presentation/routing/app_router.dart';
import 'package:task_manager/presentation/tasks/task_editor_sheet.dart';

class TaskListPage extends ConsumerWidget {
  const TaskListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(taskListStreamProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Task Manager',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'My tasks',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: false,
        titleSpacing: 20,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign out',
            onPressed: () => _signOut(context, ref),
          ),
        ],
      ),
      body: async.when(
        data: (List<TaskItem> list) {
          if (list.isEmpty) {
            return _EmptyTasks(
              onAdd: () => _openEditor(context, ref, null),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (BuildContext c, int i) {
              final t = list[i];
              final first = t.title.isEmpty
                  ? '?'
                  : t.title.characters.first.toUpperCase();
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openEditor(c, ref, t),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 0,
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            Theme.of(c).colorScheme.primaryContainer,
                        foregroundColor:
                            Theme.of(c).colorScheme.onPrimaryContainer,
                        child: Text(
                          first,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      title: Text(
                        t.title,
                        style: Theme.of(c).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: t.description.isEmpty
                          ? null
                          : Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                t.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    Theme.of(c).textTheme.bodySmall?.copyWith(
                                          color: Theme.of(c)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                              ),
                            ),
                      isThreeLine: t.description.isNotEmpty,
                      trailing: IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: Theme.of(c).colorScheme.error,
                        ),
                        onPressed: () => _confirmDelete(c, ref, t),
                        tooltip: 'Delete',
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
        error: (Object e, StackTrace s) {
          return _ErrorState(
            message: e.toString(),
            onRetry: () {
              ref.invalidate(taskListStreamProvider);
            },
          );
        },
        loading: () => const _LoadingState(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context, ref, null),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New task'),
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) {
        return AlertDialog(
          icon: Icon(
            Icons.logout_rounded,
            size: 32,
            color: Theme.of(c).colorScheme.primary,
          ),
          title: const Text('Sign out?'),
          content: const Text('Are you sure you want to sign out?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    if (!context.mounted) {
      return;
    }
    try {
      await ref.read(authRepositoryProvider).signOut();
      ref.read(appAuthStateProvider).markLoggedOut();
      if (context.mounted) {
        context.go(kRouteLogin);
      }
    } on AuthException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.userMessage),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _openEditor(
    BuildContext context,
    WidgetRef ref,
    TaskItem? existing,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext c) {
        return TaskEditorSheet(
          initial: existing,
          onSave: (String title, String desc) async {
            final repo = ref.read(taskRepositoryProvider);
            if (existing == null) {
              await repo.create(title: title, description: desc);
            } else {
              await repo.update(
                id: existing.id,
                title: title,
                description: desc,
              );
            }
            await repo.refreshTaskList();
            if (c.mounted) {
              Navigator.of(c).pop();
            }
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TaskItem t,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) {
        return AlertDialog(
          icon: Icon(
            Icons.delete_forever_outlined,
            size: 32,
            color: Theme.of(c).colorScheme.error,
          ),
          title: const Text('Delete task?'),
          content: Text('Are you sure you want to delete ${t.title} ?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (ok == true && context.mounted) {
      try {
        final repo = ref.read(taskRepositoryProvider);
        await repo.delete(t.id);
        await repo.refreshTaskList();
      } on TaskException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.userMessage),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Icon(
                    Icons.inbox_outlined,
                    size: 48,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'No tasks yet',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Add your first task to get started, or use the New task button below.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.cloud_off_outlined, size: 48),
            const SizedBox(height: 12),
            Text(
              'Could not load tasks',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.6),
          ),
          SizedBox(height: 16),
          Text('Loading your tasks...'),
        ],
      ),
    );
  }
}
