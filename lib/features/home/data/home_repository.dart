import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/item_model.dart';

part 'home_repository.g.dart';

/// Repository responsible for fetching and mutating home items.
class HomeRepository {
  HomeRepository(this._dio);

  // ignore: unused_field
  final Dio _dio;

  final List<ItemModel> _items = <ItemModel>[
    const ItemModel(
      id: '1',
      title: 'Review architecture',
      subtitle: 'Feature-first MVVM with Riverpod 3',
      isCompleted: true,
    ),
    const ItemModel(
      id: '2',
      title: 'Configure API endpoints',
      subtitle: 'Set API_BASE_URL via --dart-define',
    ),
    const ItemModel(
      id: '3',
      title: 'Build your first feature',
      subtitle: 'Run scripts/create_feature.sh <feature_name>',
    ),
  ];

  Future<List<ItemModel>> fetchItems() async {
    try {
      // TODO: Replace with live GET /items endpoint.
      // final response = await _dio.get<List<dynamic>>('/items');
      // return response.data!
      //     .cast<Map<String, dynamic>>()
      //     .map(ItemModel.fromJson)
      //     .toList();

      await Future<void>.delayed(const Duration(milliseconds: 250));
      return List<ItemModel>.unmodifiable(_items);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> toggleItem(String id) async {
    try {
      // TODO: Replace with live PATCH /items/$id endpoint.
      // await _dio.patch<void>('/items/$id/toggle');

      await Future<void>.delayed(const Duration(milliseconds: 150));
      final index = _items.indexWhere((item) => item.id == id);
      if (index == -1) {
        throw const ApiException(message: 'Item not found.', statusCode: 404);
      }
      final current = _items[index];
      _items[index] = current.copyWith(isCompleted: !current.isCompleted);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

@riverpod
HomeRepository homeRepository(Ref ref) {
  return HomeRepository(ref.watch(apiClientProvider));
}
