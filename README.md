# mybase

My Flutter base: the core layer plus one full example (Shop).

## What is inside
- `lib/core/` – the base: network (Endpoint, ApiDataSource, ApiService), Result + typed Failures,
  token refresh, pagination, BaseCubit, Params, UseCase, DI (Services), extensions, packages, theme.
- `lib/widgets/` – AppText, AppButton, AppTextField, AppGlassContainer.
- `lib/example/shop/` – one feature built the full way (see its README).
- `lib/mybase.dart` – one import for everything: `import 'package:mybase/mybase.dart';`

## Flow
Page → Cubit (+ its own state file) → UseCase(Params) → Repository → Endpoint → ApiService → Dio

## New feature
Copy `lib/example/shop/`, rename it, and change the model, params and endpoints.
