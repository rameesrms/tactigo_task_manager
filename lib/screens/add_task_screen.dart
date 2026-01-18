import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../models/user_profile.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../providers/user_provider.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _userSearchController = TextEditingController();

  DateTime? _dueAt;
  UserProfile? _selectedUser;
  String _searchQuery = '';

  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final dateText =
        _dueAt == null ? 'Select date & time' : DateFormat('dd MMM, hh:mm a').format(_dueAt!);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Task')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth > 800 ? 600.0 : double.infinity;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(labelText: 'Title'),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Enter title' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descriptionController,
                        decoration:
                            const InputDecoration(labelText: 'Description'),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        title: Text(dateText),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: _pickDateTime,
                      ),
                      const Divider(height: 24),
                      Text(
                        'Tag user (single)',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _userSearchController,
                        decoration: const InputDecoration(
                          labelText: 'Search by username',
                          suffixIcon: Icon(Icons.search),
                        ),
                        onChanged: (v) {
                          setState(() {
                            _searchQuery = v;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      _buildUserSearchResults(),
                      const SizedBox(height: 16),
                      if (_selectedUser != null)
                        Chip(
                          label: Text('@${_selectedUser!.username}'),
                          onDeleted: () {
                            setState(() => _selectedUser = null);
                          },
                        ),
                      const SizedBox(height: 24),
                      _saving
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              onPressed: _saveTask,
                              child: const Text('Save Task'),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserSearchResults() {
    if (_searchQuery.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final stream =
        context.read<UserProvider>().searchUsers(_searchQuery.trim());

    return SizedBox(
      height: 150,
      child: StreamBuilder<List<UserProfile>>(
        stream: stream,
        builder: (context, snapshot) {
          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(child: Text('No users found'));
          }
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (_, i) {
              final u = users[i];
              final selected = _selectedUser?.uid == u.uid;
              return ListTile(
                title: Text('@${u.username}'),
                subtitle: Text(u.email),
                trailing: selected
                    ? const Icon(Icons.check_circle)
                    : const Icon(Icons.circle_outlined),
                onTap: () {
                  setState(() {
                    _selectedUser = u;
                  });
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _dueAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dueAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date & time')),
      );
      return;
    }
    if (_selectedUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please tag a user')),
      );
      return;
    }

    setState(() => _saving = true);

    final auth = context.read<AuthProvider>();
    final tasks = context.read<TaskProvider>();

    final creatorUid = auth.user!.uid;
    final creatorName = auth.username ?? 'Unknown';

    final assigned = AssignedUser(
      uid: _selectedUser!.uid,
      username: _selectedUser!.username,
    );

    final task = Task(
      id: '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueAt: _dueAt!,
      isCompleted: false,
      createdBy: creatorUid,
      createdByName: creatorName,
      assignedToUids: [creatorUid, _selectedUser!.uid],
      assignedTo: [
        assigned,
        AssignedUser(uid: creatorUid, username: creatorName),
      ],
    );

    try {
      await tasks.addTask(task);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
