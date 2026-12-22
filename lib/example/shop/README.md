# Shop: a full feature with a FAKE server

Built exactly like a feature that talks to a real API, but every endpoint
has `forceFake: true`, so the answers come from `data/fake/products_fake_server.dart`
(data kept in memory). Nothing goes to the internet.

Every answer is **wrapped**: `{"status", "message", "data", "meta"}`.
The kit checks `status`, parses only `data`, and keeps `r.message`
(shown in the snackbar) and `r.pagination` (used for "load more").

When the real backend is ready, delete `forceFake` and `fakeJson:` in
`data/shop_api.dart`. **Nothing else changes.**

Read in this order:

| Step | File | Job |
|---|---|---|
| 1 | `domain/entities/product.dart` | **Entity**: a product in the app |
| 2 | `data/models/product_model.dart` | **Model**: product ↔ JSON (server names differ!) |
| 3 | `domain/params/products_params.dart` | **Params**: query (GET), body (POST / PATCH), {id} |
| 4 | `data/fake/products_fake_server.dart` | **Fake server**: reads query / body / id like a real one |
| 5 | `data/shop_api.dart` | **Endpoints**: one line each |
| 6 | `domain/repositories/…` + `data/repositories/…` | **Repository** |
| 7 | `domain/usecases/products_usecases.dart` | **Use cases**: the shop's rules |
| 8 | `presentation/cubit/products_cubit.dart` + `products_state.dart` | **Cubit** (filters + actions) and **its states**: Initial, Loading, Success (+ pagination), Failure |
| 9 | `presentation/pages/products_page.dart` | **Screen** |

What each action sends (look at the logs in the debug console):

```
Search "pizza" in Pizza  → GET    /products?category=pizza&search=pizza&sort=price&page=1&per_page=5
Scroll to the end        → GET    /products?…&page=2
Open a product           → GET    /products/3
Add a product            → POST   /products        {"title": ..., "price_egp": ..., "category": ...}
Change a price           → PATCH  /products/3      {"price_egp": 99}
Delete                   → DELETE /products/3
```
