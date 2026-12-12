import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/home_repository.dart';
import '../domain/item_model.dart';

part 'home_viewmodel.g.dart';

@riverpod
class HomeViewModel extends _$HomeViewModel {
  @override
  Future<List<ItemModel>> build() {
    return ref.watch(homeRepositoryProvider).fetchItems();
  }

  Future<void> refresh() async {
    final nextState = await AsyncValue.guard(
      () => ref.read(homeRepositoryProvider).fetchItems(),
    );
    if (!ref.mounted) return;
    state = nextState;
  }

  Future<void> toggleComplete(String id) async {
    final previousItems = state.value;
    if (previousItems == null) {
      return;
    }

    final updatedItems = [
      for (final item in previousItems)
        if (item.id == id)
          item.copyWith(isCompleted: !item.isCompleted)
        else
          item,
    ];

    state = AsyncValue.data(updatedItems);

    try {
      await ref.read(homeRepositoryProvider).toggleItem(id);
    } catch (error, stackTrace) {
      if (!ref.mounted) return;
      state = AsyncValue.data(previousItems);
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
