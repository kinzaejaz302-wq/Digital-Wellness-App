
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class StreaksRewardsScreen extends StatefulWidget {
  const StreaksRewardsScreen({super.key});

  @override
  State<StreaksRewardsScreen> createState() =>
      _StreaksRewardsScreenState();
}

class _StreaksRewardsScreenState
    extends State<StreaksRewardsScreen> {

  late Future<Map<String, dynamic>> progressFuture;

  @override
  void initState() {
    super.initState();
    progressFuture = loadProgress();
  }

  Future<Map<String, dynamic>> loadProgress() async {
    final db = DatabaseHelper.instance;

    final totalSessions = await db.getTotalFocusSessions();
    final totalSeconds = await db.getTotalFocusSeconds();
    final currentStreak = await db.getCurrentFocusStreak();
    final longestStreak = await db.getLongestFocusStreak();
    final todaySessions = await db.getTodayFocusSessionCount();
    final sleepRoutine = await db.isSleepRoutineSet();
    final weeklyData =
    await db.getDailyFocusSecondsForLastSevenDays();

    return {
      'totalSessions': totalSessions,
      'totalSeconds': totalSeconds,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'todaySessions': todaySessions,
      'sleepRoutine': sleepRoutine,
      'weeklyData': weeklyData,
    };
  }

  String formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }

    return '${minutes}m';
  }

  String dateKey(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String getStreakTitle(int streak) {
    if (streak == 0) {
      return 'Start Your Streak!';
    }

    if (streak == 1) {
      return '1 Day Streak!';
    }

    return '$streak Day Streak!';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Streaks & Rewards'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.deepPurple,
        elevation: 0,
      ),

      body: FutureBuilder<Map<String, dynamic>>(
        future: progressFuture,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.deepPurple,
              ),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load progress.'),
            );
          }

          final data = snapshot.data!;

          final int totalSessions = data['totalSessions'];
          final int totalSeconds = data['totalSeconds'];
          final int currentStreak = data['currentStreak'];
          final int longestStreak = data['longestStreak'];
          final int todaySessions = data['todaySessions'];
          final bool sleepRoutine = data['sleepRoutine'];

          final Map<String, int> weeklyData =
          data['weeklyData'];

          final int points = totalSessions * 10;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                // CURRENT STREAK CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),

                  decoration: BoxDecoration(
                    color: Colors.purple.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Column(
                    children: [

                      const Icon(
                        Icons.local_fire_department,
                        size: 65,
                        color: Colors.deepPurple,
                      ),

                      const SizedBox(height: 12),

                      Text(
                        getStreakTitle(currentStreak),

                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        currentStreak == 0
                            ? 'Complete a focus session to start your streak.'
                            : 'Keep building healthy digital habits every day.',

                        textAlign: TextAlign.center,

                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.deepPurple,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // LAST 7 DAYS
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceEvenly,

                        children: List.generate(7, (index) {
                          final date = DateTime.now().subtract(
                            Duration(days: 6 - index),
                          );

                          final completed =
                              (weeklyData[dateKey(date)] ?? 0) > 0;

                          const days = [
                            'M', 'T', 'W', 'T', 'F', 'S', 'S'
                          ];

                          return dayItem(
                            days[date.weekday - 1],
                            completed,
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // FOCUS STATISTICS
                const Text(
                  'Your Progress',

                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [

                    Expanded(
                      child: progressCard(
                        Icons.timer,
                        'Total Focus',
                        formatTime(totalSeconds),
                        Colors.blue.shade100,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: progressCard(
                        Icons.check_circle,
                        'Sessions',
                        '$totalSessions',
                        Colors.green.shade100,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [

                    Expanded(
                      child: progressCard(
                        Icons.local_fire_department,
                        'Longest Streak',
                        '$longestStreak Days',
                        Colors.orange.shade100,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: progressCard(
                        Icons.today,
                        "Today's Sessions",
                        '$todaySessions',
                        Colors.purple.shade100,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // ACHIEVEMENTS
                const Text(
                  'Your Achievements',

                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),

                const SizedBox(height: 15),

                achievementCard(
                  Icons.flag,
                  'First Step',
                  'Complete your first focus session',
                  totalSessions >= 1,
                  Colors.green.shade100,
                ),

                achievementCard(
                  Icons.timer,
                  'Focus Master',
                  'Complete 5 focus sessions',
                  totalSessions >= 5,
                  Colors.blue.shade100,
                ),

                achievementCard(
                  Icons.local_fire_department,
                  '3 Day Streak',
                  'Complete focus sessions for 3 consecutive days',
                  longestStreak >= 3,
                  Colors.orange.shade100,
                ),

                achievementCard(
                  Icons.emoji_events,
                  '7 Day Streak',
                  'Complete focus sessions for 7 consecutive days',
                  longestStreak >= 7,
                  Colors.orange.shade100,
                ),

                achievementCard(
                  Icons.nightlight_round,
                  'Sleep Routine Setup',
                  'Save your bedtime and wakeup schedule',
                  sleepRoutine,
                  Colors.purple.shade100,
                ),

                const SizedBox(height: 25),

                // REWARDS
                const Text(
                  'Your Rewards',

                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(18),
                  ),

                  child: Column(
                    children: [

                      const Icon(
                        Icons.emoji_events,
                        size: 55,
                        color: Colors.deepPurple,
                      ),

                      const SizedBox(height: 12),

                      Text(
                        '$points Points',

                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        '$totalSessions completed sessions × 10 points',

                        textAlign: TextAlign.center,

                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: Colors.purple.shade100,
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: const Row(
                    children: [

                      Icon(
                        Icons.stars,
                        size: 35,
                        color: Colors.deepPurple,
                      ),

                      SizedBox(width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            Text(
                              'Keep Going!',

                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              'Every completed focus session brings you closer to your goals.',

                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.deepPurple,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // DAY ITEM
  Widget dayItem(String day, bool completed) {
    return Column(
      children: [

        Text(
          day,

          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),

        const SizedBox(height: 8),

        CircleAvatar(
          radius: 16,

          backgroundColor: completed
              ? Colors.deepPurple
              : Colors.white,

          child: Icon(
            completed
                ? Icons.check
                : Icons.circle_outlined,

            size: 18,

            color: completed
                ? Colors.white
                : Colors.deepPurple,
          ),
        ),
      ],
    );
  }

  // PROGRESS CARD
  Widget progressCard(
      IconData icon,
      String title,
      String value,
      Color cardColor,
      ) {
    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        children: [

          Icon(
            icon,
            size: 30,
            color: Colors.deepPurple,
          ),

          const SizedBox(height: 8),

          Text(
            value,

            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            title,

            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 12,
              color: Colors.deepPurple,
            ),
          ),
        ],
      ),
    );
  }

  // ACHIEVEMENT CARD
  Widget achievementCard(
      IconData icon,
      String title,
      String description,
      bool completed,
      Color cardColor,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        children: [

          Icon(
            icon,
            size: 32,
            color: Colors.deepPurple,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(
                  title,

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  description,

                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  completed ? 'Completed' : 'In Progress',

                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: completed
                        ? Colors.green
                        : Colors.deepPurple,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            completed
                ? Icons.emoji_events
                : Icons.lock_outline,

            color: Colors.deepPurple,
          ),
        ],
      ),
    );
  }
}
