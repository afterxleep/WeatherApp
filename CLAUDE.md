# WeatherApp

## Demo login

The app launches into a demo login screen. There is no authentication backend and no stored credential.

Use `demo@weather.app` (the prefilled email) with `demo` as the password. Any syntactically valid email and any non-empty password passes validation — the password is never compared against a value.

Known issue (accepted, demo-only): submitting does not actually reach the forecast. `DemoLoginView` holds its own `@State` copy of `DemoLoginState`, so `submit()` sets `isAuthenticated` on the copy while the parent's `loginState` stays `false`, and `onAuthenticated()` only logs. Runtime validation is therefore limited to the login screen itself.

See [doc-bot/demo-login-flow.md](doc-bot/demo-login-flow.md) for the full flow.

## Validation

Validate changes by running the app through FlowDeck automation, not by building alone — see the demo login note above for how to get past the launch screen.
