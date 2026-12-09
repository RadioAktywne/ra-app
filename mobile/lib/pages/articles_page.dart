import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:radioaktywne/components/utility/lazy_loaded_grid_view.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/article_info.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';
import 'package:radioaktywne/router/ra_routes.dart';

/// Allows browsing articles.
class ArticlesPage extends StatelessWidget {
  const ArticlesPage({
    super.key,
    this.perPage = 16,
  });

  final int perPage;

  @override
  Widget build(BuildContext context) {
    return LazyLoadedGridView(
      fetchPage: (page) => fetchRAModelList<Article>(
        Uri.https(
          RaApi.baseUrl,
          RaApi.endpoints.posts,
          {
            '_embed': true,
            'page': page,
            'per_page': perPage,
          }.valuesToString(),
        ),
        ArticleFactory(),
      ),
      itemBuilder: (article) => LazyLoadedGridViewItem(
        title: article.title,
        thumbnailPath: article.thumbnailPath,
      ),
      onItemTap: (article, index) =>
          context.push(RaRoutes.articleId(article.id)),
    );
  }
}
