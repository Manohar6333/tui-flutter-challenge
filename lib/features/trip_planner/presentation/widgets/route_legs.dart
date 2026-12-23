import 'package:material_ui/material_ui.dart';

import '../../domain/entities/route_result.dart';

class RouteLegs extends StatelessWidget {
  const RouteLegs({super.key, required this.route});
  final RouteResult route;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cheapest route',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Total price: ${route.totalPrice}',
              key: const ValueKey('total-price'),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${route.legs.length} ${route.legs.length == 1 ? 'flight' : 'flights'}',
            ),
            const Divider(height: 24),
            if (route.legs.isEmpty)
              const Text(
                'Departure and destination are the same. No flight is needed.',
              ),
            for (final (index, leg) in route.legs.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(radius: 15, child: Text('${index + 1}')),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            leg.from,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text('→ ${leg.to}'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      leg.price.toString(),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
