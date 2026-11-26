import 'package:flutter/material.dart';
import '../utils/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final service = NotificationService.instance;
    final enabled = await service.isReminderEnabled();
    final time = await service.getReminderTime();
    setState(() {
      _reminderEnabled = enabled;
      _reminderTime = TimeOfDay(hour: time.hour, minute: time.minute);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
      await NotificationService.instance.scheduleReminder(
        picked.hour,
        picked.minute,
      );
    }
  }

  Future<void> _toggleReminder(bool enabled) async {
    final service = NotificationService.instance;
    if (enabled) {
      // Android 13+ asks the user to allow notifications
      final allowed = await service.requestPermission();
      if (!allowed) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please allow notifications for this app.'),
          ),
        );
        return; // keep the switch off
      }
      await service.scheduleReminder(_reminderTime.hour, _reminderTime.minute);
    } else {
      await service.cancelReminder();
    }
    if (!mounted) return;
    setState(() => _reminderEnabled = enabled);
  }

  // TODO: Build the UI below
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 169, 232, 171),
      appBar: AppBar(
        title: const Text(
          '⚙️ Settings ⚙️',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 87, 144, 88),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 143, 216, 146),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SwitchListTile(
            title: const Text('Daily Reminder'),
            value: _reminderEnabled,
            onChanged: _toggleReminder,
            subtitle: Text(
              _reminderEnabled
                  ? 'Reminder is set for ${_reminderTime.format(context)}'
                  : 'Reminder is OFF',
            ),
          ),
          SizedBox(height: 8),
          if (_reminderEnabled)
            ListTile(
              leading: OutlinedButton.icon(
                onPressed: _pickTime,
                icon: Icon(Icons.timer_outlined),
                label: Text('Time: ${_reminderTime.format(context)}'),
              ),
            ),
        ],
      ),
    );
  }
}
