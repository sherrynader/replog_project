/// The state shared by every list Notifier: the items, whether they are
/// loading, and a short error message when something went wrong.
class ListState<T> {
  const ListState({this.items = const [], this.isLoading = false, this.error});

  final List<T> items;
  final bool isLoading;
  final String? error;
}
