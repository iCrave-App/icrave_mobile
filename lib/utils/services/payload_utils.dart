Map<String, dynamic> convertFromNestedPayload(Map<String, dynamic> format1, {String prefix = ''}) {
  Map<String, dynamic> format2 = {};

  format1.forEach((key, value) {
    if (value is Map<String, dynamic>) {
      Map<String, dynamic> nestedFormat2 = convertFromNestedPayload(
        value,
        prefix: '$prefix$key.',
      );
      format2.addAll(nestedFormat2);
    } else {
      format2['$prefix$key'] = value.toString();
    }
  });

  return format2;
}
