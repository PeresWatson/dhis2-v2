abstract class Result<T> {
  const Result();

  R map<R>({
    required R Function(T data) onSuccess,
    required R Function(Exception error) onFailure,
  });

  T? getOrNull();
}

class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);

  @override
  R map<R>({
    required R Function(T data) onSuccess,
    required R Function(Exception error) onFailure,
  }) =>
      onSuccess(data);

  @override
  T? getOrNull() => data;
}

class Failure<T> extends Result<T> {
  final Exception exception;

  const Failure(this.exception);

  @override
  R map<R>({
    required R Function(T data) onSuccess,
    required R Function(Exception error) onFailure,
  }) =>
      onFailure(exception);

  @override
  T? getOrNull() => null;
}
