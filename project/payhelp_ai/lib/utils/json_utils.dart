Map<String, String> flattenJson(Map<String, dynamic> nestedJson, [String prefix = '']) {
  final result = <String, String>{};

  nestedJson.forEach((key, value) {
    final newKey = prefix.isEmpty ? key : '$prefix.$key';

    if (value is Map) {
      result.addAll(flattenJson(Map<String, dynamic>.from(value), newKey));
    } else if (value is List) {
      result[newKey] = value.join(', ');
    } else {
      result[newKey] = value.toString();
    }
  });

  return result;
}

