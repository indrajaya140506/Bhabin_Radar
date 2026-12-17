import 'package:flutter/material.dart';

import 'notification_list_screen.dart';

class AdminNotificationsScreen extends StatelessWidget {
  const AdminNotificationsScreen({super.key, this.autoLoad = true});

  final bool autoLoad;

  @override
  Widget build(BuildContext context) {
    return NotificationListScreen(
      title: 'Notifikasi Admin',
      autoLoad: autoLoad,
    );
  }
}
