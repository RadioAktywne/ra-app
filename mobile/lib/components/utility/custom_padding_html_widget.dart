import 'package:flutter/material.dart';
import 'package:radioaktywne/components/ra_html_widget.dart';

class CustomPaddingHtmlWidget extends StatelessWidget {
  const CustomPaddingHtmlWidget({
    super.key,
    required this.style,
    required this.htmlContent,
    this.padding,
  });

  final TextStyle style;
  final String htmlContent;
  final EdgeInsets? padding;

  static const _textPadding = EdgeInsets.symmetric(horizontal: 7);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? _textPadding,
      child: SelectionArea(
        child: DefaultTextStyle(
          style: style,
          child: RAHtmlWidget(htmlContent),
        ),
      ),
    );
  }
}
