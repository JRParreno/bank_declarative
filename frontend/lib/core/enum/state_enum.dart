/// Enum for pageable state status
/// Used in BLoC states when dealing with PageData<T>
enum StateEnum {
  initial,
  loading,
  loadingMore,
  success,
  error,
  refreshing,
}

extension StateEnumExtension on StateEnum {
  bool get isLoading => this == StateEnum.loading || this == StateEnum.loadingMore;
  bool get isSuccess => this == StateEnum.success;
  bool get isError => this == StateEnum.error;
  bool get isRefreshing => this == StateEnum.refreshing;
}

