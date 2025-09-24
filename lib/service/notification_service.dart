import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    try {
      // Inicializar timezone
      tz.initializeTimeZones();
      
      // No web, as notificações funcionam diferente
      if (kIsWeb) {
        if (kDebugMode) {
          print('Inicializando notificações para Web');
        }
        // Para web, apenas inicializar sem configurações específicas
        await _flutterLocalNotificationsPlugin.initialize(
          const InitializationSettings(),
          onDidReceiveNotificationResponse: _onNotificationTapped,
        );
        return;
      }
      
      // Configurações para Android
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // Configurações para iOS
      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      // Configurações gerais
      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Solicitar permissões no Android 13+
      if (Platform.isAndroid) {
        await _requestAndroidPermissions();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao inicializar notificações: $e');
      }
      // Não falhar a inicialização do app por causa das notificações
    }
  }

  Future<void> _requestAndroidPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }
  }

  void _onNotificationTapped(NotificationResponse notificationResponse) {
    // Aqui você pode implementar ações quando a notificação for tocada
    if (kDebugMode) {
      print('Notificação tocada: ${notificationResponse.payload}');
    }
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    try {
      // Verificar se a data é no futuro
      if (scheduledDate.isBefore(DateTime.now())) {
        if (kDebugMode) {
          print(
            'Data de agendamento está no passado, não agendando notificação',
          );
        }
        return;
      }

      // No web, usar notificação simples em vez de agendada
      if (kIsWeb) {
        if (kDebugMode) {
          print('Web: Notificação agendada será mostrada imediatamente (limitação do web)');
        }
        await showImmediateNotification(
          id: id,
          title: title,
          body: body,
        );
        return;
      }

      // Configurações de notificação para Android
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
            'todo_reminders',
            'Todo Reminders',
            channelDescription: 'Notificações de lembretes de tarefas',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          );

      // Configurações de notificação para iOS
      const DarwinNotificationDetails iOSPlatformChannelSpecifics =
          DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          );

      // Configurações gerais
      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iOSPlatformChannelSpecifics,
      );

      // Converter DateTime para TZDateTime
      final tz.TZDateTime scheduledTZDate = tz.TZDateTime.from(
        scheduledDate,
        tz.local,
      );

      // Agendar notificação
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledTZDate,
        platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'todo_$id',
      );

      if (kDebugMode) {
        print('Notificação agendada para: $scheduledDate');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao agendar notificação: $e');
      }
    }
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _flutterLocalNotificationsPlugin.cancel(id);
      if (kDebugMode) {
        print('Notificação cancelada: $id');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao cancelar notificação: $e');
      }
    }
  }

  Future<void> cancelAllNotifications() async {
    try {
      await _flutterLocalNotificationsPlugin.cancelAll();
      if (kDebugMode) {
        print('Todas as notificações canceladas');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao cancelar todas as notificações: $e');
      }
    }
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  // Método para mostrar notificação imediata (para testes)
  Future<void> showImmediateNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'todo_reminders',
          'Todo Reminders',
          channelDescription: 'Notificações de lembretes de tarefas',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload: 'todo_$id',
    );
  }
}
