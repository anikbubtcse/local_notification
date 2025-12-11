import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NotificationService _notificationService = NotificationService();
  int _notificationId = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: const Text('Event Notification Demo'),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.deepPurple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_active,
                size: 80,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 40),

            // Title
            const Text(
              'Test Event Notifications',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            // Description
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Press a button below and switch to another app.\nYou\'ll see the notification appear as a heads-up banner!',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 40),

            // Button 1: Immediate Notification
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showImmediateNotification,
                icon: const Icon(Icons.notification_important),
                label: const Text('Show Notification Now'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Button 2: Scheduled Notification
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _scheduleNotification,
                icon: const Icon(Icons.schedule),
                label: const Text('Schedule in 5 Seconds'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Button 3: Event Simulation
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _simulateEventScenario,
                icon: const Icon(Icons.event),
                label: const Text('Simulate Meeting Alert'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.deepPurple, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Show notification immediately
  void _showImmediateNotification() {
    _notificationService.showEventNotification(
      id: _notificationId++,
      title: '🔔 Event Alert!',
      body: 'Your scheduled event is happening now',
      payload: 'event_${_notificationId}',
    );

    _showSnackBar('Notification sent! Switch to another app to see it.');
  }

  // Schedule notification for 5 seconds later
  void _scheduleNotification() {
    final scheduledTime = DateTime.now().add(const Duration(seconds: 5));

    _notificationService.scheduleEventNotification(
      id: _notificationId++,
      title: '⏰ Scheduled Event',
      body: 'This notification was scheduled 5 seconds ago!',
      scheduledTime: scheduledTime,
      payload: 'scheduled_${_notificationId}',
    );

    _showSnackBar('Notification scheduled for 5 seconds from now');
  }

  // Simulate a real event scenario
  void _simulateEventScenario() {
    _notificationService.showEventNotification(
      id: _notificationId++,
      title: '📅 Meeting Starting!',
      body: 'Your team meeting starts in 2 minutes',
      payload: 'meeting_123',
    );

    _showSnackBar('Meeting notification sent!');
  }

  // Helper to show snackbar
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
