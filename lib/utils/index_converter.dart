class IndexConverter {
  static Map<String, double> convert(String index) {
    // Remove any non-numeric characters (like 'H' or 'B')
    String numericIndex = index.replaceAll(RegExp(r'[^0-9]'), '');

    if (numericIndex.length < 4) {
      return {"lat": 0.0, "lon": 0.0};
    }

    // Assignment formula:
    // firstTwo = int(index[0..1])  // e.g., 22 from 224245H
    // nextTwo  = int(index[2..3])  // e.g., 42 from 224245H
    // lat = 5  + (firstTwo / 10.0) // 5.0 .. 15.9
    // lon = 79 + (nextTwo  / 10.0) // 79.0 .. 89.9

    int firstTwo = int.tryParse(numericIndex.substring(0, 2)) ?? 0;
    int nextTwo = int.tryParse(numericIndex.substring(2, 4)) ?? 0;

    double lat = 5.0 + (firstTwo / 10.0);
    double lon = 79.0 + (nextTwo / 10.0);

    return {"lat": lat, "lon": lon};
  }

  static String formatIndex(String index) {
    return index.toUpperCase();
  }
}
