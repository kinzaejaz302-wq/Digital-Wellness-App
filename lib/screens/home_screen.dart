
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../database/database_helper.dart';
import '../views/auth/auth_gate.dart';

import '../views/assignments_screen.dart';
import '../views/announcements_screen.dart';
import '../views/schedules_screen.dart';

import 'content_blocker_screen.dart';
import 'focus_mode_screen.dart';
import 'analytics_screen.dart';
import 'streaks_rewards_screen.dart';
import 'sleep_manager_screen.dart';
import 'pin_strict_mode_screen.dart';
import 'profile_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> savedGoals = [];

  bool isLoadingGoals = true;

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  Future<void> loadGoals() async {
    try {
      final goals = await DatabaseHelper.instance.getGoals();

      if (!mounted) return;

      setState(() {
        savedGoals = goals;
        isLoadingGoals = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingGoals = false;
      });
    }
  }

  // Logout Function
  Future<void> logoutUser() async {
    bool? confirmLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to logout?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmLogout != true || !mounted) return;

    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const AuthGate(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to logout. Please try again.',
          ),
        ),
      );
    }
  }

  // Open Different Screens
  void openScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => screen,
      ),
    );
  }

  // Quick Access Card
  Widget quickAccessCard(
      BuildContext context,
      IconData icon,
      String title,
      String description,
      Widget screen,
      ) {
    return InkWell(
      onTap: () {
        openScreen(context, screen);
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Colors.purple.shade100,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: Colors.purple.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.deepPurple,
                size: 28,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 17,
              color: Colors.deepPurple,
            ),
          ],
        ),
      ),
    );
  }

  // My Goals Section
  Widget myGoalsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.purple.shade100,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Goals',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 12),

          if (isLoadingGoals)
            const Center(
              child: CircularProgressIndicator(
                color: Colors.deepPurple,
              ),
            )
          else if (savedGoals.isEmpty)
            const Text(
              'No goals selected yet.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            )
          else
            ...savedGoals.map((goal) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.deepPurple,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        goal,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,

      appBar: AppBar(
        title: const Text(
          'Digital Wellness',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications'),
                ),
              );
            },
            icon: const Icon(Icons.notifications),
          ),

          // Logout Button
          IconButton(
            onPressed: logoutUser,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 8),

            const Text(
              'Take control of your digital life.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),

            myGoalsSection(),

            const SizedBox(height: 25),

            // Today's Screen Time
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Today\'s Screen Time',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),

                  const Text(
                    '3h 25m',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    'Your daily usage summary',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.purple.shade100,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Daily Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: overviewCard(
                    Icons.center_focus_strong,
                    'Focus Time',
                    '2h 15m',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: overviewCard(
                    Icons.nightlight_round,
                    'Sleep Goal',
                    '8 Hours',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              'Quick Access',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            quickAccessCard(
              context,
              Icons.block,
              'Content Blocker',
              'Manage distracting apps',
              const ContentBlockerScreen(),
            ),

            const SizedBox(height: 12),

            quickAccessCard(
              context,
              Icons.timer,
              'Focus Mode',
              'Start your focus session',
              const FocusModeScreen(),
            ),

            const SizedBox(height: 12),

            quickAccessCard(
              context,
              Icons.bar_chart,
              'Analytics',
              'View your usage summary',
              const AnalyticsScreen(),
            ),

            const SizedBox(height: 12),

            quickAccessCard(
              context,
              Icons.emoji_events,
              'Streaks & Rewards',
              'Track your achievements',
              const StreaksRewardsScreen(),
            ),

            const SizedBox(height: 12),

            quickAccessCard(
              context,
              Icons.bedtime,
              'Sleep Manager',
              'Manage your sleep routine',
              const SleepManagerScreen(),
            ),

            const SizedBox(height: 12),

            quickAccessCard(
              context,
              Icons.lock,
              'PIN & Strict Mode',
              'Manage your privacy settings',
              const PinStrictModeScreen(),
            ),

            const SizedBox(height: 12),

            quickAccessCard(
              context,
              Icons.person,
              'Profile Settings',
              'Manage your profile',
              const ProfileSettingsScreen(),
            ),

            // New Assignment 04 Screens

            const SizedBox(height: 12),

            quickAccessCard(
              context,
              Icons.assignment,
              'Assignments',
              'Manage your tasks and deadlines',
              AssignmentsScreen(),
            ),

            const SizedBox(height: 12),

            quickAccessCard(
              context,
              Icons.announcement,
              'Announcements',
              'View latest updates',
              AnnouncementsScreen(),
            ),

            const SizedBox(height: 12),

            quickAccessCard(
              context,
              Icons.calendar_month,
              'Schedules',
              'Manage your schedules',
              SchedulesScreen(),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Overview Card
  Widget overviewCard(
      IconData icon,
      String title,
      String value,
      ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.purple.shade100,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 30,
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 10),

          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 5),

          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
        ],
      ),
    );
  }
}
