import 'package:flutter/material.dart';
import '../models/material_item.dart';

class MaterialListItemWidget extends StatelessWidget {
  final MaterialItem material;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const MaterialListItemWidget({
    super.key,
    required this.material,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final costText = material.cost != null
        ? '\$${material.cost!.toStringAsFixed(2)}'
        : 'No cost';
    final vendorText = material.vendor != null ? '(${material.vendor})' : '';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(material.item),
        subtitle: Text('$costText $vendorText'.trim()),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit, size: 20),
                onPressed: onEdit,
                tooltip: 'Edit',
              ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                onPressed: onDelete,
                tooltip: 'Delete',
              ),
          ],
        ),
      ),
    );
  }
}
