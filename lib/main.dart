import 'package:flutter/material.dart';
import 'package:mybase/example/shop/presentation/pages/products_page.dart';
import 'package:mybase/mybase.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // true = every ApiDataSource returns its fake data (no backend needed).
  // The Shop always uses its fake server (forceFake: true).
  ApiConfig.useFakeData = false;
  await Services.init(apiBaseUrl: 'https://api.example.com');
  runApp(const MyBaseApp());
}

class MyBaseApp extends StatelessWidget {
  const MyBaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness b) => ThemeData(
      colorSchemeSeed: const Color(0xFF3D5AFE),
      brightness: b,
      useMaterial3: true,
    );
    return MaterialApp(
      title: 'My Base',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: Scaffold(
        appBar: AppBar(title: const AppText.title('Shop')),
        body: const ProductsPage(),
      ),
    );
  }
}
