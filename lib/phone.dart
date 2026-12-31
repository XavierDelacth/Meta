import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/backup.dart';
import 'notifications/notification_service.dart';
import 'state/app_store.dart';
import 'ui/common/scope.dart';

class PhonePhotos implements PhotoSource {
  final _picker = ImagePicker();

  Future<File?> _pick(ImageSource source) async {
    final x = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    return x == null ? null : File(x.path);
  }

  @override
  Future<File?> camera() => _pick(ImageSource.camera);
  @override
  Future<File?> gallery() => _pick(ImageSource.gallery);
  @override
  Future<File?> recoverLost() async {
    final files = (await _picker.retrieveLostData()).files;
    return files == null || files.isEmpty ? null : File(files.first.path);
  }
}

class Phone implements Device {
  Phone(this.store, this.gateway, this.reminders);

  final AppStore store;
  final NotificationGateway gateway;
  final NotificationService reminders;

  @override
  Future<bool> openLink(String url) async {
    try {
      return await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> notificationsAllowed() async {
    try {
      return await gateway.isAllowed();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> askNotifications() async {
    try {
      await gateway.requestPermission();
    } catch (_) {
      // The answer below is what counts.
    }
    if (await notificationsAllowed()) {
      await reminders.sync(store.data);
      return true;
    }
    try {
      await gateway.openSettings();
    } catch (_) {
      // The help text on the page explains the way by hand.
    }
    return false;
  }

  @override
  Future<void> testNotification(String title, String body) => gateway.showTest(title, body);

  @override
  Future<void> shareBackup() async {
    await store.flush();
    final out = Directory(p.join((await getTemporaryDirectory()).path, 'backup'));
    // Earlier copies were already shared.
    if (await out.exists()) await out.delete(recursive: true);
    final zip = await exportBackup(store.data, store.photos, out, store.today());
    await SharePlus.instance.share(ShareParams(files: [XFile(zip.path, mimeType: 'application/zip')]));
  }

  @override
  Future<File?> pickBackup() async {
    final path = (await FilePicker.pickFile())?.path;
    return path == null ? null : File(path);
  }
}
