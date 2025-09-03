// lib/utils/permissions.dart
import 'package:permission_handler/permission_handler.dart';

/// Requests the **full set** of storage permissions we need:
///  • READ / WRITE (legacy)
///  • MANAGE_EXTERNAL_STORAGE (Android 11+ – “all files”)
///  • READ_MEDIA_* on Android 13+ (media‑only)
Future<bool> requestAllStoragePermissions() async {
  // 1️⃣  Android 13+ media permissions -------------------------------------------------
  final List<Permission> mediaPerms = [
    Permission.photos,               // maps to READ_MEDIA_IMAGES
    Permission.videos,               // maps to READ_MEDIA_VIDEO
    Permission.audio,                // maps to READ_MEDIA_AUDIO
  ];

  // 2️⃣  Classic read / write ---------------------------------------------------------
  final List<Permission> classic = [
    Permission.storage,
    Permission.manageExternalStorage, // “all files” (Android 11+)
  ];

  // Ask everything at once – the OS will only show the dialogs it understands.
  final Map<Permission, PermissionStatus> results = await [
    ...mediaPerms,
    ...classic,
  ].request();

  // Return true only when *at least* one of the “read” perms is granted.
  final bool hasRead = results[Permission.storage]?.isGranted == true ||
      results[Permission.manageExternalStorage]?.isGranted == true ||
      results[Permission.photos]?.isGranted == true ||
      results[Permission.videos]?.isGranted == true ||
      results[Permission.audio]?.isGranted == true;

  return hasRead;
}
