import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:news_app/models/news_model.dart';
import 'package:news_app/routes/app_routes.dart';

class DetailsPage extends StatefulWidget {
  const DetailsPage({super.key, required this.newsModel});

  final NewsModel newsModel;

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController entranceController;
  late final CurvedAnimation entranceCurve;
  late final Animation<double> fadeAnimation;
  late final Animation<Offset> slideAnimation;

  @override
  void initState() {
    super.initState();
    entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    entranceCurve = CurvedAnimation(
      parent: entranceController,
      curve: Curves.easeOutCubic,
    );
    fadeAnimation = Tween<double>(begin: 0, end: 1).animate(entranceCurve);
    slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(entranceCurve);
    entranceController.forward();
  }

  @override
  void dispose() {
    entranceCurve.dispose();
    entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NewsModel newsModel = widget.newsModel;
    final String date = newsModel.publishedAt != null
        ? DateFormat(
            "yyyy/MM/dd, hh:mm a",
          ).format(DateTime.parse(newsModel.publishedAt!))
        : "unknown date";
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Details", style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: newsModel.url,
              child: Material(
                type: MaterialType.transparency,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      Image.network(
                        newsModel.imgURL,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        headers: const {
                          'User-Agent':
                              'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            color: Colors.grey.shade300,
                            child: const Icon(
                              Icons.image_not_supported,
                              size: 48,
                            ),
                          );
                        },
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black87],
                            ),
                          ),
                          child: Text(
                            newsModel.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FadeTransition(
              opacity: fadeAnimation,
              child: SlideTransition(
                position: slideAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.create_rounded, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            newsModel.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        const Icon(Icons.calendar_month_rounded, size: 16),
                        const SizedBox(width: 4),
                        Text(date, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                    const Divider(height: 24),
                    Text(
                      newsModel.description.isEmpty
                          ? "No description available."
                          : newsModel.description,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.webview,
                            arguments: newsModel,
                          );
                        },
                        icon: const Icon(Icons.open_in_browser),
                        label: const Text("Read full article"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
