---
name: endpoint
description: Add or change an API call - api path, remote or local data source, model, entity, repository, usecase and DI registration. Use for any data or domain layer task.
---

New resource with a screen: `python3 scripts/gen.py feature <module> <name>` creates entity, model and usecase, and adds the method to data source, repository, DI and router.
Reference: `modules/notifications/lib/src/data/` and `.../domain/`.

Order: `ApiPaths` → data source interface → `part` impl → model → repository interface → impl → usecase → DI → bloc.

## Domain (pure Dart, only `package:core/core.dart`)

- Entity: `class`, `Equatable`, `final` fields, no JSON.
- Usecase: plain `class` (mocktail cannot mock a `final class`), one `call`, field `_repo`. Bases: `UsecaseWithParams<T, P>`, `UsecaseWithoutParams<T>`.
- `final class GetOrdersParams` lives in the usecase file.
- Every async result is `ResultFuture<T>`; nothing to return: `ResultFuture<Unit>`.

## Data

- Parse defensively; a bad field must not crash the list:

```dart
factory fromMap(Map<String, dynamic> map) => OrderModel(id: '${map['id'] ?? ''}', title: map['title']?.toString() ?? '');
```

- Data source method: `fetchMethod` inside `try`. Copy the `on` chain from `notifications_remote_data_source_impl.dart` unchanged.
- Paths only in `<Module>ApiPaths`. Never build a path from user text; send values in `queryParameters` or `data`.
- Repository impl turns exceptions into values and never rethrows:

```dart
@override
ResultFuture<List<OrderEntity>> getOrders({required int page}) async {
  try {
    final result = await _remoteDataSource.getOrders(page: page);
    return Right(result);
  } on ServerException catch (error) {
    return Left(error.failure);
  } on Exception catch (error) {
    return Left(ServerFailure(message: error.toString()));
  }
}
```

## DI (`di/<module>_injection.dart`)

Keep the comment groups: data sources, repositories, usecases, interactors, widget factories, blocs.
Everything is `registerLazySingleton`; a bloc is `registerFactory`.

## Security

Money is an integer in minor units or a decimal string, never `double`. Tokens go to secure storage, never to Hive or logs.
Do not log request or response bodies with tokens, OTP, card or personal data.
