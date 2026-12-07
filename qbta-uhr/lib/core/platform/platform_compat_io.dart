import 'dart:io' as io;

/// IO-Implementierung (Android, Linux, Windows).
const bool kRunningInWeb = false;

bool get isAndroidPlatform => io.Platform.isAndroid;

bool get isLinuxPlatform => io.Platform.isLinux;

bool get isWindowsPlatform => io.Platform.isWindows;

bool get isLinuxOrWindowsPlatform => io.Platform.isLinux || io.Platform.isWindows;

bool get isDesktopPlatform => io.Platform.isLinux || io.Platform.isWindows || io.Platform.isMacOS;
