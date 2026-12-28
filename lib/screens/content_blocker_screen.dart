
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class ContentBlockerScreen extends StatefulWidget {
  const ContentBlockerScreen({super.key});

  @override
  State<ContentBlockerScreen> createState() =>
      _ContentBlockerScreenState();
}

class _ContentBlockerScreenState
    extends State<ContentBlockerScreen> {
  bool blockerEnabled = false;

  bool socialMedia = false;
  bool games = false;
  bool entertainment = false;
  bool shopping = false;

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  // LOAD SAVED SETTINGS

  Future<void> loadSettings() async {
    try {
      final settings = await DatabaseHelper.instance
          .getContentBlockerSettings();

      if (!mounted) return;

      setState(() {
        blockerEnabled =
            settings['blockerEnabled'] == 'true';

        socialMedia =
            settings['socialMedia'] == 'true';

        games = settings['games'] == 'true';

        entertainment =
            settings['entertainment'] == 'true';

        shopping = settings['shopping'] == 'true';

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load Content Blocker settings'),
        ),
      );
    }
  }

  // SAVE SETTINGS

  Future<void> saveSettings() async {
    setState(() {
      isSaving = true;
    });

    try {
      await DatabaseHelper.instance.saveContentBlockerSettings(
        blockerEnabled: blockerEnabled,
        socialMedia: socialMedia,
        games: games,
        entertainment: entertainment,
        shopping: shopping,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Content Blocker settings saved!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save settings'),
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
        title: const Text('Content Blocker'),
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
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.purple.shade100,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 55,
                    color: Colors.deepPurple,
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Stay Away From Distractions',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Control distracting content and build better digital habits.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Material(
                    color: Colors.transparent,

                    child: SwitchListTile(
                      value: blockerEnabled,

                      onChanged: (value) {
                        setState(() {
                          blockerEnabled = value;
                        });
                      },

                      title: const Text(
                        'Enable Content Blocker',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),

                      activeThumbColor: Colors.deepPurple,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Choose Content to Block',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Select the categories you want to avoid.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 15),

            blockerOption(
              Icons.people,
              'Social Media',
              'Reduce social media distractions',
              socialMedia,
                  (value) {
                setState(() {
                  socialMedia = value;
                });
              },
            ),

            blockerOption(
              Icons.sports_esports,
              'Games',
              'Limit gaming distractions',
              games,
                  (value) {
                setState(() {
                  games = value;
                });
              },
            ),

            blockerOption(
              Icons.movie,
              'Entertainment',
              'Reduce entertainment content',
              entertainment,
                  (value) {
                setState(() {
                  entertainment = value;
                });
              },
            ),

            blockerOption(
              Icons.shopping_bag,
              'Shopping',
              'Avoid unnecessary shopping apps',
              shopping,
                  (value) {
                setState(() {
                  shopping = value;
                });
              },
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

  // CONTENT CATEGORY OPTION

  Widget blockerOption(
      IconData icon,
      String title,
      String description,
      bool value,
      Function(bool) onChanged,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(15),
      ),

      child: SwitchListTile(
        secondary: Icon(
          icon,
          color: Colors.deepPurple,
          size: 28,
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(description),

        value: value,
        onChanged: blockerEnabled ? onChanged : null,

        activeThumbColor: Colors.deepPurple,
      ),
    );
  }
}
