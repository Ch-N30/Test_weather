import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/entities/city_entity.dart';
import 'bloc/city_list_bloc.dart';
import 'bloc/city_list_event.dart';
import 'bloc/city_list_state.dart';
import 'widgets/city_list_content.dart';
import 'widgets/city_search_field.dart';

class CityListScreen extends StatelessWidget {
  const CityListScreen({super.key, required this.onCitySelected});

  final void Function(BuildContext, CityEntity) onCitySelected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDF4FB),
      appBar: AppBar(title: const Text('Города')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const CitySearchField(),
            const SizedBox(height: 24),
            BlocBuilder<CityListBloc, CityListState>(
              buildWhen: (previous, current) =>
                  previous.cities != current.cities ||
                  previous.favoriteIds != current.favoriteIds,
              builder: (context, state) {
                final bloc = context.read<CityListBloc>();

                return CityListContent(
                  state: state,
                  onCitySelected: (city) => onCitySelected(context, city),
                  onFavoriteToggled: (id) => bloc.add(CityFavoriteToggled(id)),
                  onCityRemoved: (id) => bloc.add(CityRemoved(id)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
