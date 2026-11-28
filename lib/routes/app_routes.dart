import 'package:flutter/material.dart';
import 'package:news_app/models/news_model.dart';
import 'package:news_app/pages/details_page.dart';
import 'package:news_app/pages/webview.dart';

class AppRoutes {
  static const String details = '/details';
  static const String webview = '/webview';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case details:
        final news = settings.arguments as NewsModel;
        return MaterialPageRoute(
          builder: (_) => DetailsPage(newsModel: news),
          settings: settings,
        );
      case webview:
        final news = settings.arguments as NewsModel;
        return MaterialPageRoute(
          builder: (_) => NewsWebView(url: news.url, title: news.title),
          settings: settings,
        );
    }
    return null;
  }
}
