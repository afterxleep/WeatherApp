---
title: "Demo Login Flow"
description: "Documents the demo-only launch login and its validation behavior."
keywords: ["demo login", "WeatherAppApp", "DemoLoginState", "authentication"]
topics: ["app-flow", "demo"]
category: "architecture"
filePatterns: ["WeatherApp/App/WeatherAppApp.swift", "WeatherApp/Models/City.swift", "WeatherAppTests/CityTests.swift"]
---

# Demo Login Flow

The app launches into `DemoLoginView` from `WeatherAppApp` on every fresh process launch. It intentionally does not persist authentication or contact an authentication service.

`DemoLoginState` starts with `demo@weather.app` and `forecast`. It accepts any syntactically valid, non-empty email and non-empty password; validation failures stay inline on the login view. A successful submission sets `isAuthenticated` and transitions to `MainWeatherView`.

Focused contract coverage lives in `WeatherAppTests/CityTests.swift`.
