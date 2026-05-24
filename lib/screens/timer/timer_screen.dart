import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../config/colors.dart';
import '../../models/session_model.dart';
import '../../widgets/custom_button.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({Key? key}) : super(key: key);

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  int _selectedDuration = 25;
  String _selectedSubject = '';
  List<String> _subjects = [];
  bool _isRunning = false;
  bool _isPaused = false;
  int _remainingSeconds = 25 * 60;
  Timer? _timer;

  final List<int> _durations = [15, 25, 45, 60];

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadSubjects() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final subjects = <String>{};

    // Get class titles from schedule
    final classesSnapshot = await FirebaseFirestore.instance
        .collection('classes')
        .where('userId', isEqualTo: userId)
        .get();

    for (var doc in classesSnapshot.docs) {
      final title = doc.data()['title'] as String?;
      if (title != null && title.isNotEmpty) {
        subjects.add(title);
      }
    }

    // Get subject names from tasks
    final tasksSnapshot = await FirebaseFirestore.instance
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .get();

    for (var doc in tasksSnapshot.docs) {
      final subject = doc.data()['subject'] as String?;
      if (subject != null && subject.isNotEmpty) {
        subjects.add(subject);
      }
    }

    // Convert set to sorted list
    final sortedSubjects = subjects.toList()..sort();

    // Add "Other" as fallback
    if (!sortedSubjects.contains('Other')) {
      sortedSubjects.add('Other');
    }

    setState(() {
      _subjects = sortedSubjects;
      if (_subjects.isNotEmpty) {
        _selectedSubject = _subjects.first;
      }
    });
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
      _remainingSeconds = _selectedDuration * 60;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _completeTimer();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isPaused = !_isPaused);

    if (!_isPaused) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          _completeTimer();
        }
      });
    }
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _remainingSeconds = _selectedDuration * 60;
    });
  }

  Future<void> _completeTimer() async {
    _timer?.cancel();

    final userId = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance.collection('study_sessions').add({
      'userId': userId,
      'subject': _selectedSubject,
      'duration': _selectedDuration,
      'date': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    setState(() {
      _isRunning = false;
      _isPaused = false;
      _remainingSeconds = _selectedDuration * 60;
    });

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Great Job!'),
        content: Text('You completed a $_selectedDuration minute study session!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Timer'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            Container(
              width: 200,
              height: 200,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.timerPrimary, AppColors.timerAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).scaffoldBackgroundColor,
                ),
                child: Center(
                  child: Text(
                    _formatTime(_remainingSeconds),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppColors.timerPrimary,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            if (!_isRunning)
              CustomButton(
                text: 'START',
                onPressed: _subjects.isEmpty ? () {} : _startTimer,
                color: AppColors.timerPrimary,
              )
            else ...[
              CustomButton(
                text: _isPaused ? 'RESUME' : 'PAUSE',
                onPressed: _pauseTimer,
                color: AppColors.warning,
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'STOP',
                onPressed: _stopTimer,
                color: AppColors.error,
                isOutlined: true,
              ),
            ],

            const SizedBox(height: 40),

            if (!_isRunning) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Duration:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: _durations.map((duration) {
                  final isSelected = _selectedDuration == duration;
                  return ChoiceChip(
                    label: Text('$duration mins'),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedDuration = duration;
                          _remainingSeconds = duration * 60;
                        });
                      }
                    },
                    selectedColor: AppColors.timerPrimary,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : null),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Select Subject:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ),
              const SizedBox(height: 12),

              if (_subjects.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Add classes or tasks first to see subjects here',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  value: _selectedSubject,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.book),
                  ),
                  items: _subjects.map((subject) {
                    return DropdownMenuItem(
                      value: subject,
                      child: Text(subject),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedSubject = value);
                    }
                  },
                ),
            ],

            if (_isRunning) ...[
              Text(
                'Subject: $_selectedSubject',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ],

            const SizedBox(height: 40),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Recent Sessions:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 16),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('study_sessions')
                  .where('userId', isEqualTo: userId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }

                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppColors.tintColors[2].withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text('No study sessions yet'),
                    ),
                  );
                }

                // Sort sessions by date in code and take first 5
                final sessions = snapshot.data!.docs.map((doc) {
                  return SessionModel.fromMap(
                      doc.id, doc.data() as Map<String, dynamic>);
                }).toList();

                sessions.sort((a, b) => b.date.compareTo(a.date));
                final displaySessions = sessions.take(5).toList();

                return Column(
                  children: displaySessions.map((session) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.tintColors[2].withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            color: AppColors.tintColors[2],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${session.subject} - ${session.getFormattedDuration()}',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('MMM d, h:mm a').format(session.date),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}