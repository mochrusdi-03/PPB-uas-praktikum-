import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/mata_kuliah_viewmodel.dart';
import 'viewmodels/tugas_viewmodel.dart';
import 'views/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TugasKuliahApp());
}

class TugasKuliahApp extends StatelessWidget {
  const TugasKuliahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MataKuliahViewModel()..loadMataKuliah()),
        ChangeNotifierProvider(create: (_) => TugasViewModel()..loadTugas()),
      ],
      child: MaterialApp(
        title: 'TugasKuliah App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}