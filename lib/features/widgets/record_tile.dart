import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/health_record.dart';
import '../providers/health_provider.dart';
import '../screens/add_edit_page.dart';

class RecordTile extends StatelessWidget {
  final HealthRecord record;

  const RecordTile({
    super.key,
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HealthProvider>(context, listen: false);

    // Clean date formatting
    final dateDisplay =
        DateFormat('MMM dd, yyyy').format(DateTime.parse(record.date));

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const Icon(
          Icons.directions_walk,
          color: Colors.black54,
          size: 32,
        ),
        title: Text(dateDisplay),
        subtitle: Text(
          '${record.steps} steps  •  '
          '${record.calories} kcal  •  '
          '${record.water} ml',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'edit') {
              // Navigate → edit page
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddEditPage(editRecord: record),
                ),
              );

              // Reload after returning
              provider.loadAll();
            }

            if (value == 'delete') {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete Record'),
                  content: const Text(
                    'Are you sure you want to delete this record?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                provider.deleteRecord(record.id!);
              }
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'edit',
              child: Text('Edit'),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }
}
