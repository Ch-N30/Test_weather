import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/bloc/city_list_bloc.dart';
import '../../domain/bloc/city_list_event.dart';
import '../../domain/bloc/city_search_bloc.dart';
import '../../domain/bloc/city_search_event.dart';
import '../../domain/bloc/city_search_state.dart';
import '../../domain/entities/city_entity.dart';
import 'city_search_suggestions.dart';

class CitySearchField extends StatefulWidget {
  const CitySearchField({super.key});

  @override
  State<CitySearchField> createState() => _CitySearchFieldState();
}

class _CitySearchFieldState extends State<CitySearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<CitySearchBloc>().state.query,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    context.read<CitySearchBloc>().add(CitySearchChanged(value));
  }

  void _locate() {
    FocusScope.of(context).unfocus();
    _controller.clear();
    context.read<CitySearchBloc>().add(const NearbyCityRequested());
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  void _select(CityEntity city) {
    _clear();
    FocusScope.of(context).unfocus();
    context.read<CityListBloc>().add(CityAdded(city));
  }

  @override
  Widget build(BuildContext context) {
    final addedCityIds = context.select(
      (CityListBloc bloc) => bloc.state.addedCityIds,
    );
    return BlocBuilder<CitySearchBloc, CitySearchState>(
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Найти город',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: state.query.isEmpty && !state.byLocation
                    ? IconButton(
                        tooltip: 'Найти город по геолокации',
                        onPressed: _locate,
                        icon: const Icon(Icons.my_location),
                      )
                    : IconButton(
                        tooltip: 'Очистить поиск',
                        onPressed: _clear,
                        icon: const Icon(Icons.close),
                      ),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            if (state.query.isNotEmpty || state.byLocation)
              CitySearchSuggestions(
                search: state,
                addedCityIds: addedCityIds,
                onSelected: _select,
              ),
          ],
        );
      },
    );
  }
}
