// lib/services/notification_service.dart
import 'package:audioplayers/audioplayers.dart';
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

  Future<void> init() async {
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

    // Create high-importance Android Notification Channel with Adzan sound
    const androidChannel = AndroidNotificationChannel(
      'prayer_adzan_channel',
      'Prayer Times & Adzan',
      description: 'Plays Adzan and alerts for daily prayer times',
      importance: Importance.max,
      sound: RawResourceAndroidNotificationSound('adzan'),
      playSound: true,
      enableVibration: true,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    await _audioPlayer.setReleaseMode(ReleaseMode.stop);

    _audioPlayer.onPlayerStateChanged.listen((state) {
      _isPlayingAdzan = state == PlayerState.playing;
    });
  }

  Future<bool> requestPermissions() async {
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    final bool? granted = await androidPlugin?.requestNotificationsPermission();
    return granted ?? true;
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
      // fallback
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
      'prayer_adzan_channel',
      'Prayer Times & Adzan',
      channelDescription: 'Plays Adzan and alerts for daily prayer times',
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('adzan'),
      playSound: true,
      enableVibration: true,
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
        'prayer_adzan_channel',
        'Prayer Times & Adzan',
        channelDescription: 'Plays Adzan and alerts for daily prayer times',
        importance: Importance.max,
        priority: Priority.high,
        sound: RawResourceAndroidNotificationSound('adzan'),
        playSound: true,
        enableVibration: true,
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
      } catch (_) {
        // Fallback for non-exact alarm restrictions if any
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
