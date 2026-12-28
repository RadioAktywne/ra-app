import 'package:flutter/material.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/article_info.dart';
import 'package:radioaktywne/pages/templates/ra_page_template.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';

/// Page displaying a single article.
class ArticlePage extends StatelessWidget {
  const ArticlePage({
    super.key,
    required this.handle,
  });

  final ArticleHandle handle;

  @override
  Widget build(BuildContext context) {
    return RaPageTemplate(
      onFetch: handle.fetch,
      itemBuilder: (article) => RaPageTemplateItem(
        imagePath: article.imagePath,
        title: article.title,
        content: article.content,
      ),
    );
  }
}

sealed class ArticleHandle {
  const ArticleHandle();

  factory ArticleHandle.fromPathId(String param) {
    final parsed = int.tryParse(param);
    return parsed != null ? ArticleId(id: parsed) : ArticleSlug(slug: param);
  }

  Future<Article> fetch();
}

class ArticleId extends ArticleHandle {
  const ArticleId({required this.id});
  final int id;

  @override
  Future<Article> fetch() => fetchRAModel<Article>(
        Uri.https(
          RaApi.baseUrl,
          RaApi.endpoints.post(id),
          {'_embed': true}.valuesToString(),
        ),
        ArticleFactory(),
      );
}

class ArticleSlug extends ArticleHandle {
  const ArticleSlug({required this.slug});
  final String slug;

  @override
  Future<Article> fetch() async {
    final list = await fetchRAModelList<Article>(
      Uri.https(
        RaApi.baseUrl,
        RaApi.endpoints.posts,
        {'slug': slug, '_embed': true}.valuesToString(),
      ),
      ArticleFactory(),
    );
    return list.first;
  }
}
