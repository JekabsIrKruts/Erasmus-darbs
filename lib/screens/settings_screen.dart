import 'package:flutter/material.dart';
import '../utils/notification_service.dart';
import 'package:memory_cards/utils/app_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _christmasEnabled = false;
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

  void _toggleChristmas(bool enabled) {
    setState(() {
      _christmasEnabled = enabled;
      christmasMode.value = enabled;
    });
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
    if (!christmasMode.value) {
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
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Card(
                color: const Color.fromARGB(255, 212, 243, 215),
                child: SwitchListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  activeThumbColor: const Color.fromARGB(255, 87, 144, 88),
                  value: christmasMode.value,
                  onChanged: _toggleChristmas,
                  title: const Text(
                    'Merry christmas! 🎅',
                    style: TextStyle(
                      color: Color.fromARGB(255, 73, 112, 68),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: const Color.fromARGB(255, 212, 243, 215),
                child: SwitchListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  activeThumbColor: const Color.fromARGB(255, 87, 144, 88),
                  title: const Text(
                    'Daily Reminder',
                    style: TextStyle(
                      color: Color.fromARGB(255, 73, 112, 68),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  value: _reminderEnabled,
                  onChanged: _toggleReminder,
                  subtitle: Text(
                    _reminderEnabled
                        ? 'Reminder is set for ${_reminderTime.format(context)}'
                        : 'Reminder is OFF',
                    style: const TextStyle(
                      color: Color.fromARGB(255, 87, 144, 88),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_reminderEnabled)
                Card(
                  color: const Color.fromARGB(255, 212, 243, 215),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color.fromARGB(
                          255,
                          73,
                          112,
                          68,
                        ),
                        side: const BorderSide(
                          color: Color.fromARGB(255, 87, 144, 88),
                        ),
                      ),
                      onPressed: _pickTime,
                      icon: const Icon(Icons.timer_outlined),
                      label: Text('Time: ${_reminderTime.format(context)}'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    } else {
      const evergreen = Color(0xFF174A3A);
      const deepEvergreen = Color(0xFF10372D);
      const cranberry = Color(0xFF9E3343);
      const warmWhite = Color(0xFFFFF7E8);

      return Scaffold(
        backgroundColor: deepEvergreen,
        appBar: AppBar(
          title: const Text(
            '⚙️ Settings ⚙️',
            style: TextStyle(color: warmWhite, fontWeight: FontWeight.bold),
          ),
          backgroundColor: cranberry,
          iconTheme: const IconThemeData(color: warmWhite),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Card(
                color: warmWhite,
                child: SwitchListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  activeThumbColor: cranberry,
                  value: christmasMode.value,
                  onChanged: _toggleChristmas,
                  title: const Text(
                    'Merry christmas! 🎅',
                    style: TextStyle(
                      color: evergreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: warmWhite,
                child: SwitchListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  activeThumbColor: cranberry,
                  title: const Text(
                    'Daily Reminder',
                    style: TextStyle(
                      color: evergreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  value: _reminderEnabled,
                  onChanged: _toggleReminder,
                  subtitle: Text(
                    _reminderEnabled
                        ? 'Reminder is set for ${_reminderTime.format(context)}'
                        : 'Reminder is OFF',
                    style: const TextStyle(color: cranberry),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_reminderEnabled)
                Card(
                  color: warmWhite,
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: evergreen,
                        side: const BorderSide(color: cranberry),
                      ),
                      onPressed: _pickTime,
                      icon: const Icon(Icons.timer_outlined),
                      label: Text('Time: ${_reminderTime.format(context)}'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }
  }
}
