import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_fund_advisor_app/screens/analysis_screen.dart';
import 'package:smart_fund_advisor_app/screens/funds_screen.dart';
import 'package:smart_fund_advisor_app/screens/portfolio_screen.dart';
import 'package:smart_fund_advisor_app/screens/recommendations_screen.dart';
import 'providers/fund_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SmartFundAdvisorApp());
}

class SmartFundAdvisorApp extends StatelessWidget {
  const SmartFundAdvisorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => FundProvider(),
      child: MaterialApp(
        title: 'Smart Fund Advisor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2196F3),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          // fontFamily: 'Poppins', // Commented out until font files are added
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
        home: const HomeScreen(),
        routes: {
          '/home': (context) => const HomeScreen(),
          '/recommendations': (context) => const RecommendationsScreen(),
          '/funds': (context) => const FundsScreen(),
          '/portfolio': (context) => const PortfolioScreen(),
          '/analysis': (context) => const AnalysisScreen(),
        },
      ),
    );
  }
}
