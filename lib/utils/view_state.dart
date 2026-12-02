// ===== VIEW STATE =====
enum ViewState { initial, loading, loaded, error, empty }

extension ViewStateX on ViewState {
  bool get isLoading => this == ViewState.loading;
  bool get isLoaded => this == ViewState.loaded;
  bool get hasError => this == ViewState.error;
  bool get isEmpty => this == ViewState.empty;
}
