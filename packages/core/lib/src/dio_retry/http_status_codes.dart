part of 'retry_interceptor.dart';

const Set<int> retryAbleStatuses = <int>{502, 599, 522};

bool isRetryAble(int statusCode) => retryAbleStatuses.contains(statusCode);
