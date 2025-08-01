import 'package:flutter_test/flutter_test.dart';
import 'package:smart_fund_advisor_app/services/fund_analysis_service.dart';
import 'package:smart_fund_advisor_app/models/fund_model.dart';

void main() {
  group('Fund Recommendations Tests', () {
    late FundAnalysisService analysisService;

    setUp(() {
      analysisService = FundAnalysisService();
    });

    test('should load funds successfully', () async {
      final funds = await analysisService.getAllFunds();
      expect(funds, isNotEmpty);
      expect(funds.length, greaterThan(0));
      
      // Check that all funds have required fields
      for (final fund in funds) {
        expect(fund.name, isNotEmpty);
        expect(fund.category, isNotEmpty);
        expect(fund.riskProfile, isNotEmpty);
        expect(fund.annualizedReturn, isA<double>());
        expect(fund.volatility, isA<double>());
        expect(fund.sharpeRatio, isA<double>());
      }
    });

    test('should calculate personalized scores', () {
      final fund = Fund(
        name: 'Test Fund',
        category: 'Test Category',
        nav: 100.0,
        totalReturn: 15.0,
        annualizedReturn: 12.0,
        volatility: 20.0,
        sharpeRatio: 0.6,
        beta: 1.0,
        maxDrawdown: -10.0,
        var95: -5.0,
        sortinoRatio: 0.8,
        calmarRatio: 1.2,
        jensenAlpha: 2.0,
        trackingError: 3.0,
        informationRatio: 0.5,
        treynorRatio: 0.1,
        excessReturn: 3.0,
        correlation: 0.8,
        riskProfile: 'Moderate',
      );

      final score = analysisService.calculatePersonalizedScore(
        fund,
        'Moderate',
        'Medium-term (3-7 years)',
        100000,
      );

      expect(score, isA<double>());
      expect(score, greaterThanOrEqualTo(0.0));
      expect(score, lessThanOrEqualTo(1.0));
    });

    test('should generate recommendations', () async {
      final portfolio = await analysisService.generateRecommendations(
        riskProfile: 'Moderate',
        investmentHorizon: 'Medium-term (3-7 years)',
        investmentAmount: 100000,
        portfolioName: 'Test Portfolio',
      );

      expect(portfolio, isNotNull);
      expect(portfolio.name, equals('Test Portfolio'));
      expect(portfolio.totalAmount, equals(100000));
      expect(portfolio.recommendations, isNotEmpty);
      expect(portfolio.recommendations.length, greaterThan(0));
      expect(portfolio.expectedReturn, isA<double>());
      expect(portfolio.expectedRisk, isA<double>());
      
      // Check that recommendations have valid allocations
      double totalAllocation = 0;
      for (final rec in portfolio.recommendations) {
        expect(rec.allocationPercentage, greaterThan(0));
        expect(rec.allocationAmount, greaterThan(0));
        expect(rec.reasoning, isNotEmpty);
        totalAllocation += rec.allocationPercentage;
      }
      
      // Total allocation should be close to 100%
      expect(totalAllocation, closeTo(100.0, 1.0));
    });

    test('should handle different risk profiles', () async {
      final riskProfiles = ['Conservative', 'Moderate', 'Aggressive'];
      
      for (final riskProfile in riskProfiles) {
        final portfolio = await analysisService.generateRecommendations(
          riskProfile: riskProfile,
          investmentHorizon: 'Medium-term (3-7 years)',
          investmentAmount: 100000,
          portfolioName: 'Test Portfolio',
        );

        expect(portfolio.recommendations, isNotEmpty);
        expect(portfolio.riskProfile, equals(riskProfile));
      }
    });

    test('should handle different investment horizons', () async {
      final horizons = [
        'Short-term (1-3 years)',
        'Medium-term (3-7 years)',
        'Long-term (7+ years)',
      ];
      
      for (final horizon in horizons) {
        final portfolio = await analysisService.generateRecommendations(
          riskProfile: 'Moderate',
          investmentHorizon: horizon,
          investmentAmount: 100000,
          portfolioName: 'Test Portfolio',
        );

        expect(portfolio.recommendations, isNotEmpty);
        expect(portfolio.investmentHorizon, equals(horizon));
      }
    });

    test('should provide diverse fund recommendations', () async {
      final portfolio = await analysisService.generateRecommendations(
        riskProfile: 'Moderate',
        investmentHorizon: 'Medium-term (3-7 years)',
        investmentAmount: 100000,
        portfolioName: 'Test Portfolio',
      );

      expect(portfolio.recommendations, isNotEmpty);
      
      // Check for category diversity
      final categories = portfolio.recommendations.map((r) => r.fund.category).toSet();
      expect(categories.length, greaterThan(1)); // Should have multiple categories
      
      // Check that we have different fund names
      final fundNames = portfolio.recommendations.map((r) => r.fund.name).toSet();
      expect(fundNames.length, equals(portfolio.recommendations.length)); // All funds should be different
    });
  });
} 