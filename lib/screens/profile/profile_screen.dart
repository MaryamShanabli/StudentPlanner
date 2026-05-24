import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/colors.dart';
import '../../models/user_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/tinted_card.dart';
import '../auth/login_screen.dart';
import '../../main.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(userId).snapshots(),
        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = userSnapshot.data!.data() as Map<String, dynamic>?;
          final user = UserModel.fromMap(userId, userData ?? {});

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                  ),
                  child: Center(
                    child: Text(
                      user.getInitials(),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  user.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),

                const SizedBox(height: 4),

                Text(
                  user.email,
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),

                const SizedBox(height: 32),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurface
                        : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.dark_mode),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Dark Mode', style: TextStyle(fontSize: 16))),
                      Switch(
                        value: isDark,
                        onChanged: (value) async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('darkMode', value);

                          // Restart app to apply theme
                          if (mounted) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(builder: (context) => const MyApp()),
                                  (route) => false,
                            );
                          }
                        },
                        activeColor: AppColors.primary,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Study Statistics',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                FutureBuilder<QuerySnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('study_sessions')
                      .where('userId', isEqualTo: userId)
                      .get(),
                  builder: (context, snapshot) {
                    int totalMinutes = 0;
                    int weekMinutes = 0;
                    int totalSessions = 0;

                    if (snapshot.hasData) {
                      final now = DateTime.now();
                      final weekAgo = now.subtract(const Duration(days: 7));

                      for (var doc in snapshot.data!.docs) {
                        final data = doc.data() as Map<String, dynamic>;
                        final duration = data['duration'] ?? 0;
                        final dateTimestamp = data['date'] as Timestamp?;

                        if (dateTimestamp != null) {
                          final date = dateTimestamp.toDate();

                          totalMinutes += duration as int;
                          totalSessions++;

                          if (date.isAfter(weekAgo)) {
                            weekMinutes += duration as int;
                          }
                        }
                      }
                    }

                    return Column(
                      children: [
                        TintedCard(
                          icon: Icons.access_time,
                          title: 'Total Study Time',
                          value: _formatMinutes(totalMinutes),
                          colorIndex: 0,
                        ),

                        const SizedBox(height: 12),

                        TintedCard(
                          icon: Icons.trending_up,
                          title: 'This Week',
                          value: _formatMinutes(weekMinutes),
                          colorIndex: 1,
                        ),

                        const SizedBox(height: 12),

                        TintedCard(
                          icon: Icons.school,
                          title: 'Study Sessions',
                          value: '$totalSessions sessions',
                          colorIndex: 4,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 32),

                CustomButton(
                  text: 'LOGOUT',
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Logout'),
                        content: const Text('Are you sure you want to logout?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Logout',
                                style: TextStyle(color: AppColors.error)),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true) {
                      await FirebaseAuth.instance.signOut();
                      if (!mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginScreen()),
                            (route) => false,
                      );
                    }
                  },
                  color: AppColors.error,
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatMinutes(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins > 0) return '${hours}h ${mins}m';
    return '${hours}h';
  }
}