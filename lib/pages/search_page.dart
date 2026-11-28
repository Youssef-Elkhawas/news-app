import 'package:flutter/material.dart';
import 'package:news_app/models/news_model.dart';
import 'package:news_app/services/fetch_news_service.dart';
import 'package:news_app/widgets/custom_loading_widget.dart';
import 'package:news_app/widgets/news_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController searchController = TextEditingController();
  final FetchNewsService fetchNewsService = FetchNewsService();

  Future<List<NewsModel>>? searchFuture;
  String lastQuery = "";

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void runSearch() {
    final String query = searchController.text.trim();
    setState(() {
      lastQuery = query;
      searchFuture = fetchNewsService.newsList(category: query);
    });
  }

  void onSubmit() {
    if (!formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Type at least 3 characters to search")),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    runSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: const Color(0xFFF8FAFC),
        surfaceTintColor: const Color(0xFF2563EB),
        title: const Text(
          "Search News",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A8A),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Form(
                key: formKey,
                child: TextFormField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onFieldSubmitted: (value) => onSubmit(),
                  decoration: InputDecoration(
                    hintText: "Search for news...",
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    final String text = value?.trim() ?? "";
                    if (text.isEmpty) {
                      return "Please type something to search";
                    }
                    if (text.length < 3) {
                      return "Type at least 3 characters";
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    "Search",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(child: buildResults()),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildResults() {
    if (searchFuture == null) {
      return const Center(
        child: Text(
          "Search for any topic to see results",
          style: TextStyle(fontSize: 14, color: Color(0xFF475569)),
        ),
      );
    }

    return FutureBuilder<List<NewsModel>>(
      future: searchFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CustomLoadingWidget();
        }
        if (snapshot.hasError) {
          return buildMessage("Something went wrong. Please try again.");
        }
        final List<NewsModel> results = snapshot.data ?? [];
        if (results.isEmpty) {
          return buildMessage('No results for "$lastQuery"');
        }
        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            return NewsCard(newsModel: results[index]);
          },
        );
      },
    );
  }

  Widget buildMessage(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: runSearch,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text("Retry"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
