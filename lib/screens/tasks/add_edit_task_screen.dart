import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../config/colors.dart';
import '../../models/task_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AddEditTaskScreen extends StatefulWidget {
  final TaskModel? task;

  const AddEditTaskScreen({Key? key, this.task}) : super(key: key);

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  String _selectedPriority = 'medium';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _subjectController.text = widget.task!.subject;
      _notesController.text = widget.task!.notes;
      _dueDate = widget.task!.dueDate;
      _selectedPriority = widget.task!.priority;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() => _dueDate = pickedDate);
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_dueDate.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('End time must be after start time'),
          backgroundColor: AppColors.error,
        ),
      );
    }
    setState(() => _isLoading = true);

    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final data = {
        'userId': userId,
        'title': _titleController.text.trim(),
        'subject': _subjectController.text.trim(),
        'dueDate': Timestamp.fromDate(_dueDate),
        'priority': _selectedPriority,
        'completed': widget.task?.completed ?? false,
        'notes': _notesController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      };

      if (widget.task == null) {
        await FirebaseFirestore.instance.collection('tasks').add(data);
      } else {
        await FirebaseFirestore.instance
            .collection('tasks')
            .doc(widget.task!.id)
            .update(data);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _delete() async {
    if (widget.task == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('tasks')
          .doc(widget.task!.id)
          .delete();

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'Add Task'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'SAVE',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                controller: _titleController,
                hintText: 'Task Title',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter task title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: _subjectController,
                hintText: 'Subject',
                prefixIcon: Icons.book,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter subject';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              const Text('Due Date:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 12),
              CustomTextField(
                controller: TextEditingController(
                  text: DateFormat('MMM d, yyyy').format(_dueDate),
                ),
                hintText: 'Due Date',
                readOnly: true,
                onTap: _pickDate,
                suffixIcon: const Icon(Icons.calendar_today),
              ),

              const SizedBox(height: 20),

              const Text('Priority:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  _buildPriorityChip('High', 'high'),
                  _buildPriorityChip('Medium', 'medium'),
                  _buildPriorityChip('Low', 'low'),
                ],
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: _notesController,
                hintText: 'Notes (optional)',
                maxLines: 4,
              ),

              const SizedBox(height: 32),

              if (isEditing)
                CustomButton(
                  text: 'DELETE TASK',
                  onPressed: _delete,
                  isLoading: _isLoading,
                  color: AppColors.error,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityChip(String label, String value) {
    final isSelected = _selectedPriority == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedPriority = value);
        }
      },
    );
  }
}