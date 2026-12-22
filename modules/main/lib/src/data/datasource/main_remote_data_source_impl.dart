part of 'main_remote_data_source.dart';

final class MainRemoteDataSourceImpl implements MainRemoteDataSource {
  const new(this._networkProvider);

  final NetworkProvider _networkProvider;
}
