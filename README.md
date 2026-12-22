# mybase

A clean, reusable **Flutter base** for starting new apps fast.
It holds the core layer every app needs (network, errors, state, DI, widgets)
plus one full example feature (**Shop**) built the real way.

![Flutter](https://img.shields.io/badge/Flutter-3.29-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.7-0175C2?logo=dart)
![Architecture](https://img.shields.io/badge/Architecture-Clean-green)
![State](https://img.shields.io/badge/State-Cubit-blueviolet)

## Why

Every new app needs the same things: an API client, error handling,
loading/success/failure states, pagination, token refresh…
`mybase` has them ready, so a new feature is just **model + params + endpoints + cubit + page**.

## Architecture

```
Page ──▶ Cubit ──▶ UseCase(Params) ──▶ Repository ──▶ Endpoint ──▶ ApiService ──▶ Dio
 ▲         │                                                             │
 └─ State ◀┘◀──────────────────── Result<T>  (Ok / Err(Failure)) ◀────────┘
```

| Layer | Folder | Job |
|---|---|---|
| Presentation | `presentation/` | Page + Cubit + its own state file (Initial, Loading, Success, Failure) |
| Domain | `domain/` | Entities, Params, repository interfaces, use cases (business rules) |
| Data | `data/` | Models (JSON), endpoints, repository implementations |
| Core | `lib/core/` | Shared base used by every feature |

## What the core gives you

**Network**
- **One-line endpoints**: `static final products = Endpoint.get(ApiEndpoints.products, as: ApiAs.list(ProductModel.fromJson));`
- **Params build the request**: `toQuery()` for GET, `toJson()` for the body, `toPath()` fills `/products/{id}`
- **Wrapped answers**: reads `{status, message, data, meta}` and gives you `r.message` and `r.pagination`
- **Pagination**: understands `current_page / last_page / per_page / total` (and camelCase), with `hasMore` and `nextPage`
- **Token refresh on 401**: many failed requests share **one** refresh, then retry automatically
- **Fake data**: any endpoint can answer from a fake server (`forceFake`), so the UI works before the backend exists
- **Cache** per endpoint (`cacheFor: const Duration(minutes: 5)`)

**Typed errors** instead of strings

| Failure | When | `canRetry` |
|---|---|---|
| `NetworkFailure` | no internet | ✅ |
| `TimeoutFailure` | server too slow | ✅ |
| `ServerFailure` | 500+ | ✅ |
| `UnauthorizedFailure` | 401 | |
| `ForbiddenFailure` | 403 | |
| `NotFoundFailure` | 404 | |
| `ValidationFailure` | 422, with `firstError('email')` | |

**State**: `BaseCubit`, `BaseBloc`, `DataCubit`, and one sealed state file per cubit.

**Packages behind adapters**: only `lib/core/packages/` imports packages
(Dio, secure storage, Firebase, maps, notifications, media, video…).
`core/di/services.dart` picks the implementations, so swapping a package touches one file.

**UI helpers**: `AppText`, `AppButton`, `AppTextField`, `AppGlassContainer`,
spacing (`AppSpacing.md.h`), responsive helpers, and context / string / date extensions.

## Example feature: Shop

`lib/example/shop/` is a full feature with a **fake server**: search, category filter,
sort, infinite scroll, details, add, change price and delete. Every request is
logged like a real API call:

```
Search "pizza"      → GET    /products?category=pizza&search=pizza&sort=price&page=1&per_page=5
Scroll to the end   → GET    /products?…&page=2
Add a product       → POST   /products      {"title": …, "price_egp": …, "category": …}
Change a price      → PATCH  /products/3    {"price_egp": 99}
Delete              → DELETE /products/3
```

When the real backend is ready, remove `forceFake` and `fakeJson` in `data/shop_api.dart`. Nothing else changes.
Its [README](lib/example/shop/README.md) shows the files in reading order.

## Usage

```dart
// main.dart
await Services.init(apiBaseUrl: 'https://api.example.com');

ApiService.setTokenRefresh(
  refresh: () async =>
      (await AuthApi.refresh(RefreshParams(refreshToken))).valueOrNull?.accessToken,
  onExpired: () => router.go('/login'),
);
```

```dart
// in a cubit
final r = await _getProducts(const GetProductsParams(category: 'pizza'));
r.when(
  ok: (list) => emit(ProductsSuccess(list, pagination: r.pagination)),
  err: (f) => emit(ProductsFailure(f)), // f.canRetry → show "Try again"
);
```

## New feature in 5 steps

1. Copy `lib/example/shop/` and rename it
2. Change the entity and the model (JSON names)
3. Change the params and add the paths in `core/network/api_endpoints.dart`
4. Write the endpoints (one line each) and the use cases
5. Build the cubit states and the page

## Run

```bash
flutter pub get
flutter run
```

Google Maps (optional): put `MAPS_API_KEY=your_key` in `android/local.properties`.
That file is git-ignored, so the key is never in the code.

## Author

**Ahmed Hazem**, Flutter Developer · [GitHub](https://github.com/ahmedhazsm223-png)
