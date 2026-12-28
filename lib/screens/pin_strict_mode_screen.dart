
import 'package:flutter/material.dart';

class PinStrictModeScreen extends StatefulWidget {
  const PinStrictModeScreen({super.key});

  @override
  State<PinStrictModeScreen> createState() =>
      _PinStrictModeScreenState();
}

class _PinStrictModeScreenState extends State<PinStrictModeScreen> {

  final TextEditingController pinController = TextEditingController();
  final TextEditingController confirmPinController =
  TextEditingController();

  bool strictMode = false;
  bool hidePin = true;

  void savePin() {
    String pin = pinController.text;
    String confirmPin = confirmPinController.text;

    if (pin.length != 4 || confirmPin.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a 4-digit PIN'),
        ),
      );
    } else if (pin != confirmPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PINs do not match!'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN setup completed!'),
        ),
      );
    }
  }

  @override
  void dispose() {
    pinController.dispose();
    confirmPinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('PIN & Strict Mode'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.deepPurple,
        elevation: 0,
      ),

      body: SingleChildScrollView(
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

              child: const Column(
                children: [

                  Icon(
                    Icons.lock_outline,
                    size: 60,
                    color: Colors.deepPurple,
                  ),

                  SizedBox(height: 15),

                  Text(
                    'Protect Your Settings',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Set a PIN to add an extra layer of protection to your wellness settings.',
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
              'Set Your PIN',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: pinController,
              obscureText: hidePin,
              keyboardType: TextInputType.number,
              maxLength: 4,

              decoration: InputDecoration(
                labelText: 'Enter 4-digit PIN',
                prefixIcon: const Icon(
                  Icons.lock,
                  color: Colors.deepPurple,
                ),

                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      hidePin = !hidePin;
                    });
                  },

                  icon: Icon(
                    hidePin
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.deepPurple,
                  ),
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: confirmPinController,
              obscureText: hidePin,
              keyboardType: TextInputType.number,
              maxLength: 4,

              decoration: InputDecoration(
                labelText: 'Confirm PIN',
                prefixIcon: const Icon(
                  Icons.lock_outline,
                  color: Colors.deepPurple,
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: savePin,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

                child: const Text(
                  'Save PIN',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Strict Mode',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(15),

              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(15),
              ),

              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,

                secondary: const Icon(
                  Icons.shield,
                  size: 30,
                  color: Colors.deepPurple,
                ),

                title: const Text(
                  'Enable Strict Mode',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: const Text(
                  'Enable stricter focus settings.',
                ),

                value: strictMode,

                onChanged: (value) {
                  setState(() {
                    strictMode = value;
                  });
                },

                activeThumbColor: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(15),

              decoration: BoxDecoration(
                color: Colors.purple.shade100,
                borderRadius: BorderRadius.circular(15),
              ),

              child: Row(
                children: [

                  const Icon(
                    Icons.info_outline,
                    color: Colors.deepPurple,
                    size: 28,
                  ),

                  const SizedBox(width: 12),

                  const Expanded(
                    child: Text(
                      'Strict Mode is a demo setting. Actual app restrictions and secure PIN storage will be added separately.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.deepPurple,
                      ),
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
}
