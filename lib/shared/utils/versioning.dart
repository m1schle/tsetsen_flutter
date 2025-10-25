/// Өгөгдсөн 2 version-г харьцуулах үйлдэл хийнэ
/// Returns -1 if a < b, 0 if equal, 1 if a > b.
/// Accepts "v1.2.3" or "1.2.3" (any prefix non-digits are ignored).
int compareSemver(String a, String b) {

  List<int> parse(String s) {
    final cleaned = s.trim().replaceAll(RegExp(r'^[^\d]+'), ''); // drop leading non-digits (e.g. 'v')
    
    final parts = cleaned.split('.');
    return [
      if (parts.isNotEmpty) int.tryParse(parts[0]) ?? 0 else 0,
      if (parts.length > 1) int.tryParse(parts[1]) ?? 0 else 0,
      if (parts.length > 2) int.tryParse(parts[2]) ?? 0 else 0,
    ];
  }

  final localVersion = parse(a);
  final apiVersion = parse(b);
  for (var i = 0; i < 3; i++) {
    if (localVersion[i] < apiVersion[i]) return -1;
    if (localVersion[i] > apiVersion[i]) return 1;
  }
  
  return 0;
}
