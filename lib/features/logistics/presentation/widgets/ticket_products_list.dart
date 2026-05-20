import 'package:flutter/material.dart';

import 'package:bonilla_portal/features/logistics/domain/logistics_product.dart';

class TicketProductsList extends StatelessWidget {
  const TicketProductsList({
    super.key,
    required this.products,
  });

  final List<LogisticsProduct> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Text('Sin productos registrados.');
    }
    return Column(
      children: [
        for (final product in products)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(product.name ?? product.description ?? 'Producto'),
            subtitle: Text(product.code ?? ''),
            trailing: Text(
              '${product.quantity ?? '-'} ${product.unit ?? ''}'.trim(),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}
