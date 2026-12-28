
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() =>
      _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState
    extends State<ProfileSettingsScreen> {

  String userName = 'Wellness User';
  String userEmail = 'user@example.com';

  bool notificationsEnabled = true;
  bool darkMode = false;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {

    try {

      final profile =
      await DatabaseHelper.instance.getProfile();

      if (!mounted) return;

      setState(() {
        userName = profile['userName'] ?? 'Wellness User';
        userEmail = profile['userEmail'] ?? 'user@example.com';
        isLoading = false;
      });

    } catch (e) {

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

    }
  }

  Future<void> editProfile() async {

    final result = await showDialog<Map<String, String>>(
      context: context,

      builder: (dialogContext) {

        return EditProfileDialog(
          initialName: userName,
          initialEmail: userEmail,
        );
      },
    );

    if (result == null) return;

    try {

      await DatabaseHelper.instance.saveProfile(
        result['name']!,
        result['email']!,
      );

      if (!mounted) return;

      setState(() {
        userName = result['name']!;
        userEmail = result['email']!;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved successfully'),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save profile'),
        ),
      );

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Profile & Settings'),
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

                  const CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.deepPurple,

                    child: Icon(
                      Icons.person,
                      size: 55,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    userName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    userEmail,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 15),

                  ElevatedButton.icon(
                    onPressed: editProfile,
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Profile'),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'App Settings',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            settingsSwitch(
              Icons.notifications_outlined,
              'Notifications',
              'Receive app notifications',
              notificationsEnabled,
                  (value) {
                setState(() {
                  notificationsEnabled = value;
                });
              },
            ),

            const SizedBox(height: 12),

            settingsSwitch(
              Icons.dark_mode_outlined,
              'Dark Mode',
              'Change app appearance preference',
              darkMode,
                  (value) {
                setState(() {
                  darkMode = value;
                });
              },
            ),

            const SizedBox(height: 25),

            const Text(
              'More Settings',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            settingsOption(
              Icons.lock_outline,
              'Privacy & Security',
              'Manage your privacy settings',
            ),

            settingsOption(
              Icons.help_outline,
              'Help & Support',
              'Get help using the application',
            ),

            settingsOption(
              Icons.info_outline,
              'About App',
              'Learn more about Digital Wellness',
            ),

            const SizedBox(height: 25),

            Center(
              child: Column(
                children: [

                  const Icon(
                    Icons.spa,
                    size: 40,
                    color: Colors.deepPurple,
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Digital Wellness',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Version 1.0.0',
                    style: TextStyle(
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

  Widget settingsSwitch(
      IconData icon,
      String title,
      String description,
      bool value,
      Function(bool) onChanged,
      ) {

    return Material(
      color: Colors.purple.shade50,
      borderRadius: BorderRadius.circular(15),

      child: SwitchListTile(
        secondary: Icon(
          icon,
          size: 28,
          color: Colors.deepPurple,
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(description),

        value: value,
        onChanged: onChanged,

        activeThumbColor: Colors.deepPurple,
      ),
    );
  }

  Widget settingsOption(
      IconData icon,
      String title,
      String description,
      ) {

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        children: [

          Icon(
            icon,
            size: 28,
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
            size: 16,
            color: Colors.deepPurple,
          ),

        ],
      ),
    );
  }
}


// Separate Edit Profile Dialog

class EditProfileDialog extends StatefulWidget {

  final String initialName;
  final String initialEmail;

  const EditProfileDialog({
    super.key,
    required this.initialName,
    required this.initialEmail,
  });

  @override
  State<EditProfileDialog> createState() =>
      _EditProfileDialogState();
}

class _EditProfileDialogState
    extends State<EditProfileDialog> {

  late TextEditingController nameController;
  late TextEditingController emailController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.initialName,
    );

    emailController = TextEditingController(
      text: widget.initialEmail,
    );
  }

  @override
  void dispose() {

    nameController.dispose();
    emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return AlertDialog(
      scrollable: true,

      title: const Text('Edit Profile'),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
            ),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
            ),
          ),

        ],
      ),

      actions: [

        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          onPressed: () {

            String newName = nameController.text.trim();
            String newEmail = emailController.text.trim();

            if (newName.isEmpty || newEmail.isEmpty) {

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please fill both fields'),
                ),
              );

              return;
            }

            Navigator.pop(
              context,
              {
                'name': newName,
                'email': newEmail,
              },
            );

          },
          child: const Text('Save'),
        ),

      ],
    );
  }
}
