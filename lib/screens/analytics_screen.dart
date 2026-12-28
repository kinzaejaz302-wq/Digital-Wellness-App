
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool isLoading = true;

  int todayFocusSeconds = 0;

  Map<String, int> weeklyFocusData = {};

  String sleepSchedule = 'Not set';

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  // LOAD ANALYTICS DATA

  Future<void> loadAnalytics() async {
    try {
      final todaySeconds =
      await DatabaseHelper.instance.getTodayFocusSeconds();

      final weeklyData =
      await DatabaseHelper.instance
          .getDailyFocusSecondsForLastSevenDays();

      final sleepSettings =
      await DatabaseHelper.instance.getSleepSettings();

      if (!mounted) return;

      String bedtime = sleepSettings['sleepBedtime'] ?? '';
      String wakeup = sleepSettings['sleepWakeupTime'] ?? '';

      String savedSchedule = 'Not set';

      if (bedtime.isNotEmpty && wakeup.isNotEmpty) {
        savedSchedule = '$bedtime - $wakeup';
      }

      setState(() {
        todayFocusSeconds = todaySeconds;
        weeklyFocusData = weeklyData;
        sleepSchedule = savedSchedule;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load analytics data'),
        ),
      );
    }
  }

  // FORMAT FOCUS TIME

  String formatDuration(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }

    if (minutes > 0) {
      return '${minutes}m';
    }

    return '0m';
  }

  // GET DATE KEY

  String getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // BUILD WEEKLY FOCUS CHART

  Widget buildWeeklyChart() {
    List<Map<String, dynamic>> days = [];

    final today = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final date = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: i));

      final dateKey = getDateKey(date);

      final seconds = weeklyFocusData[dateKey] ?? 0;

      days.add({
        'day': [
          'Mon',
          'Tue',
          'Wed',
          'Thu',
          'Fri',
          'Sat',
          'Sun',
        ][date.weekday - 1],
        'seconds': seconds,
      });
    }

    int maximumSeconds = 0;

    for (var day in days) {
      if (day['seconds'] > maximumSeconds) {
        maximumSeconds = day['seconds'];
      }
    }

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          for (var day in days)
            weeklyBar(
              day['day'],
              day['seconds'],
              maximumSeconds,
            ),
        ],
      ),
    );
  }

  // WEEKLY BAR

  Widget weeklyBar(
      String day,
      int seconds,
      int maximumSeconds,
      ) {
    double progress = maximumSeconds == 0
        ? 0
        : seconds / maximumSeconds;

    return Padding(
      padding: const EdgeInsets.only(bottom: 17),

      child: Row(
        children: [
          SizedBox(
            width: 40,

            child: Text(
              day,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),

              child: LinearProgressIndicator(
                value: progress,
                minHeight: 13,
                backgroundColor: Colors.white,
                color: Colors.deepPurple,
              ),
            ),
          ),

          const SizedBox(width: 12),

          SizedBox(
            width: 55,

            child: Text(
              formatDuration(seconds),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.deepPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Analytics'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.deepPurple,
        elevation: 0,
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: Colors.deepPurple,
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Digital Activity',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Track your daily digital habits and progress.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 25),

            // TODAY'S FOCUS TIME

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.purple.shade100,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Completed Focus Time Today',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    formatDuration(todayFocusSeconds),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Based on completed focus sessions',
                    style: TextStyle(
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Weekly Focus Time',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Your recorded focus time for the last 7 days.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 20),

            buildWeeklyChart(),

            const SizedBox(height: 25),

            const Text(
              'Activity Summary',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            activityCard(
              Icons.timer,
              'Focus Time',
              formatDuration(todayFocusSeconds),
              Colors.blue.shade100,
            ),

            activityCard(
              Icons.nightlight_round,
              'Sleep Schedule',
              sleepSchedule,
              Colors.purple.shade100,
            ),

            activityCard(
              Icons.phone_android,
              'Screen Time',
              'Not Tracked',
              Colors.orange.shade100,
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(15),
              ),

              child: const Column(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 35,
                    color: Colors.deepPurple,
                  ),

                  SizedBox(height: 10),

                  Text(
                    'Daily Tip',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Take regular breaks from your screen and spend some time on offline activities.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ACTIVITY CARD

  Widget activityCard(
      IconData icon,
      String title,
      String value,
      Color cardColor,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),

      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        children: [
          Icon(
            icon,
            size: 30,
            color: Colors.deepPurple,
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
