import 'package:flutter_test/flutter_test.dart';
import 'package:smart_fund_advisor_app/services/ai_recommendation_service.dart';
import 'package:smart_fund_advisor_app/models/fund_model.dart';

void main() {
  group('AI Recommendations Tests', () {
    late AIRecommendationService aiService;
    late List<Fund> testFunds;

    setUp(() {
      aiService = AIRecommendationService();
      
      // Create test funds with diverse characteristics
      testFunds = [
        Fund(
          name: 'Test Large Cap Fund',
          category: 'Large Cap',
          nav: 100.0,
          totalReturn: 12.0,
          annualizedReturn: 10.0,
          volatility: 15.0,
          sharpeRatio: 0.7,
          beta: 0.9,
          maxDrawdown: -8.0,
          var95: -5.0,
          sortinoRatio: 1.0,
          calmarRatio: 1.25,
          jensenAlpha: 1.5,
          trackingError: 3.0,
          informationRatio: 0.5,
          treynorRatio: 0.08,
          excessReturn: 2.0,
          correlation: 0.9,
          riskProfile: 'Conservative',
          personalizedScore: 0.6,
        ),
        Fund(
          name: 'Test Small Cap Fund',
          category: 'Small Cap',
          nav: 50.0,
          totalReturn: 20.0,
          annualizedReturn: 16.0,
          volatility: 25.0,
          sharpeRatio: 0.8,
          beta: 1.1,
          maxDrawdown: -15.0,
          var95: -10.0,
          sortinoRatio: 1.1,
          calmarRatio: 1.07,
          jensenAlpha: 3.0,
          trackingError: 6.0,
          informationRatio: 0.5,
          treynorRatio: 0.12,
          excessReturn: 4.0,
          correlation: 0.8,
          riskProfile: 'Aggressive',
          personalizedScore: 0.7,
        ),
        Fund(
          name: 'Test Technology Fund',
          category: 'Sector - Technology',
          nav: 150.0,
          totalReturn: 25.0,
          annualizedReturn: 20.0,
          volatility: 30.0,
          sharpeRatio: 0.9,
          beta: 1.2,
          maxDrawdown: -20.0,
          var95: -15.0,
          sortinoRatio: 1.2,
          calmarRatio: 1.0,
          jensenAlpha: 4.0,
          trackingError: 8.0,
          informationRatio: 0.5,
          treynorRatio: 0.15,
          excessReturn: 6.0,
          correlation: 0.7,
          riskProfile: 'Aggressive',
          personalizedScore: 0.8,
        ),
        Fund(
          name: 'Test Debt Fund',
          category: 'Debt - Corporate Bond',
          nav: 25.0,
          totalReturn: 8.0,
          annualizedReturn: 7.0,
          volatility: 5.0,
          sharpeRatio: 0.5,
          beta: 0.1,
          maxDrawdown: -2.0,
          var95: -1.5,
          sortinoRatio: 0.7,
          calmarRatio: 3.5,
          jensenAlpha: 1.0,
          trackingError: 1.0,
          informationRatio: 1.0,
          treynorRatio: 0.02,
          excessReturn: 1.0,
          correlation: 0.1,
          riskProfile: 'Conservative',
          personalizedScore: 0.4,
        ),
      ];
    });

    test('should generate AI recommendations', () async {
      final recommendations = await aiService.generateAIRecommendations(
        availableFunds: testFunds,
        riskProfile: 'Moderate',
        investmentHorizon: 'Medium-term (3-7 years)',
        investmentAmount: 100000,
        portfolioName: 'Test AI Portfolio',
      );

      expect(recommendations, isNotEmpty);
      expect(recommendations.length, greaterThan(0));
      
      // Check that recommendations have valid allocations
      double totalAllocation = 0;
      for (final rec in recommendations) {
        expect(rec.allocationPercentage, greaterThan(0));
        expect(rec.allocationAmount, greaterThan(0));
        expect(rec.reasoning, isNotEmpty);
        totalAllocation += rec.allocationPercentage;
      }
      
      // Total allocation should be close to 100%
      expect(totalAllocation, closeTo(100.0, 1.0));
    });

    test('should provide diverse AI recommendations', () async {
      final recommendations = await aiService.generateAIRecommendations(
        availableFunds: testFunds,
        riskProfile: 'Moderate',
        investmentHorizon: 'Medium-term (3-7 years)',
        investmentAmount: 100000,
        portfolioName: 'Test AI Portfolio',
      );

      // Check for category diversity
      final categories = recommendations.map((r) => r.fund.category).toSet();
      expect(categories.length, greaterThan(1)); // Should have multiple categories
      
      // Check that we have different fund names
      final fundNames = recommendations.map((r) => r.fund.name).toSet();
      expect(fundNames.length, equals(recommendations.length)); // All funds should be different
    });

    test('should generate AI insights', () {
      final insights = aiService.getAIInsights(
        riskProfile: 'Moderate',
        investmentHorizon: 'Medium-term (3-7 years)',
        marketSentiment: 0.6,
        economicConditions: {
          'gdp_growth': 0.6,
          'inflation': 0.4,
          'interest_rates': 0.5,
          'market_volatility': 0.6,
        },
      );

      expect(insights, isNotNull);
      expect(insights['market_sentiment'], isA<double>());
      expect(insights['economic_outlook'], isA<String>());
      expect(insights['recommended_strategy'], isA<String>());
      expect(insights['risk_warnings'], isA<List>());
      expect(insights['opportunities'], isA<List>());
    });

    test('should handle different risk profiles with AI', () async {
      final riskProfiles = ['Conservative', 'Moderate', 'Aggressive'];
      
      for (final riskProfile in riskProfiles) {
        final recommendations = await aiService.generateAIRecommendations(
          availableFunds: testFunds,
          riskProfile: riskProfile,
          investmentHorizon: 'Medium-term (3-7 years)',
          investmentAmount: 100000,
          portfolioName: 'Test AI Portfolio',
        );

        expect(recommendations, isNotEmpty);
        
        // Conservative profiles should favor lower volatility funds
        if (riskProfile == 'Conservative') {
          final avgVolatility = recommendations.fold<double>(
            0.0, (sum, rec) => sum + rec.fund.volatility
          ) / recommendations.length;
          expect(avgVolatility, lessThan(20.0)); // Should prefer lower volatility
        }
        
        // Aggressive profiles should favor higher return funds
        if (riskProfile == 'Aggressive') {
          final avgReturn = recommendations.fold<double>(
            0.0, (sum, rec) => sum + rec.fund.annualizedReturn
          ) / recommendations.length;
          expect(avgReturn, greaterThan(10.0)); // Should prefer higher returns
        }
      }
    });

    test('should provide detailed AI reasoning', () async {
      final recommendations = await aiService.generateAIRecommendations(
        availableFunds: testFunds,
        riskProfile: 'Moderate',
        investmentHorizon: 'Medium-term (3-7 years)',
        investmentAmount: 100000,
        portfolioName: 'Test AI Portfolio',
      );

      for (final rec in recommendations) {
        expect(rec.reasoning, isNotEmpty);
        expect(rec.reasoning.length, greaterThan(50)); // Should have substantial reasoning
        
        // Check for AI-specific reasoning elements
        expect(
          rec.reasoning.contains('AI') || 
          rec.reasoning.contains('market') || 
          rec.reasoning.contains('economic') ||
          rec.reasoning.contains('sector'),
          isTrue,
        );
      }
    });
  });
} 