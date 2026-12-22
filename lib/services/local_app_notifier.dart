import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'app_notifier.dart';

/// Notificações do sistema com o flutter_local_notifications.
/// Por enquanto só o Windows; as outras plataformas entram na fase mobile.
class LocalAppNotifier implements AppNotifier {
  LocalAppNotifier({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<bool?>? _initialization;

  bool get isSupported => Platform.isWindows;

  Future<bool?> _ensureInitialized() {
    return _initialization ??= _plugin.initialize(
      settings: InitializationSettings(
        windows: WindowsInitializationSettings(
          appName: 'project_orange',
          appUserModelId: 'Com.ProjectOrange.App',
          guid: 'b7f3c1a2-5d4e-4f6a-9c8b-2e1d3a4f5b6c',
        ),
      ),
    );
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!isSupported) return;
    try {
      await _ensureInitialized();
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          windows: WindowsNotificationDetails(),
        ),
      );
    } on Object catch (error) {
      // A notificação é um extra: se o sistema recusar, o app segue normal.
      debugPrint('Não foi possível mostrar a notificação: $error');
    }
  }
}
