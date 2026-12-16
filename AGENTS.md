# Sporto API Integration Guide

Every new Flutter API integration in this repository—whether it is an **action/form API**, a **single-object detail API**, a **non-paginated list API**, or a **paginated list API**—MUST follow this 4-layer architecture:

`api_constants.dart` → `UserApis` (`ApiHelper`) → `<Feature>Provider` (registered in `main.dart`) → Screen (`context.watch` / `context.read`)

**Mandatory Rules for All AI Agents & Developers:**
1. **Never bypass the layers.** Screens and widgets must NEVER call `http`, `ApiHelper`, or raw endpoint strings directly. Always route requests through `UserApis` and `<Feature>Provider`.
2. **Use pagination iff the API supports it.** Inspect the API request/response first:
   - If the API accepts `page` / `per_page` or returns pagination metadata (`last_page`, `current_page`, `next_page_url`, `meta`), implement **Paginated List** handling (`isRefresh`, `hasMore`, `isFetchingMore`, `ScrollController`, pull-to-refresh).
   - If the API returns a flat array/object without pagination, implement **Normal List / Object** handling (no `page` param, no infinite scroll listener).
3. **Keep security & logging strict.** Keep API debug logging inside `ApiHelper` only. Redact private fields and never log or persist OTPs, auth tokens, passwords, or payment secrets in provider state.
4. **No dummy fallbacks.** Never display hardcoded placeholder values when API fields are missing; render the actual API data or an explicit empty/`No data` UI state.
5. **Verify changes.** Add mocked HTTP tests where appropriate and run static analysis (`flutter analyze`) after edits.

---

## Step 1: Declare Endpoint Paths (`lib/core/apiServices/api_constants.dart`)

Define `apiBaseUrl` once (`https://app.spotoapp.in/api/v1/user/`) and declare relative endpoint constants (or static path helpers for IDs) in `lib/core/apiServices/api_constants.dart`:

```dart
// Action / Object
const SEND_OTP = 'send-otp';

// List / Detail with dynamic IDs
const TOURNAMENTS = 'tournaments';
String tournamentDetailPath(int id) => '$TOURNAMENTS/$id';
```

- Never hardcode `https://...` in providers or screens; always use relative paths appended to `apiBaseUrl` by `ApiHelper`.

---

## Step 2: Implement API Methods in `UserApis` (`lib/core/apiServices/user_api.dart`)

Add endpoint methods inside `UserApis` calling `ApiHelper` (`getTypeGet`, `getTypePostJson`, `getTypePutJson`, `getTypeDelete`, `userRequest`):

```dart
// 1. Action / Single-Object POST (example: Login send-otp)
getSendOtp(Map<String, dynamic> params) async {
  var response = await ApiHelper().getTypePostJson(SEND_OTP, params);
  return response;
}

// 2. Single-Object GET
getTournamentDetail(int id) async {
  var response = await ApiHelper().getTypeGet(tournamentDetailPath(id));
  return response;
}

// 3. Non-Paginated List GET
Future<dynamic> getSports() => ApiHelper().getTypeGet(GET_SPORTS, withStatus: true);

// 4. Paginated List GET (use `_query` helper for query params)
getTournaments(Map<String, dynamic> params) async {
  var response = await ApiHelper().getTypeGet(
    _query('tournaments', Map<String, Object?>.from(params)),
  );
  return response;
}

// 5. Paginated List POST (e.g. `referee-booking/list` accepting `page` / `per_page`)
getPaginatedPost(Map<String, dynamic> params) async {
  var response = await ApiHelper().getTypePostJson(ENDPOINT_CONST, params);
  return response;
}
```

- `ApiHelper` automatically prepends `apiBaseUrl`, adds `Accept`/`Content-Type: application/json`, attaches `Authorization: Bearer <authToken>` from `GetStorage` (`storage.read('authToken')`), handles `401` session expiration, and converts `SocketException`/errors to `{'error': ...}`.

---

## Step 3: Manage State, Errors & Pagination in a Provider (`lib/screens/<feature>/providers/<feature>_provider.dart`)

Create a `ChangeNotifier` (modeled on `AuthProvider` in `lib/screens/auth/providers/auth_provider.dart` and `HomeProvider` in `lib/screens/home/providers/home_provider.dart`).

### Standard State & Response Handling (Required in All Providers)
- Private state with public getters:
  - `bool _isLoading = false;` → `bool get isLoading => _isLoading;`
  - `String? _errorMessage;` → `String? get errorMessage => _errorMessage;`
  - `String? _successMessage;` → `String? get successMessage => _successMessage;`
- Helpers calling `notifyListeners()`: `_setLoading(bool value)` and `clearMessages()`.
- **Exact 4-branch response handling inside `try / catch`:**
  1. `response != null && response['error'] != null` → `_errorMessage = response['error'].toString();` → return `false` / stop.
  2. `response != null && response['success'] == true` → set `_successMessage = response['message']?.toString();` and update state from `response['data']` → return `true`.
  3. Else (API failure/validation) → extract first validation error from `response['errors']` (Map of field lists or strings), falling back to `response['message']`, set `_errorMessage` → return `false`.
  4. `catch (e)` → `_errorMessage = 'An unexpected error occurred: $e';` → return `false`.

### Pattern A: Action / Single-Object API (based on `AuthProvider.sendOtp`)
Use for mutations (`POST`/`PUT`/`DELETE`) or fetching one object (`GET .../id`):

```dart
String? _sessionKey;
String? get sessionKey => _sessionKey;

Future<bool> sendOtp({
  required String mobileNumber,
  required String countryCode,
}) async {
  _setLoading(true);
  clearMessages();

  try {
    final params = {
      'mobile_number': mobileNumber,
      'country_code': countryCode,
    };
    final response = await UserApis().getSendOtp(params);

    if (response != null && response['error'] != null) {
      _errorMessage = response['error'].toString();
      _setLoading(false);
      return false;
    }

    if (response != null && response['success'] == true) {
      _successMessage = response['message']?.toString() ?? 'Success.';
      _sessionKey = response['data']?['session_key']?.toString();
      _setLoading(false);
      return true;
    }

    _errorMessage = _extractErrorMessage(response, fallback: 'Request failed.');
    _setLoading(false);
    return false;
  } catch (e) {
    _errorMessage = 'An unexpected error occurred: $e';
    _setLoading(false);
    return false;
  }
}
```

- For single-object detail fetches (e.g., `fetchDetail(int id)`), reset stale `_detail = null` before loading, assign parsed `response['data']` (map or typed model) on success, and clear loading in `finally`.

### Pattern B: Non-Paginated List API
Use when the API returns all items in one response (no `page` / `last_page` / `next_page_url` / `meta`):

```dart
List<Map<String, dynamic>> _items = [];
List<Map<String, dynamic>> get items => _items;

Future<void> fetchItems() async {
  _setLoading(true);
  clearMessages();

  try {
    final response = await UserApis().getSports();
    if (response != null && response['error'] != null) {
      _errorMessage = response['error'].toString();
    } else if (response != null && response['success'] == true) {
      final raw = response['data'];
      final list = raw is List
          ? raw
          : (raw is Map ? (raw['items'] ?? raw['data'] ?? []) : []);
      _items = [
        for (final item in list)
          if (item is Map) Map<String, dynamic>.from(item),
      ];
    } else {
      _errorMessage = _extractErrorMessage(response, fallback: 'Failed to load items.');
    }
  } catch (e) {
    _errorMessage = 'An unexpected error occurred: $e';
  } finally {
    _setLoading(false);
  }
}
```

### Pattern C: Paginated List API
Use whenever the API supports `page` / `per_page` or returns pagination metadata (`last_page`, `current_page`, `next_page_url`, or `meta`):

```dart
List<Map<String, dynamic>> _items = [];
List<Map<String, dynamic>> get items => _items;

int _currentPage = 1;
int _lastPage = 1;
int _requestToken = 0;
bool _isFetchingMore = false;

bool get isFetchingMore => _isFetchingMore;
bool get hasMore => _currentPage <= _lastPage;

void _setFetchingMore(bool value) {
  _isFetchingMore = value;
  notifyListeners();
}

Future<void> fetchItems({
  bool isRefresh = false,
  bool clearBeforeFetch = false,
  String search = '',
}) async {
  if (isRefresh) {
    _requestToken++;
    _currentPage = 1;
    _lastPage = 1;
    _isFetchingMore = false;
    if (clearBeforeFetch) _items = [];
    _setLoading(true);
  } else {
    if (!hasMore || _isLoading || _isFetchingMore) return;
    _setFetchingMore(true);
  }

  clearMessages();
  final token = _requestToken;
  final page = _currentPage;

  try {
    final response = await UserApis().getTournaments({
      'page': page,
      'per_page': 20,
      if (search.trim().isNotEmpty) 'search': search.trim(),
    });
    if (token != _requestToken) return; // Discard stale filter/refresh response.

    if (response != null && response['error'] != null) {
      _errorMessage = response['error'].toString();
    } else if (response != null && response['success'] == true) {
      final raw = response['data'];
      List<dynamic> list = const [];
      int parsedLastPage = page;

      if (raw is List) {
        list = raw;
      } else if (raw is Map) {
        list = (raw['data'] ?? raw['items'] ?? const []) as List<dynamic>;
        final meta = raw['meta'] is Map ? raw['meta'] as Map : response['meta'];
        parsedLastPage = int.tryParse(
              (raw['last_page'] ?? meta?['last_page'])?.toString() ?? '',
            ) ??
            (raw['next_page_url'] != null ? page + 1 : page);
      }

      final parsed = [
        for (final e in list)
          if (e is Map) Map<String, dynamic>.from(e),
      ];

      if (isRefresh) {
        _items = parsed;
      } else {
        final seenIds = _items.map((e) => e['id']?.toString()).whereType<String>().toSet();
        _items.addAll(
          parsed.where((e) {
            final id = e['id']?.toString();
            return id == null || seenIds.add(id);
          }),
        );
      }
      _lastPage = parsedLastPage;
      _currentPage = page + 1;
    } else {
      _errorMessage = _extractErrorMessage(response, fallback: 'Failed to load items.');
    }
  } catch (e) {
    if (token == _requestToken) {
      _errorMessage = 'An unexpected error occurred: $e';
    }
  } finally {
    if (token == _requestToken) {
      if (isRefresh) {
        _setLoading(false);
      } else {
        _setFetchingMore(false);
      }
    }
  }
}
```

- Shared `_extractErrorMessage(dynamic response, {required String fallback})`:
  - Check `response?['errors']` (if `Map` and non-empty, return first non-empty string in `errors.values.first`, whether it is a `List` or scalar) → fallback to `response?['message']` → fallback to `fallback`.

### Register Provider in `lib/main.dart`
Always register every feature provider in `MultiProvider`:

```dart
ChangeNotifierProvider(create: (_) => FeatureProvider()),
```

---

## Step 4: Connect Provider in the Screen (`lib/screens/<feature>/<screen>.dart`)

### 4A. Watch State & Trigger Actions (Form / Object Screen, e.g., `LoginScreen`)
- **In `build()`:** Watch provider state for loading UI:
  ```dart
  final authProvider = context.watch<AuthProvider>();
  // Pass authProvider.isLoading to submit button / loader.
  ```
- **In action handler:** Validate inputs, call with `context.read`, guard `mounted`, and handle result:
  ```dart
  final authProvider = context.read<AuthProvider>();
  final success = await authProvider.sendOtp(
    mobileNumber: _phoneController.text.trim(),
    countryCode: '+91',
  );
  if (!mounted) return;
  if (success) {
    // Show authProvider.successMessage and navigate.
  } else {
    // Show authProvider.errorMessage.
  }
  ```

### 4B. Trigger Initial Load & Handle List States (Paginated & Non-Paginated Screens, e.g., `TournamentsListScreen`)
- **In `initState()`:** Trigger initial fetch after first frame:
  ```dart
  WidgetsBinding.instance.addPostFrameCallback((_) {
    context.read<FeatureProvider>().fetchItems(isRefresh: true);
  });
  ```
  - **Only if paginated:** Attach a `ScrollController` listener:
    ```dart
    void _onScroll() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        final provider = context.read<FeatureProvider>();
        if (!provider.isLoading && !provider.isFetchingMore && provider.hasMore) {
          provider.fetchItems(isRefresh: false);
        }
      }
    }
    ```
- **In `build()`:** Watch with `context.watch<FeatureProvider>()` (or `Consumer<FeatureProvider>`) and handle all 4 UI states cleanly:
  1. **Initial Loading (`provider.isLoading && provider.items.isEmpty`):** centered `CircularProgressIndicator`.
  2. **Error (`provider.errorMessage != null && provider.items.isEmpty`):** error text + Retry button calling `fetchItems(isRefresh: true)`.
  3. **Empty (`provider.items.isEmpty`):** empty message inside `RefreshIndicator` + `ListView(physics: AlwaysScrollableScrollPhysics())`.
  4. **Data Loaded:** `RefreshIndicator(onRefresh: () => provider.fetchItems(isRefresh: true))` wrapping `ListView.builder`:
     - **If paginated:** pass `controller: _scrollController` and `itemCount: items.length + (provider.isFetchingMore ? 1 : 0)`, rendering a bottom `CircularProgressIndicator` at `index == items.length`.
     - **If non-paginated:** pass `itemCount: items.length` directly with no scroll listener or bottom loader.
