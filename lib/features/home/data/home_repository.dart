import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/item_model.dart';

part 'home_repository.g.dart';

/// Repository responsible for fetching and updating todos from JSONPlaceholder.
class HomeRepository {
  HomeRepository(this._dio);

  final Dio _dio;

  Future<List<ItemModel>> fetchItems({int limit = 20}) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/todos',
        queryParameters: <String, dynamic>{'_limit': limit},
      );
      final data = response.data ?? const <dynamic>[];
      return data
          .whereType<Map<String, dynamic>>()
          .map(ItemModel.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> toggleItem(String id, {required bool isCompleted}) async {
    try {
      await _dio.patch<Map<String, dynamic>>(
        '/todos/$id',
        data: <String, dynamic>{'completed': isCompleted},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

@riverpod
HomeRepository homeRepository(Ref ref) {
  return HomeRepository(ref.watch(apiClientProvider));
}
