
import 'dart:async';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class FocusModeScreen extends StatefulWidget {
  const FocusModeScreen({super.key});

  @override
  State<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends State<FocusModeScreen> {
  bool focusEnabled = false;
  bool isLoading = true;
  bool isSaving = false;

  int selectedMinutes = 25;
  int remainingSeconds = 25 * 60;

  Timer? focusTimer;

  String selectedTask = 'Study';

  @override
  void initState() {
    super.initState();
    loadFocusSettings();
  }

  // LOAD SAVED SETTINGS

  Future<void> loadFocusSettings() async {
    try {
      final settings =
      await DatabaseHelper.instance.getFocusSettings();

      if (!mounted) return;

      setState(() {
        if (settings.containsKey('focusDuration')) {
          int savedDuration =
              int.tryParse(settings['focusDuration']!) ?? 25;

          if ([15, 25, 45].contains(savedDuration)) {
            selectedMinutes = savedDuration;
          }
        }

        if (settings.containsKey('focusTask')) {
          String savedTask = settings['focusTask']!;

          if ([
            'Study',
            'Reading',
            'Work',
            'Personal Task',
          ].contains(savedTask)) {
            selectedTask = savedTask;
          }
        }

        remainingSeconds = selectedMinutes * 60;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load focus settings'),
        ),
      );
    }
  }

  // SAVE FOCUS SETTINGS

  Future<void> saveFocusSettings() async {
    setState(() {
      isSaving = true;
    });

    try {
      await DatabaseHelper.instance.saveFocusSettings(
        duration: selectedMinutes,
        task: selectedTask,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Focus settings saved successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save focus settings'),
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

  // START FOCUS

  void startFocus() {
    if (focusEnabled || remainingSeconds <= 0) {
      return;
    }

    setState(() {
      focusEnabled = true;
    });

    focusTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (remainingSeconds > 1) {
          setState(() {
            remainingSeconds--;
          });
        } else {
          completeFocusSession();
        }
      },
    );
  }

  // COMPLETE AND SAVE FOCUS SESSION

  Future<void> completeFocusSession() async {
    focusTimer?.cancel();

    final completedDuration = selectedMinutes * 60;

    if (!mounted) return;

    setState(() {
      remainingSeconds = 0;
      focusEnabled = false;
    });

    try {
      await DatabaseHelper.instance.saveFocusSession(
        completedDuration,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Focus session completed and saved successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session completed but could not be saved'),
        ),
      );
    }
  }

  // PAUSE FOCUS

  void pauseFocus() {
    focusTimer?.cancel();

    setState(() {
      focusEnabled = false;
    });
  }

  // RESET FOCUS

  void resetFocus() {
    focusTimer?.cancel();

    setState(() {
      focusEnabled = false;
      remainingSeconds = selectedMinutes * 60;
    });
  }

  // CHANGE DURATION

  void changeDuration(int minutes) {
    focusTimer?.cancel();

    setState(() {
      selectedMinutes = minutes;
      remainingSeconds = minutes * 60;
      focusEnabled = false;
    });
  }

  // FORMAT TIMER

  String get formattedTime {
    int minutes = remainingSeconds ~/ 60;
    int seconds = remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    focusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Focus Mode'),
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
          children: [
            const Text(
              'Stay Focused!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Give your full attention to what matters.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 30),

            Container(
              height: 230,
              width: 230,
              decoration: BoxDecoration(
                color: Colors.purple.shade100,
                shape: BoxShape.circle,
              ),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.timer,
                    size: 45,
                    color: Colors.deepPurple,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    formattedTime,
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    focusEnabled
                        ? 'Focus Running'
                        : 'Focus Timer',
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Select Focus Duration',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                durationButton(15),
                const SizedBox(width: 10),
                durationButton(25),
                const SizedBox(width: 10),
                durationButton(45),
              ],
            ),

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(15),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose Your Task',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    value: selectedTask,

                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),

                    items: [
                      'Study',
                      'Reading',
                      'Work',
                      'Personal Task',
                    ].map((task) {
                      return DropdownMenuItem(
                        value: task,
                        child: Text(task),
                      );
                    }).toList(),

                    onChanged: focusEnabled
                        ? null
                        : (value) {
                      if (value != null) {
                        setState(() {
                          selectedTask = value;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: focusEnabled
                        ? pauseFocus
                        : startFocus,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                    ),

                    child: Text(
                      focusEnabled ? 'Pause' : 'Start Focus',
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: OutlinedButton(
                    onPressed: resetFocus,

                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.all(15),
                    ),

                    child: const Text('Reset'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: isSaving || focusEnabled
                    ? null
                    : saveFocusSettings,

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

  // DURATION BUTTON

  Widget durationButton(int minutes) {
    bool isSelected = selectedMinutes == minutes;

    return ElevatedButton(
      onPressed: focusEnabled
          ? null
          : () {
        changeDuration(minutes);
      },

      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected
            ? Colors.deepPurple
            : Colors.purple.shade100,

        foregroundColor: isSelected
            ? Colors.white
            : Colors.deepPurple,
      ),

      child: Text('$minutes min'),
    );
  }
}
