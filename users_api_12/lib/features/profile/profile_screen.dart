import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();

  Future<XFile?> _pick(ImageSource source) async {
    try {
      return await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the picker')),
        );
      }
      return null;
    }
  }

  Future<void> _keep(XFile? picked) async {
    if (picked == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final target = '${dir.path}/avatar.jpg';
    await File(picked.path).copy(target);
    await FileImage(File(target)).evict();
    if (!mounted) return;
    await context.read<SettingsModel>().setAvatarPath(target);
  }

  Future<void> _choose() async {
    final picked = await _pick(ImageSource.gallery);
    if (!mounted) return;
    await _keep(picked);
  }

  Future<void> _take() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    if (status.isGranted || status.isLimited) {
      final picked = await _pick(ImageSource.camera);
      if (!mounted) return;
      await _keep(picked);
    } else if (status.isPermanentlyDenied || status.isRestricted) {
      await _showSettingsDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Camera permission is needed to take a photo. '
            'You can still choose one from the gallery.',
          ),
        ),
      );
    }
  }

  Future<void> _showSettingsDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Camera access is off'),
        content: const Text(
          'The camera permission was denied. To take a photo, allow it in the app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<SettingsModel>().avatarPath;
    final file = path == null ? null : File(path);
    ImageProvider? image;
    if (file != null && file.existsSync()) image = FileImage(file);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 64,
              backgroundImage: image,
              child: image == null ? const Icon(Icons.person, size: 64) : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _choose,
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose photo'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _take,
              icon: const Icon(Icons.photo_camera),
              label: const Text('Take photo'),
            ),
          ],
        ),
      ),
    );
  }
}
