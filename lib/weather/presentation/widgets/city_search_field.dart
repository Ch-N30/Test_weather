import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/city_entity.dart';
import '../../domain/find_cities_use_case.dart';
import '../../domain/weather_repository.dart';

class CitySearchField extends StatefulWidget {
  const CitySearchField({
    super.key,
    required this.findCities,
    required this.addedCityIds,
    required this.onSelected,
    this.initialQuery = '',
  });

  final FindCitiesUseCase findCities;
  final Set<int> addedCityIds;
  final ValueChanged<CityEntity> onSelected;
  final String initialQuery;

  @override
  State<CitySearchField> createState() => _CitySearchFieldState();
}

class _CitySearchFieldState extends State<CitySearchField> {
  late final TextEditingController _controller;
  Timer? _debounce;
  int _requestId = 0;

  String _query = '';
  bool _isLoading = false;
  String? _error;
  List<CityEntity> _results = [];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    if (widget.initialQuery.trim().isNotEmpty) {
      _onChanged(widget.initialQuery);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    final requestId = ++_requestId;

    setState(() {
      _query = query;
      _results = [];
      _error = null;
      _isLoading = query.length >= 2;
    });

    if (query.length < 2) return;

    // Не отправляем запрос на каждую введённую букву.
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _search(query, requestId);
    });
  }

  Future<void> _search(String query, int requestId) async {
    try {
      final results = await widget.findCities(query);

      // Пользователь мог изменить запрос, пока сервер отвечал.
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _results = results;
        _isLoading = false;
      });
    } on WeatherFailure catch (failure) {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _isLoading = false;
        _error = switch (failure) {
          WeatherFailure.cityNotFound => null,
          WeatherFailure.invalidApiKey => 'Неверный API-ключ',
          WeatherFailure.requestLimit => 'Лимит запросов исчерпан',
          WeatherFailure.connection => 'Проверьте интернет',
          WeatherFailure.invalidData => 'Некорректный ответ сервера',
          WeatherFailure.unavailable => 'Поиск временно недоступен',
        };
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _isLoading = false;
        _error = 'Не удалось найти города';
      });
    }
  }

  void _select(CityEntity city) {
    if (widget.addedCityIds.contains(city.id)) return;

    _controller.clear();
    _onChanged('');
    FocusScope.of(context).unfocus();
    widget.onSelected(city);
  }

  @override
  Widget build(BuildContext context) {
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
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Очистить поиск',
                    onPressed: () {
                      _controller.clear();
                      _onChanged('');
                    },
                    icon: const Icon(Icons.close),
                  ),
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        if (_query.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(top: 4),
            clipBehavior: Clip.antiAlias,
            child: _buildSuggestions(),
          ),
      ],
    );
  }

  Widget _buildSuggestions() {
    if (_query.length < 2) {
      return _message('Введите минимум 2 символа');
    }
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) return _message(_error!);
    if (_results.isEmpty) return _message('Города не найдены');

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 240),
      child: ListView.builder(
        primary: false,
        shrinkWrap: true,
        itemCount: _results.length,
        itemBuilder: (context, index) {
          final city = _results[index];
          final isAdded = widget.addedCityIds.contains(city.id);

          return ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(city.name),
            subtitle: city.country.isEmpty ? null : Text(city.country),
            trailing: isAdded
                ? const Icon(Icons.check)
                : Text('${city.temperature.round()}°'),
            enabled: !isAdded,
            onTap: isAdded ? null : () => _select(city),
          );
        },
      ),
    );
  }

  Widget _message(String text) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: Text(text)),
    );
  }
}
