# GlobePulse(News App)

A Flutter news app powered by NewsAPI (newsapi.org). Browse top stories by
category, search any topic, read article details, and open the full story in
an in-app webview.

## Features

- Browse news by category (General, Technology, Sports, Business, Health, Entertainment, Science)
- Search for any topic with a validated search form
- Article details screen with a Hero image transition and a Stack title overlay
- Full article in an in-app WebView
- Loading, error, and retry states
- Implicit animations on category chips and content switching

## Tech

- `http` package for the NewsAPI REST API
- `FutureBuilder` for async UI states
- Named routes with data passed from the list to the details screen
- `flutter_dotenv` for the API key

## Setup

1. Install Flutter (SDK ^3.12.2).
2. Clone the repo:

   git clone https://github.com/Youssef-Elkhawas/news-app.git
   cd news-app

3. Get a free API key from https://newsapi.org, then create your `.env` file:
   copy `.env.example` and rename the copy to `.env`
   (on macOS/Linux: `cp .env.example .env`).

   Open `.env` and replace `your_api_key_here` with your real key.

4. Install dependencies and run:

   flutter pub get
   flutter run

> `.env` is git-ignored on purpose: never commit your real API key.
