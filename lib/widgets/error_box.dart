import 'package:flutter/material.dart';

import '../core/api_exception.dart';

class ErrorBox extends StatelessWidget {
  const ErrorBox({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final api = ApiException.from(error);
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: colors.errorContainer, borderRadius: BorderRadius.circular(12)),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: colors.onErrorContainer),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.error_outline, color: colors.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(child: Text(api.message, style: const TextStyle(fontWeight: FontWeight.w600))),
          ]),
          for (final detail in api.details)
            Padding(padding: const EdgeInsets.only(left: 32, top: 4), child: Text('• $detail')),
        ]),
      ),
    );
  }
}
