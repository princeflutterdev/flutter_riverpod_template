#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <feature_name>" >&2
  exit 1
fi

FEATURE="$1"

if [[ ! "$FEATURE" =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "Error: feature_name must be snake_case (lowercase letters, digits, underscores, starting with a letter)." >&2
  exit 1
fi

PASCAL="$(echo "$FEATURE" | awk -F'_' '{for (i=1; i<=NF; i++) printf toupper(substr($i,1,1)) substr($i,2)}')"
CAMEL="$(echo "$PASCAL" | awk '{printf tolower(substr($0,1,1)) substr($0,2)}')"
BASE_DIR="lib/features/${FEATURE}"

if [[ -d "$BASE_DIR" ]]; then
  echo "Error: feature directory '$BASE_DIR' already exists." >&2
  exit 1
fi

mkdir -p "${BASE_DIR}/data" "${BASE_DIR}/domain" "${BASE_DIR}/presentation"

cat <<EOF > "${BASE_DIR}/domain/${FEATURE}_model.dart"
import 'package:flutter/foundation.dart';

/// Immutable domain model for the ${FEATURE} feature.
@immutable
class ${PASCAL}Model {
  const ${PASCAL}Model({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;

  factory ${PASCAL}Model.fromJson(Map<String, dynamic> json) {
    return ${PASCAL}Model(
      id: json['id'] as String,
      title: json['title'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
    };
  }

  ${PASCAL}Model copyWith({
    String? id,
    String? title,
  }) {
    return ${PASCAL}Model(
      id: id ?? this.id,
      title: title ?? this.title,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ${PASCAL}Model && other.id == id && other.title == title;
  }

  @override
  int get hashCode => Object.hash(id, title);
}
EOF

cat <<EOF > "${BASE_DIR}/data/${FEATURE}_repository.dart"
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/${FEATURE}_model.dart';

part '${FEATURE}_repository.g.dart';

/// Repository for the ${FEATURE} feature.
class ${PASCAL}Repository {
  ${PASCAL}Repository(this._dio);

  // ignore: unused_field
  final Dio _dio;

  Future<List<${PASCAL}Model>> fetchItems() async {
    try {
      // TODO: Replace with live API call.
      return const <${PASCAL}Model>[];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

@riverpod
${PASCAL}Repository ${CAMEL}Repository(Ref ref) {
  return ${PASCAL}Repository(ref.watch(apiClientProvider));
}
EOF

cat <<EOF > "${BASE_DIR}/presentation/${FEATURE}_viewmodel.dart"
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/${FEATURE}_repository.dart';
import '../domain/${FEATURE}_model.dart';

part '${FEATURE}_viewmodel.g.dart';

@riverpod
class ${PASCAL}ViewModel extends _\$${PASCAL}ViewModel {
  @override
  Future<List<${PASCAL}Model>> build() {
    return ref.watch(${CAMEL}RepositoryProvider).fetchItems();
  }

  Future<void> refresh() async {
    final nextState = await AsyncValue.guard(
      () => ref.read(${CAMEL}RepositoryProvider).fetchItems(),
    );
    if (!ref.mounted) return;
    state = nextState;
  }
}
EOF

cat <<EOF > "${BASE_DIR}/presentation/${FEATURE}_screen.dart"
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '${FEATURE}_viewmodel.dart';

class ${PASCAL}Screen extends ConsumerWidget {
  const ${PASCAL}Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(${CAMEL}ViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('${PASCAL}')),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(${CAMEL}ViewModelProvider.notifier).refresh(),
        child: switch (stateAsync) {
          AsyncLoading() => const Center(child: CircularProgressIndicator()),
          AsyncError(:final error) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                Text(error.toString(), textAlign: TextAlign.center),
              ],
            ),
          AsyncData(:final value) => ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: value.length,
              itemBuilder: (context, index) {
                final item = value[index];
                return ListTile(title: Text(item.title));
              },
            ),
        },
      ),
    );
  }
}
EOF

echo "Created feature '${FEATURE}' in ${BASE_DIR}."
echo "Run: dart run build_runner build --delete-conflicting-outputs"
