🌤️ Flutter Weather App

A comprehensive multi-page mobile application built with Flutter that retrieves and displays real-time weather data using the OpenWeatherMap API. This project demonstrates REST API integration, State Management using Provider, local data persistence, and responsive UI design.

📱 App Description

This application allows users to search for weather conditions in any city worldwide. It provides detailed meteorological data including temperature, humidity, wind speed, and sunrise/sunset times. Users can also save their favorite cities for quick access and customize the temperature units (Celsius/Fahrenheit) through a dedicated settings screen.

✨ Features

City Search: Search for any city to get instant weather details.

Real-time Weather Data:

Current Temperature

Weather Condition (Description & Icon)

Feels Like Temperature

Humidity & Wind Speed

Sunrise & Sunset Times (Local time)

Favorites System: Save frequently visited cities to a "Favorites" list using local storage.

Settings: Toggle between Metric (°C) and Imperial (°F) units.

Error Handling: User-friendly messages for invalid city names or network issues.

State Management: Efficient state handling using the Provider package.

Persistence: Saves user preferences (Units) and Favorite cities using SharedPreferences.

🛠️ Setup Steps

Follow these steps to run the project locally:

Prerequisites:

Flutter SDK installed (version 3.0.0 or higher).

Dart SDK.

An IDE (VS Code or Android Studio).

Install Dependencies:

flutter pub get


API Key Configuration:

Get a free API Key from OpenWeatherMap.

Open lib/main.dart.

put your API key.

Run the App:

flutter run


📡 API Usage

This app uses the OpenWeatherMap Current Weather Data API.


Method: GET

Parameters Used:

q: City name (e.g., "London").

appid: Your unique API Key.

units: metric (Celsius) or imperial (Fahrenheit).
