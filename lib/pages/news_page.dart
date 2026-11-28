import 'package:flutter/material.dart';
import 'package:news_app/models/news_model.dart';
import 'package:news_app/services/fetch_news_service.dart';
import 'package:news_app/widgets/category_card.dart';
import 'package:news_app/widgets/custom_loading_widget.dart';
import 'package:news_app/widgets/error_view.dart';
import 'package:news_app/widgets/news_card.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  static const List<String> categories = [
    "All",
    "General",
    "Technology",
    "Sports",
    "Business",
    "Health",
    "Entertainment",
    "Science",
  ];
  String currentCategory = "all";

  final FetchNewsService newsService = FetchNewsService();
  late Future<List<NewsModel>> newsFuture;

  @override
  void initState() {
    super.initState();
    newsFuture = newsService.newsList(category: currentCategory);
  }

  void loadNews(String category) {
    setState(() {
      currentCategory = category;
      newsFuture = newsService.newsList(category: category);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Color(0xFFF8FAFC),
        surfaceTintColor: Color(0xFF2563EB),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Globe",
              style: TextStyle(fontSize: 24, color: Color(0xFF1E3A8A)),
            ),
            Text(
              "Pulse",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Color(0xFFF97316),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 50,
                child: ListView.builder(
                  itemCount: categories.length,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        loadNews(categories[index]);
                      },
                      child: CategoryCard(
                        categoryName: categories[index],
                        isSelected:
                            currentCategory.toLowerCase() ==
                            categories[index].toLowerCase(),
                      ),
                    );
                  },
                ),
              ),
              Divider(thickness: 0.65, indent: 30, endIndent: 30),
              Expanded(
                child: FutureBuilder<List<NewsModel>>(
                  future: newsFuture,
                  builder: (context, snapshot) {
                    Widget content;

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      content = const CustomLoadingWidget(
                        key: ValueKey("loading"),
                      );
                    } else if (snapshot.hasError) {
                      content = ErrorView(
                        key: const ValueKey("error"),
                        message: snapshot.error.toString(),
                        onRetry: () => loadNews(currentCategory),
                      );
                    } else {
                      final List<NewsModel> newsList = snapshot.data ?? [];
                      if (newsList.isEmpty) {
                        content = const Center(
                          key: ValueKey("empty"),
                          child: Text(
                            "No news in this category",
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF475569),
                            ),
                          ),
                        );
                      } else {
                        content = ListView.builder(
                          key: ValueKey("list-$currentCategory"),
                          itemCount: newsList.length,
                          itemBuilder: (context, index) {
                            return NewsCard(newsModel: newsList[index]);
                          },
                        );
                      }
                    }

                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: content,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
