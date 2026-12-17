import 'package:flutter/material.dart';

import 'notification_list_screen.dart';

class UserNotificationsScreen extends StatelessWidget {
  const UserNotificationsScreen({super.key, this.autoLoad = true});

  final bool autoLoad;

  @override
  Widget build(BuildContext context) {
    return NotificationListScreen(title: 'Notifikasi User', autoLoad: autoLoad);
  }
}
