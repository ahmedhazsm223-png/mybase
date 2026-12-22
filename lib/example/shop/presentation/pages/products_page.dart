// STEP 9: SCREEN
// Search, category chips and sort change the cubit's filters (→ GET query).
// Tap a product: details (GET one), change price (PATCH), delete (DELETE).
// The + button adds a product (POST).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mybase/example/shop/domain/entities/product.dart';
import 'package:mybase/example/shop/domain/params/products_params.dart';
import 'package:mybase/example/shop/presentation/cubit/products_cubit.dart';
import 'package:mybase/mybase.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) => AppBlocProvider(
    create: (_) => ProductsCubit()..load(),
    child: const _ProductsView(),
  );
}

class _ProductsView extends StatefulWidget {
  const _ProductsView();

  @override
  State<_ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<_ProductsView> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  ProductsCubit get _cubit => context.read<ProductsCubit>();

  /// Waits until the user stops typing, then searches once.
  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(400.ms, () => _cubit.setSearch(text));
  }

  /// Shows the server's message ("Product added") or the error.
  void _report(Result<Object?> r) {
    if (!mounted) return;
    context.showMessage(r.message ?? 'Done', error: !r.isOk);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAdd(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: PageFrame(
        maxWidth: 900,
        child: Column(
          children: [
            AppSpacing.lg.h,
            AppTextField(
              hint: 'Search products…',
              icon: Icons.search,
              onChanged: _onSearch,
            ),
            AppSpacing.md.h,
            _Filters(
              category: _cubit.category,
              sort: _cubit.sort,
              onCategory: (c) => setState(() => _cubit.setCategory(c)),
              onSort: (s) => setState(() => _cubit.setSort(s)),
            ),
            AppSpacing.sm.h,
            AppBlocBuilder<ProductsCubit, ProductsState>(
              builder:
                  (context, state) => state.when(
                    initial: () => const SizedBox(),
                    loading: () => const CircularProgressIndicator().center(),
                    failure:
                        (message) =>
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppText(message, color: context.colors.error),
                                // Typed error: only "no internet / slow / server
                                // down" gets a Try again button.
                                if (state is ProductsFailure &&
                                    state.canRetry) ...[
                                  AppSpacing.md.h,
                                  AppButton(
                                    'Try again',
                                    icon: Icons.refresh,
                                    onPressed: _cubit.load,
                                  ),
                                ],
                              ],
                            ).center(),
                    success:
                        (products) =>
                            products.isEmpty
                                ? const AppText.caption(
                                  'No products found.',
                                ).center()
                                : _list(products),
                  ),
            ).expanded(),
          ],
        ),
      ),
    );
  }

  /// The list + a footer: "loading more" while there are more pages.
  Widget _list(List<Product> products) {
    final cubit = _cubit;
    final total = cubit.pagination?.total;
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: products.length + 1,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        if (i < products.length) {
          return _ProductTile(
            product: products[i],
            onTap: () => _openDetails(context, products[i]),
          );
        }
        // Footer. Reaching it loads the next page.
        if (cubit.hasMore) {
          WidgetsBinding.instance.addPostFrameCallback((_) => cubit.loadMore());
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child:
              AppText.caption(
                'Showing ${products.length}${total == null ? '' : ' of $total'}',
              ).center(),
        );
      },
    );
  }

  // ── Details: GET one, then PATCH price or DELETE ──

  Future<void> _openDetails(BuildContext context, Product tapped) async {
    final cubit = _cubit;
    final r = await cubit.details(tapped);
    if (!context.mounted) return;
    final product = r.valueOrNull;
    if (product == null) return _report(r);

    final price = TextEditingController(text: product.price.toStringAsFixed(0));
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder:
          (sheet) => Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg + MediaQuery.viewInsetsOf(sheet).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText.title(product.name),
                AppSpacing.xs.h,
                AppText.caption(
                  '${product.category.label} · '
                  '${product.inStock ? 'In stock' : 'Out of stock'}'
                  ' · id ${product.id}',
                ),
                AppSpacing.lg.h,
                AppTextField(
                  controller: price,
                  label: 'Price (EGP)',
                  icon: Icons.sell_outlined,
                  keyboardType: TextInputType.number,
                ),
                AppSpacing.md.h,
                AppButton(
                  'Save price',
                  icon: Icons.check,
                  onPressed: () async {
                    final value = double.tryParse(price.text.trim()) ?? 0;
                    final r = await cubit.updatePrice(product, value);
                    if (r.isOk && sheet.mounted) Navigator.pop(sheet);
                    _report(r);
                  },
                ),
                AppSpacing.sm.h,
                AppButton.danger(
                  'Delete',
                  icon: Icons.delete_outline,
                  onPressed: () async {
                    final r = await cubit.delete(product);
                    if (r.isOk && sheet.mounted) Navigator.pop(sheet);
                    _report(r);
                  },
                ),
              ],
            ),
          ),
    );
    price.dispose();
  }

  // ── Add: POST ──

  Future<void> _openAdd(BuildContext context) async {
    final cubit = _cubit;
    final name = TextEditingController();
    final price = TextEditingController();
    var category = cubit.category ?? ProductCategory.pizza;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder:
          (sheet) => StatefulBuilder(
            builder:
                (sheet, setSheet) => Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg + MediaQuery.viewInsetsOf(sheet).bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppText.title('New product'),
                      AppSpacing.lg.h,
                      AppTextField(
                        controller: name,
                        label: 'Name',
                        icon: Icons.fastfood_outlined,
                      ),
                      AppSpacing.md.h,
                      AppTextField(
                        controller: price,
                        label: 'Price (EGP)',
                        icon: Icons.sell_outlined,
                        keyboardType: TextInputType.number,
                      ),
                      AppSpacing.md.h,
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          for (final c in ProductCategory.values)
                            ChoiceChip(
                              label: Text(c.label),
                              selected: c == category,
                              onSelected: (_) => setSheet(() => category = c),
                            ),
                        ],
                      ),
                      AppSpacing.lg.h,
                      AppButton(
                        'Add product',
                        icon: Icons.add,
                        onPressed: () async {
                          final r = await cubit.add(
                            name: name.text,
                            price: double.tryParse(price.text.trim()) ?? 0,
                            category: category,
                          );
                          if (r.isOk && sheet.mounted) {
                            Navigator.pop(sheet);
                          }
                          _report(r);
                        },
                      ),
                    ],
                  ),
                ),
          ),
    );
    name.dispose();
    price.dispose();
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.category,
    required this.sort,
    required this.onCategory,
    required this.onSort,
  });

  final ProductCategory? category;
  final ProductSort sort;
  final ValueChanged<ProductCategory?> onCategory;
  final ValueChanged<ProductSort> onSort;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final c in [null, ...ProductCategory.values])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                child: ChoiceChip(
                  label: Text(c?.label ?? 'All'),
                  selected: c == category,
                  onSelected: (_) => onCategory(c),
                ),
              ),
          ],
        ),
      ).expanded(),
      PopupMenuButton<ProductSort>(
        tooltip: 'Sort',
        icon: const Icon(Icons.sort),
        initialValue: sort,
        onSelected: onSort,
        itemBuilder:
            (_) => const [
              PopupMenuItem(value: ProductSort.name, child: Text('By name')),
              PopupMenuItem(value: ProductSort.price, child: Text('By price')),
            ],
      ),
    ],
  );
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  IconData get _icon => switch (product.category) {
    ProductCategory.pizza => Icons.local_pizza_outlined,
    ProductCategory.burgers => Icons.lunch_dining_outlined,
    ProductCategory.drinks => Icons.local_drink_outlined,
    ProductCategory.desserts => Icons.cake_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: c.primaryContainer,
        child: Icon(_icon, color: c.onPrimaryContainer),
      ),
      title: AppText.subtitle(product.name, maxLines: 1),
      subtitle: AppText.caption(
        product.inStock
            ? product.category.label
            : '${product.category.label} · Out of stock',
      ),
      trailing: AppText.label('${product.price.toStringAsFixed(0)} EGP'),
    );
  }
}
