# Technical Debt

## Top Items

1. **Syntax error in main.dart** - `ColorScheme.fromSeed` missing `ColorScheme` prefix (line 31)
2. **Syntax error in main.dart** - `MainAxisAlignment.center` missing `MainAxisAlignment` prefix (line 105)
3. **No state management solution** - Currently using basic StatefulWidget; consider Riverpod/Bloc for scaling
4. **No routing** - Single page app; will need navigation for additional screens
5. **No tests beyond smoke test** - Only one basic widget test exists
