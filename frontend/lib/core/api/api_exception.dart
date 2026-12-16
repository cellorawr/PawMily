/// Error dari backend atau jaringan, dengan pesan yang siap ditampilkan.
class ApiException implements Exception {
  ApiException(this.message, {this.status, this.errors = const {}});

  final String message;

  /// Kode HTTP; null bila server tidak terjangkau.
  final int? status;

  /// Error per kolom dari validasi Laravel (422): {'email': ['...']}.
  final Map<String, List<String>> errors;

  bool get isUnauthorized => status == 401;
  bool get isNetwork => status == null;

  /// Pesan error pertama untuk satu kolom, bila ada.
  String? field(String name) {
    final list = errors[name];
    return (list == null || list.isEmpty) ? null : list.first;
  }

  @override
  String toString() => message;
}
