import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'storage_service.dart';

class StorageLabPage extends StatefulWidget {
  const StorageLabPage({super.key});

  @override
  State<StorageLabPage> createState() => _StorageLabPageState();
}

class _StorageLabPageState extends State<StorageLabPage> {
  final _nameController = TextEditingController();
  final _taskController = TextEditingController();
  final _noteController = TextEditingController();

  int _ramCounter = 0;
  late Future<String?> _savedName;
  late Future<Box<dynamic>> _notesBox;
  late Future<List<StoredTask>> _tasks;

  bool get _supportsSqlite =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    _savedName = _loadSavedName();
    _notesBox = HiveNoteStore.openBox();
    _tasks = _loadTasks();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _taskController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<String?> _loadSavedName() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString('storage_lab_name');
  }

  Future<List<StoredTask>> _loadTasks() {
    if (!_supportsSqlite) return Future.value(const <StoredTask>[]);
    return TaskDatabase.instance.fetchTasks();
  }

  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Storage operation failed: $error')));
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('storage_lab_name', name);
      if (!mounted) return;
      setState(() {
        _savedName = Future.value(name);
      });
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _addTask() async {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;
    try {
      await TaskDatabase.instance.addTask(title);
      if (!mounted) return;
      _taskController.clear();
      setState(() {
        _tasks = _loadTasks();
      });
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _deleteTask(int id) async {
    try {
      await TaskDatabase.instance.deleteTask(id);
      if (!mounted) return;
      setState(() {
        _tasks = _loadTasks();
      });
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _addHiveNote(Box<dynamic> box) async {
    final note = _noteController.text.trim();
    if (note.isEmpty) return;
    try {
      await box.add({
        'text': note,
        'savedAt': DateTime.now().toIso8601String(),
      });
      if (mounted) _noteController.clear();
    } catch (error) {
      _showError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          'Local storage lab',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: const Color(0xFF183D32),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Try each storage type and compare what persists.',
          style: TextStyle(color: Color(0xFF718078)),
        ),
        const SizedBox(height: 14),
        _buildMemoryCard(),
        const SizedBox(height: 10),
        _buildPreferencesCard(),
        const SizedBox(height: 10),
        _buildSqliteCard(),
        const SizedBox(height: 10),
        _buildHiveCard(),
      ],
    );
  }

  Widget _buildMemoryCard() {
    return Card(
      key: const ValueKey('memory-storage-card'),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _StorageHeading(
              icon: Icons.memory_outlined,
              title: '1. In-memory (RAM)',
              detail: 'Temporary only; resets when the app restarts.',
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: Text('Counter: $_ramCounter')),
                FilledButton(
                  key: const ValueKey('increment-memory'),
                  onPressed: () => setState(() => _ramCounter++),
                  child: const Text('Increment'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesCard() {
    return Card(
      key: const ValueKey('preferences-storage-card'),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _StorageHeading(
              icon: Icons.tune,
              title: '2. SharedPreferences',
              detail: 'Small key-value settings saved on this device.',
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('preference-name-input'),
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name to save',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                key: const ValueKey('save-preference'),
                onPressed: _saveName,
                child: const Text('Save preference'),
              ),
            ),
            FutureBuilder<String?>(
              future: _savedName,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Could not read preference: ${snapshot.error}');
                }
                final name = snapshot.data;
                return Text(
                  name == null ? 'Saved value: none' : 'Saved value: $name',
                  key: const ValueKey('preference-value'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSqliteCard() {
    if (!_supportsSqlite) {
      return const Card(
        key: ValueKey('sqlite-storage-card'),
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: _StorageHeading(
            icon: Icons.storage_outlined,
            title: '3. SQLite (sqflite)',
            detail: 'This demo requires an Android or iOS device.',
          ),
        ),
      );
    }

    return Card(
      key: const ValueKey('sqlite-storage-card'),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _StorageHeading(
              icon: Icons.storage_outlined,
              title: '3. SQLite (sqflite)',
              detail: 'Structured tasks stored in a local SQL database.',
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('sqlite-task-input'),
                    controller: _taskController,
                    decoration: const InputDecoration(
                      labelText: 'Task title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  key: const ValueKey('save-sqlite-task'),
                  onPressed: _addTask,
                  tooltip: 'Save task',
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<StoredTask>>(
              future: _tasks,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _storageError(
                    snapshot.error!,
                    () => setState(() {
                      _tasks = _loadTasks();
                    }),
                  );
                }
                if (!snapshot.hasData) {
                  return const LinearProgressIndicator();
                }
                final tasks = snapshot.data!;
                if (tasks.isEmpty) return const Text('No saved tasks yet.');
                return Column(
                  children: tasks
                      .map(
                        (task) => ListTile(
                          key: ValueKey('sqlite-task-${task.id}'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(task.title),
                          trailing: IconButton(
                            tooltip: 'Delete ${task.title}',
                            onPressed: () => _deleteTask(task.id),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHiveCard() {
    return Card(
      key: const ValueKey('hive-storage-card'),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _StorageHeading(
              icon: Icons.inventory_2_outlined,
              title: '4. Hive',
              detail: 'A local NoSQL box with reactive note updates.',
            ),
            const SizedBox(height: 10),
            FutureBuilder<Box<dynamic>>(
              future: _notesBox,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _storageError(
                    snapshot.error!,
                    () => setState(() => _notesBox = HiveNoteStore.openBox()),
                  );
                }
                if (!snapshot.hasData) {
                  return const LinearProgressIndicator();
                }

                final box = snapshot.data!;
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const ValueKey('hive-note-input'),
                            controller: _noteController,
                            decoration: const InputDecoration(
                              labelText: 'Note to save',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          key: const ValueKey('save-hive-note'),
                          onPressed: () => _addHiveNote(box),
                          tooltip: 'Save note',
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ValueListenableBuilder<Box<dynamic>>(
                      valueListenable: box.listenable(),
                      builder: (context, activeBox, _) {
                        if (activeBox.isEmpty) {
                          return const ListTile(
                            title: Text('No saved notes yet.'),
                          );
                        }
                        return Column(
                          children: List<Widget>.generate(activeBox.length, (
                            index,
                          ) {
                            final note =
                                activeBox.getAt(index) as Map<dynamic, dynamic>;
                            return ListTile(
                              key: ValueKey('hive-note-$index'),
                              contentPadding: EdgeInsets.zero,
                              title: Text(note['text'].toString()),
                              subtitle: Text(note['savedAt'].toString()),
                              trailing: IconButton(
                                tooltip: 'Delete note',
                                onPressed: () => activeBox.deleteAt(index),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _storageError(Object error, VoidCallback onRetry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Storage error: $error'),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ],
    );
  }
}

class _StorageHeading extends StatelessWidget {
  const _StorageHeading({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF245B4A)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(
                detail,
                style: const TextStyle(color: Color(0xFF718078), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
