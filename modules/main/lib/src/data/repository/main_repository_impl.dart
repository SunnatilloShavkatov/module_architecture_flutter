import 'package:main/src/data/datasource/main_local_data_source.dart';
import 'package:main/src/data/datasource/main_remote_data_source.dart';
import 'package:main/src/domain/repository/main_repository.dart';

final class MainRepositoryImpl implements MainRepository {
  const new(this._remoteDataSource, this._localDataSource);

  final MainLocalDataSource _localDataSource;
  final MainRemoteDataSource _remoteDataSource;
}
