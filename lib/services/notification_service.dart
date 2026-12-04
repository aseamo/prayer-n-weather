// lib/services/notification_service.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/prayer_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlayingAdzan = false;

  bool get isPlayingAdzan => _isPlayingAdzan;

  static const String channelId = 'prayer_adzan_channel_v3';
  static const String channelName = 'Prayer Times & Adzan';

  Future<void> init() async {
    // 1. Ensure timezone is correctly configured to the device's local offset
    configureLocalTimeZone();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == 'stop_adzan') {
          stopAdzan();
        }
      },
    );

    // 2. Create high-importance Android Notification Channel with Adzan sound
    const androidChannel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: 'Plays Adzan audio and alerts for daily prayer times',
      importance: Importance.max,
      sound: RawResourceAndroidNotificationSound('adzan'),
      playSound: true,
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(androidChannel);

    await _audioPlayer.setReleaseMode(ReleaseMode.stop);
    _audioPlayer.onPlayerStateChanged.listen((state) {
      _isPlayingAdzan = state == PlayerState.playing;
    });
  }

  /// Automatically matches device UTC offset to tz database (e.g. Asia/Kuala_Lumpur for UTC+8)
  static void configureLocalTimeZone() {
    final now = DateTime.now();
    final offsetMs = now.timeZoneOffset.inMilliseconds;

    // Common regional timezones first
    const preferredNames = [
      'Asia/Kuala_Lumpur',
      'Asia/Singapore',
      'Asia/Jakarta',
      'Asia/Bangkok',
      'Asia/Dubai',
      'Asia/Riyadh',
      'Europe/London',
      'America/New_York',
      'America/Los_Angeles',
    ];

    for (final name in preferredNames) {
      final loc = tz.timeZoneDatabase.locations[name];
      if (loc != null && loc.currentTimeZone.offset == offsetMs) {
        tz.setLocalLocation(loc);
        if (kDebugMode) {
          debugPrint('Configured tz.local to preferred: ${loc.name}');
        }
        return;
      }
    }

    // Fallback: match any timezone in database with identical offset
    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset == offsetMs) {
        tz.setLocalLocation(loc);
        if (kDebugMode) {
          debugPrint('Configured tz.local to matching: ${loc.name}');
        }
        return;
      }
    }
  }

  Future<bool> requestPermissions() async {
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    final bool? notifGranted =
        await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
    return notifGranted ?? true;
  }

  // Play full Adzan inside the app (e.g. preview or manual trigger)
  Future<void> playAdzanPreview() async {
    try {
      if (_isPlayingAdzan) {
        await stopAdzan();
      } else {
        await _audioPlayer.play(AssetSource('adzan/adzan.mp3'));
        _isPlayingAdzan = true;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Adzan audio play error: $e');
      }
    }
  }

  Future<void> stopAdzan() async {
    await _audioPlayer.stop();
    _isPlayingAdzan = false;
  }

  // Test notification immediately
  Future<void> showTestNotification({
    String title = 'Prayer Time Test',
    String body = 'It is time for prayer. Allahu Akbar!',
  }) async {
    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: 'Plays Adzan audio and alerts for daily prayer times',
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('adzan'),
      playSound: true,
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      category: AndroidNotificationCategory.alarm,
      fullScreenIntent: true,
    );

    const darwinDetails = DarwinNotificationDetails(
      sound: 'adzan.caf',
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    await _notificationsPlugin.show(
      999,
      title,
      body,
      details,
      payload: 'stop_adzan',
    );
  }

  // Schedule daily notifications for prayers
  Future<void> schedulePrayerNotifications(PrayerTimesModel prayerTimes) async {
    configureLocalTimeZone();
    final prefs = await SharedPreferences.getInstance();
    final prayersToSchedule = [
      {'id': 1, 'name': 'Fajr', 'time': prayerTimes.fajr},
      {'id': 2, 'name': 'Dhuhr', 'time': prayerTimes.dhuhr},
      {'id': 3, 'name': 'Asr', 'time': prayerTimes.asr},
      {'id': 4, 'name': 'Maghrib', 'time': prayerTimes.maghrib},
      {'id': 5, 'name': 'Isha', 'time': prayerTimes.isha},
    ];

    for (final p in prayersToSchedule) {
      final String prayerName = p['name'] as String;
      final bool isEnabled = prefs.getBool('notify_$prayerName') ?? true;
      final int id = p['id'] as int;

      if (!isEnabled) {
        await _notificationsPlugin.cancel(id);
        continue;
      }

      final String timeStr = p['time'] as String;
      final parts = timeStr.split(':');
      if (parts.length < 2) continue;

      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour == null || minute == null) continue;

      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      // If already passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      const androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'Plays Adzan audio and alerts for daily prayer times',
        importance: Importance.max,
        priority: Priority.high,
        sound: RawResourceAndroidNotificationSound('adzan'),
        playSound: true,
        enableVibration: true,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
      );

      const darwinDetails = DarwinNotificationDetails(
        sound: 'adzan.caf',
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      );

      final displayName = _getDisplayName(prayerName);

      try {
        await _notificationsPlugin.zonedSchedule(
          id,
          'Time for $displayName',
          'Allahu Akbar — It is time for $displayName prayer ($timeStr).',
          scheduledDate,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: 'stop_adzan',
        );
        if (kDebugMode) {
          debugPrint(
              'Scheduled $displayName exact alarm at: $scheduledDate ($timeStr)');
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Exact alarm failed for $displayName, trying fallback: $e');
        }
        try {
          await _notificationsPlugin.zonedSchedule(
            id,
            'Time for $displayName',
            'Allahu Akbar — It is time for $displayName prayer ($timeStr).',
            scheduledDate,
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.time,
            payload: 'stop_adzan',
          );
        } catch (err) {
          if (kDebugMode) {
            debugPrint('Notification scheduling error: $err');
          }
        }
      }
    }
  }

  String _getDisplayName(String key) {
    switch (key) {
      case 'Fajr':
        return 'Subuh';
      case 'Dhuhr':
        return 'Zohor';
      case 'Asr':
        return 'Asar';
      case 'Maghrib':
        return 'Maghrib';
      case 'Isha':
        return 'Isyak';
      default:
        return key;
    }
  }
}
