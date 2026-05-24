import 'package:cloud_firestore/cloud_firestore.dart';

class SessionModel {
  String id;
  String subject = '';
  int duration = 0;
  DateTime date = DateTime.now();

  SessionModel(this.id, this.subject, this.duration, this.date);

  SessionModel.fromMap(this.id, Map<String, dynamic> data) {
    subject = data['subject'];
    duration = data['duration'];
    date = (data['date'] as Timestamp).toDate();
  }

  String getFormattedDuration() {
    if (duration >= 60) {
      int hours = duration ~/ 60;
      int mins = duration % 60;
      if (mins > 0) return '${hours}h ${mins}m';
      return '${hours}h';
    }
    return '${duration}m';
  }
}
