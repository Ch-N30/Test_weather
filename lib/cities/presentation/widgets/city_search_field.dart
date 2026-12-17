import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/city_entity.dart';
import '../bloc/city_list_bloc.dart';
import '../bloc/city_list_event.dart';
import '../bloc/city_list_state.dart';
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
      text: context.read<CityListBloc>().state.search.query,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    context.read<CityListBloc>().add(CitySearchChanged(value));
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  void _select(CityEntity city) {
    _controller.clear();
    FocusScope.of(context).unfocus();
    context.read<CityListBloc>().add(CityAdded(city));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CityListBloc, CityListState>(
      buildWhen: (previous, current) =>
          previous.search != current.search ||
          previous.cities != current.cities,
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
                suffixIcon: state.search.query.isEmpty
                    ? null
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
            if (state.search.query.isNotEmpty)
              CitySearchSuggestions(
                search: state.search,
                addedCityIds: state.addedCityIds,
                onSelected: _select,
              ),
          ],
        );
      },
    );
  }
}
