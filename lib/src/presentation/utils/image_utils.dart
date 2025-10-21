List<String> getProductImageURLs(List<String> result) {
  final List<String> urls = [];
  final richTextList = result.where((item) => item.isNotEmpty).toList();
  for (var item in richTextList) {
    final rawUrl = item;
    if (rawUrl.isNotEmpty) {
      if (rawUrl.startsWith('https://drive.google.com/file/d/')) {
        try {
          final uri = Uri.parse(rawUrl);
          if (uri.pathSegments.length > 2 &&
              uri.pathSegments[0] == 'file' &&
              uri.pathSegments[1] == 'd') {
            urls.add(
              'https://lh3.googleusercontent.com/d/${uri.pathSegments[2]}?authuser=0',
            );
          }
        } catch (e) {
          /* ignore */
        }
      } else if (rawUrl.startsWith('http')) {
        urls.add(rawUrl);
      }
    }
  }
  return urls;
}
