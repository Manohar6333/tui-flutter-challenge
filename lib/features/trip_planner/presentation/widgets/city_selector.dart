import 'package:material_ui/material_ui.dart';

class CitySelector extends StatelessWidget {
  const CitySelector({
    super.key,
    required this.label,
    required this.value,
    required this.cities,
    required this.onSelected,
    required this.icon,
  });
  final String label;
  final String? value;
  final List<String> cities;
  final ValueChanged<String> onSelected;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label city',
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final city = await showModalBottomSheet<String>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) =>
              _CitySearch(label: label, cities: cities, selected: value),
        );
        if (city != null && context.mounted) onSelected(city);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: const Icon(Icons.expand_more),
          border: const OutlineInputBorder(),
        ),
        child: Text(
          value ?? 'Select city',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ),
  );
}

class _CitySearch extends StatefulWidget {
  const _CitySearch({
    required this.label,
    required this.cities,
    required this.selected,
  });
  final String label;
  final List<String> cities;
  final String? selected;
  @override
  State<_CitySearch> createState() => _CitySearchState();
}

class _CitySearchState extends State<_CitySearch> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final suggestions = widget.cities
        .where(
          (city) => city.toLowerCase().contains(_query.trim().toLowerCase()),
        )
        .toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: 440,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Select ${widget.label.toLowerCase()}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search cities',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (text) => setState(() => _query = text),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: suggestions.isEmpty
                    ? const Center(child: Text('No matching cities'))
                    : ListView.builder(
                        itemCount: suggestions.length,
                        itemBuilder: (context, index) {
                          final city = suggestions[index];
                          return ListTile(
                            title: Text(city),
                            selected: city == widget.selected,
                            trailing: city == widget.selected
                                ? const Icon(Icons.check)
                                : null,
                            onTap: () => Navigator.pop(context, city),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
