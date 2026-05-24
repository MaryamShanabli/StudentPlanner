import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  String id;
  String title = '';
  String subject = '';
  DateTime dueDate = DateTime.now();
  String priority = 'medium';
  bool completed = false;
  String notes = '';

  TaskModel(
      this.id,
      this.title,
      this.subject,
      this.dueDate,
      this.priority,
      this.completed,
      this.notes,
      );

  TaskModel.fromMap(this.id, Map<String, dynamic> data) {
    title = data['title'];
    subject = data['subject'];
    dueDate = (data['dueDate'] as Timestamp).toDate();
    priority = data['priority'];
    completed = data['completed'];
    notes = data['notes'];
  }

  int getPriorityColorIndex() {
    if (priority == 'high') return 3;
    if (priority == 'medium') return 2;
    return 1;
  }
}
