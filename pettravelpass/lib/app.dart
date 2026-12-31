import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'features/home/presentation/home_screen.dart';

class PetTravelPassApp extends StatelessWidget {
  const PetTravelPassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomeScreen(title: AppConstants.appName),
    );
  }
}
