
import 'package:flutter/material.dart';

import 'set_goals_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {

  final PageController pageController = PageController();

  int currentPage = 0;

  final List<Map<String, dynamic>> pages = [
    {
      'icon': Icons.phone_android,
      'title': 'Take Control of Your Screen Time',
      'description':
      'Understand your digital habits and create a healthy balance in your daily life.',
    },
    {
      'icon': Icons.self_improvement,
      'title': 'Focus on What Matters',
      'description':
      'Reduce distractions and give more time to your studies, work and personal life.',
    },
    {
      'icon': Icons.nightlight_round,
      'title': 'Build a Healthy Routine',
      'description':
      'Improve your sleep, stay focused and develop better digital habits.',
    },
  ];

  void nextPage() {
    if (currentPage < pages.length - 1) {

      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

    } else {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const SetGoalsScreen(),
        ),
      );

    }
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          children: [

            Expanded(
              child: PageView.builder(
                controller: pageController,
                itemCount: pages.length,

                onPageChanged: (index) {
                  setState(() {
                    currentPage = index;
                  });
                },

                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(25),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        Container(
                          height: 180,
                          width: 180,

                          decoration: BoxDecoration(
                            color: Colors.purple.shade100,
                            borderRadius: BorderRadius.circular(40),
                          ),

                          child: Icon(
                            pages[index]['icon'],
                            size: 90,
                            color: Colors.deepPurple,
                          ),
                        ),

                        const SizedBox(height: 40),

                        Text(
                          pages[index]['title'],
                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),

                        const SizedBox(height: 20),

                        Text(
                          pages[index]['description'],
                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                    (index) {
                  return Container(
                    margin: const EdgeInsets.all(5),
                    height: 10,
                    width: currentPage == index ? 25 : 10,

                    decoration: BoxDecoration(
                      color: currentPage == index
                          ? Colors.deepPurple
                          : Colors.purple.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(25),

              child: SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(
                  onPressed: nextPage,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),

                  child: Text(
                    currentPage == pages.length - 1
                        ? 'Get Started'
                        : 'Next',

                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
