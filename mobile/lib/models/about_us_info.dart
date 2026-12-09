/// Information about us.
class AboutUsInfo {
  /// Creates an empty [AboutUsInfo] object.
  AboutUsInfo.empty()
      : title = '',
        content = '';

  /// Creates a [AboutUsInfo] object from a given Json map.
  AboutUsInfo.fromJson(Map<String, dynamic> jsonData)
      : title = jsonData['title']['rendered'] as String,
        content = jsonData['content']['rendered'] as String;

  final String content;
  final String title;

  bool get isNotEmpty => content != '';

  @override
  String toString() {
    return '''
    O nas {
      title: `$title`,
      content: `$content`,
    }
    ''';
  }
}
