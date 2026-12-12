import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mochi_stok/core/app_navigation.dart';
import 'package:mochi_stok/widgets/app_notice.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

class DownloadNotifications {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static int _nextNotificationId = 0;
  static String? _initializationError;

  static bool get supportsNotifications =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.windows);

  static Future<String?> initialize() async {
    if (!supportsNotifications) return null;

    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          windows: WindowsInitializationSettings(
            appName: 'Mochi Stock',
            appUserModelId: 'TeamOne.MochiStock',
            guid: '6e8d1c5f-3a7b-4a2e-8d9f-6c2b1a7e4f30',
          ),
        ),
        onDidReceiveNotificationResponse: _handleResponse,
      );
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp ?? false) {
        return launchDetails?.notificationResponse?.payload;
      }
    } catch (error) {
      _initializationError = error.toString();
    }
    return null;
  }

  static Future<bool> showFileReady({
    required String format,
    required String fileLocation,
  }) async {
    if (!supportsNotifications) return false;
    if (_initializationError != null) {
      throw StateError(
        'Notifikasi sistem gagal disiapkan: $_initializationError',
      );
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidNotifications = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final permissionGranted = await androidNotifications
          ?.requestNotificationsPermission();
      if (permissionGranted == false) return false;
    }

    await _plugin.show(
      id: _nextNotificationId++,
      title: 'Laporan $format siap dibuka',
      body: 'Ketuk notifikasi ini untuk membuka file.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'report_downloads',
          'Unduhan laporan',
          channelDescription: 'Pemberitahuan saat laporan selesai diekspor',
          importance: Importance.high,
          priority: Priority.high,
        ),
        windows: WindowsNotificationDetails(),
      ),
      payload: fileLocation,
    );
    return true;
  }

  static void _handleResponse(NotificationResponse response) {
    final location = response.payload;
    if (location != null && location.isNotEmpty) {
      unawaited(openFile(location));
    }
  }

  static Future<void> openFile(String location) async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android &&
          location.startsWith('content://')) {
        final launched = await launchUrl(
          Uri.parse(location),
          mode: LaunchMode.externalApplication,
        );
        if (!launched) {
          throw StateError('Tidak ada aplikasi yang dapat membuka file ini.');
        }
      } else {
        final result = await OpenFilex.open(location);
        if (result.type != ResultType.done) {
          throw StateError(result.message);
        }
      }
    } catch (error) {
      final currentContext = appNavigatorKey.currentContext;
      if (currentContext != null && currentContext.mounted) {
        AppNotice.show(
          currentContext,
          'File tidak dapat dibuka: $error',
          error: true,
        );
      }
    }
  }
}
