
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class SleepManagerScreen extends StatefulWidget {
  const SleepManagerScreen({super.key});

  @override
  State<SleepManagerScreen> createState() =>
      _SleepManagerScreenState();
}

class _SleepManagerScreenState extends State<SleepManagerScreen> {
  TimeOfDay bedtime = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay wakeupTime = const TimeOfDay(hour: 6, minute: 30);

  bool sleepReminder = true;
  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadSleepSettings();
  }

  // LOAD SAVED SETTINGS

  Future<void> loadSleepSettings() async {
    try {
      final settings =
      await DatabaseHelper.instance.getSleepSettings();

      if (!mounted) return;

      setState(() {
        if (settings.containsKey('sleepBedtime')) {
          bedtime = TimeOfDay(
            hour: int.parse(
              settings['sleepBedtime']!.split(':')[0],
            ),
            minute: int.parse(
              settings['sleepBedtime']!.split(':')[1],
            ),
          );
        }

        if (settings.containsKey('sleepWakeupTime')) {
          wakeupTime = TimeOfDay(
            hour: int.parse(
              settings['sleepWakeupTime']!.split(':')[0],
            ),
            minute: int.parse(
              settings['sleepWakeupTime']!.split(':')[1],
            ),
          );
        }

        if (settings.containsKey('sleepReminder')) {
          sleepReminder =
              settings['sleepReminder'] == 'true';
        }

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load sleep settings'),
        ),
      );
    }
  }

  String formatTime(TimeOfDay time) {
    return time.format(context);
  }

  String timeToString(TimeOfDay time) {
    return '${time.hour}:${time.minute}';
  }

  // SELECT TIME

  Future<void> selectTime(bool isBedtime) async {
    TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: isBedtime ? bedtime : wakeupTime,
    );

    if (selectedTime != null) {
      setState(() {
        if (isBedtime) {
          bedtime = selectedTime;
        } else {
          wakeupTime = selectedTime;
        }
      });
    }
  }

  // SAVE SETTINGS

  Future<void> saveSettings() async {
    setState(() {
      isSaving = true;
    });

    try {
      await DatabaseHelper.instance.saveSleepSettings(
        bedtime: timeToString(bedtime),
        wakeupTime: timeToString(wakeupTime),
        sleepReminder: sleepReminder,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sleep settings saved successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save sleep settings'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Sleep Manager'),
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
                    Icons.nightlight_round,
                    size: 60,
                    color: Colors.deepPurple,
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Better Sleep, Better Life',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Create a healthy sleep routine and give your mind time to rest.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Your Sleep Schedule',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            timeCard(
              Icons.bedtime,
              'Bedtime',
              formatTime(bedtime),
                  () {
                selectTime(true);
              },
            ),

            const SizedBox(height: 12),

            timeCard(
              Icons.wb_sunny,
              'Wake Up Time',
              formatTime(wakeupTime),
                  () {
                selectTime(false);
              },
            ),

            const SizedBox(height: 25),

            const Text(
              'Sleep Reminder',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 10),

            Material(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(15),

              child: SwitchListTile(
                secondary: const Icon(
                  Icons.notifications_active,
                  color: Colors.deepPurple,
                ),

                title: const Text(
                  'Bedtime Reminder',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: const Text(
                  'Enable your sleep reminder',
                ),

                value: sleepReminder,

                onChanged: (value) {
                  setState(() {
                    sleepReminder = value;
                  });
                },

                activeThumbColor: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: isSaving ? null : saveSettings,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

                child: isSaving
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text(
                  'Save Settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TIME CARD

  Widget timeCard(
      IconData icon,
      String title,
      String time,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: Colors.purple.shade50,
          borderRadius: BorderRadius.circular(15),
        ),

        child: Row(
          children: [
            Icon(
              icon,
              size: 32,
              color: Colors.deepPurple,
            ),

            const SizedBox(width: 15),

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
                    time,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.edit,
              color: Colors.deepPurple,
            ),
          ],
        ),
      ),
    );
  }
}
