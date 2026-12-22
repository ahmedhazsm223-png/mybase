/// All API paths in one place. Change a path here, not in many files.
abstract final class ApiEndpoints {
  // Shop (fake server only: example/shop/data/fake/)
  static const products = '/products';
  static const product = '/products/{id}'; // {id} comes from params.toPath()

  // Add your app's paths here:
  // static const login = '/auth/login';
  // static String productReviews(int id) => '/products/$id/reviews';
}
