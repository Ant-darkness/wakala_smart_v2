import 'package:flutter/material.dart';

import '../../domain/entities/sync_status.dart';

class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({
    required this.status,
    required this.isOnline,
    super.key,
  });

  final SyncStatus status;
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = _statusPresentation();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  (String, Color, IconData) _statusPresentation() {
    if (!isOnline) {
      return ('Hakuna internet', Colors.orange, Icons.cloud_off_outlined);
    }

    switch (status) {
      case SyncStatus.running:
        return ('Inasawazisha...', Colors.blue, Icons.sync);
      case SyncStatus.success:
        return ('Imesawazishwa', Colors.green, Icons.cloud_done_outlined);
      case SyncStatus.failed:
        return ('Sync imeshindwa', Colors.red, Icons.error_outline);
      case SyncStatus.pending:
        return ('Inasubiri sync', Colors.orange, Icons.schedule);
      case SyncStatus.acknowledged:
        return (
          'Imepokelewa na server',
          Colors.green,
          Icons.check_circle_outline,
        );
      case SyncStatus.rejected:
        return ('Imekataliwa na server', Colors.red, Icons.cancel_outlined);
      case SyncStatus.conflict:
        return (
          'Kuna mgongano',
          Colors.deepOrange,
          Icons.warning_amber_outlined,
        );
      case SyncStatus.idle:
        return ('Tayari kusawazisha', Colors.grey, Icons.cloud_queue_outlined);
    }
  }
}
