import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/city.dart';

class DestinationCarousel extends StatefulWidget {
  const DestinationCarousel({
    super.key,
    required this.cities,
    required this.selected,
    required this.onSelect,
    this.loadImages = true,
  });
  final List<City> cities;
  final String? selected;
  final ValueChanged<String> onSelect;
  final bool loadImages;

  @override
  State<DestinationCarousel> createState() => _DestinationCarouselState();
}

class _DestinationCarouselState extends State<DestinationCarousel> {
  late final PageController _controller = PageController(viewportFraction: .83);
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _fallback() => const ColoredBox(
    color: Color(0xFFD6EBF2),
    child: Center(
      child: Icon(Icons.location_city, color: Color(0xFF307B93), size: 56),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (widget.cities.isEmpty) {
      return const Text('No destination illustrations available.');
    }
    return SizedBox(
      height: 190,
      child: PageView.builder(
        controller: _controller,
        padEnds: false,
        itemCount: widget.cities.length,
        itemBuilder: (context, index) {
          final city = widget.cities[index];
          final selected = city.name == widget.selected;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: InkWell(
                key: ValueKey('destination-${city.name}'),
                onTap: () => widget.onSelect(city.name),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: !widget.loadImages
                          ? _fallback()
                          : city.imageUrl.path.toLowerCase().endsWith('.svg')
                          ? SvgPicture.network(
                              city.imageUrl.toString(),
                              fit: BoxFit.cover,
                              placeholderBuilder: (_) => _fallback(),
                              errorBuilder: (_, _, _) => _fallback(),
                            )
                          : Image.network(
                              city.imageUrl.toString(),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _fallback(),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              city.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 17,
                              ),
                            ),
                          ),
                          Icon(
                            selected ? Icons.check_circle : Icons.arrow_forward,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
