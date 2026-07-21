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

`DemoLoginState` starts with the email prefilled to `demo@weather.app` and the password empty. It accepts any syntactically valid email and any non-empty password — the password is never compared against a stored value, so there is no real credential. For manual and automated runs, use `demo@weather.app` / `demo`. Validation failures stay inline on the login view.

Submission does not currently reach `MainWeatherView`. `DemoLoginView` takes `DemoLoginState` by value into its own `@State` (changed from a `@Binding` in commit 7e2fb18), so `submit()` sets `isAuthenticated` on the view's private copy while `WeatherAppApp.loginState` stays `false`; the `onAuthenticated` callback only logs. This is accepted for the demo — the login screen is as far as a runtime pass can go.

The card applies `.accessibilityElement(children: .contain)` before its own identifier so `login.emailField`, `login.passwordField`, and `login.submit` stay individually addressable; without it the container identifier shadows every descendant and UI automation can only match by label.

Focused contract coverage lives in `WeatherAppTests/CityTests.swift`.
