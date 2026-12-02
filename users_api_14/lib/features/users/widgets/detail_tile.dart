import 'package:flutter/material.dart';

class DetailTile extends StatelessWidget {
  const DetailTile(
    this.icon,
    this.label,
    this.value, {
    super.key,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    subtitle: Text(value),
    onTap: onTap,
  );
}
