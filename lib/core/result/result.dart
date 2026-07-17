import '../error/failure.dart';

/// Tiny sealed `Result<T>` for use cases that don't want to throw.
sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) err,
  }) =>
      switch (this) {
        ResultOk<T>(:final value) => ok(value),
        ResultErr<T>(:final failure) => err(failure),
      };
}

class ResultOk<T> extends Result<T> {
  const ResultOk(this.value);
  final T value;
}

class ResultErr<T> extends Result<T> {
  const ResultErr(this.failure);
  final Failure failure;
}
