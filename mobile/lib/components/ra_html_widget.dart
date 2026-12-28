import 'package:flutter/widgets.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:go_router/go_router.dart';
import 'package:html/dom.dart' as html;
import 'package:radioaktywne/components/ra_image.dart';
import 'package:radioaktywne/components/utility/ra_progress_indicator.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/pages/ra_error_page.dart';
import 'package:radioaktywne/ra_logger.dart';
import 'package:radioaktywne/resources/resources.dart';
import 'package:radioaktywne/router/ra_routes.dart';
import 'package:webview_flutter/webview_flutter.dart';

class RAHtmlWidget extends StatelessWidget {
  const RAHtmlWidget(this.htmlContent, {super.key, this.textStyle});

  final String htmlContent;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return HtmlWidget(
      htmlContent,
      textStyle: textStyle,
      customWidgetBuilder: (element) {
        if (element.localName == 'img') {
          final src = element.attributes['src'];
          return (src == null)
              ? const RAImageWidget.empty()
              : RAImageWidget(imageUrl: src);
        }

        if (element.localName == 'iframe') {
          final src = element.attributes['src'] ?? '';

          if (src.contains('radioaktywne.pl')) {
            return const SizedBox.shrink();
          }

          final uri = Uri.tryParse(src);
          final host = uri?.host.toLowerCase() ?? '';

          if (host == 'youtube.com' ||
              host.endsWith('.youtube.com') ||
              host == 'youtu.be' ||
              host == 'youtube-nocookie.com' ||
              host.endsWith('.youtube-nocookie.com')) {
            return _CustomYoutubeEmbedWidget(url: src);
          }
        }

        if (element.localName == 'blockquote' &&
            element.children.isNotEmpty &&
            element.children[0].localName == 'a') {
          return _CustomBlockQuote(element: element);
        }

        return null;
      },
    );
  }
}

class _CustomBlockQuote extends StatelessWidget {
  const _CustomBlockQuote({required this.element});

  final html.Element element;

  @override
  Widget build(BuildContext context) {
    final a = element.children[0];
    final url = Uri.parse(a.attributes['href'] ?? '');
    final slug =
        url.pathSegments.where((segment) => segment.isNotEmpty).lastOrNull;
    return GestureDetector(
      onTap: () => context.push(RaRoutes.articleSlug(slug!)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.colors.backgroundLightSecondary,
          border: Border(
            left: BorderSide(
              color: context.colors.backgroundDark,
              width: 5,
            ),
          ),
        ),
        padding: const EdgeInsets.all(5),
        child: Text(
          htmlUnescape.convert(a.innerHtml),
          style: context.textStyles.textParagraph,
          softWrap: true,
        ),
      ),
    );
  }
}

class _CustomYoutubeEmbedWidget extends StatefulWidget {
  const _CustomYoutubeEmbedWidget({required this.url});
  final String url;

  @override
  State<_CustomYoutubeEmbedWidget> createState() =>
      _CustomYoutubeEmbedWidgetState();
}

class _CustomYoutubeEmbedWidgetState extends State<_CustomYoutubeEmbedWidget> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  String get _appReferer => 'https://radioaktywne.pl';

  String? _extractVideoId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return null;
    }

    if (uri.host == 'youtu.be') {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }

    if (uri.pathSegments.contains('embed')) {
      final index = uri.pathSegments.indexOf('embed');
      if (index + 1 < uri.pathSegments.length) {
        return uri.pathSegments[index + 1];
      }
    }

    if (uri.pathSegments.contains('shorts')) {
      final index = uri.pathSegments.indexOf('shorts');
      if (index + 1 < uri.pathSegments.length) {
        return uri.pathSegments[index + 1];
      }
    }

    return uri.queryParameters['v'];
  }

  Future<void> _initializeWebView() async {
    final videoId = _extractVideoId(widget.url);

    if (videoId == null || videoId.isEmpty) {
      setState(() {
        _error = true;
        _loading = false;
      });
      return;
    }

    _controller = WebViewController();
    await Future.wait(
      [
        _controller.setJavaScriptMode(JavaScriptMode.unrestricted),
        _controller.setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              if (mounted) {
                setState(() => _loading = false);
              }
            },
            onWebResourceError: (error) {
              RALogger.warn('YouTube WebView error: ${error.description}');
            },
          ),
        ),
      ],
    );

    await _controller.loadRequest(
      Uri.https(
        'www.youtube.com',
        '/embed/$videoId',
        {'playsinline': 1, 'rel': 0}.valuesToString(),
      ),
      headers: {'Referer': _appReferer},
    );
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: _error
          ? const RaErrorPage()
          : Stack(
              children: [
                WebViewWidget(controller: _controller),
                if (_loading) const RaProgressIndicator(),
              ],
            ),
    );
  }
}
