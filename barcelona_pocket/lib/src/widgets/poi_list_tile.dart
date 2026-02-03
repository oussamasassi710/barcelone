import 'package:flutter/material.dart';
import '../data/database.dart';

class PoiListTile extends StatelessWidget {
  const PoiListTile({super.key, required this.poi, required this.onTap});

  final Poi poi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(poi.name),
      subtitle: Text(
        poi.kinds.replaceAll(',', ', '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}