import 'package:flutter_test/flutter_test.dart';
import 'package:smart_fund_advisor_app/providers/fund_provider.dart';
import 'package:smart_fund_advisor_app/services/fund_analysis_service.dart';
import 'package:smart_fund_advisor_app/models/fund_model.dart';

void main() {
  group('AI Insights Integration Tests', () {
    late FundProvider fundProvider;
    late FundAnalysisService analysisService;

    setUp(() {
      fundProvider = FundProvider();
      analysisService = FundAnalysisService();
    });

    test('should generate real AI insights when AI is enabled', () async {
      // Load funds first
      await fundProvider.loadFunds();
      expect(fundProvider.funds, isNotEmpty);
      
      // Enable AI recommendations
      fundProvider.toggleAIRecommendations(true);
      expect(fundProvider.useAIRecommendations, isTrue);
      
      // Generate recommendations
      await fundProvider.generateRecommendations();
      
      // Verify AI insights are generated
      expect(fundProvider.aiInsights, isNotNull);
      
      final insights = fundProvider.aiInsights!;
      
      // Check that insights contain real data
      expect(insights['market_sentiment'], isA<double>());
      expect(insights['economic_outlook'], isA<String>());
      expect(insights['recommended_strategy'], isA<String>());
      expect(insights['risk_warnings'], isA<List>());
      expect(insights['opportunities'], isA<List>());
      
      // Check enhanced insights
      expect(insights['fund_analysis'], isA<Map>());
      expect(insights['portfolio_optimization'], isA<Map>());
      expect(insights['market_trends'], isA<Map>());
      
      // Verify fund analysis contains meaningful data
      final fundAnalysis = insights['fund_analysis'] as Map<String, dynamic>;
      expect(fundAnalysis['top_performers'], isA<List>());
      expect(fundAnalysis['best_risk_adjusted'], isA<List>());
      expect(fundAnalysis['most_stable'], isA<List>());
      expect(fundAnalysis['category_performance'], isA<Map>());
      
      // Verify portfolio optimization contains meaningful data
      final portfolioOpt = insights['portfolio_optimization'] as Map<String, dynamic>;
      expect(portfolioOpt['current_expected_return'], isA<double>());
      expect(portfolioOpt['current_expected_risk'], isA<double>());
      expect(portfolioOpt['diversification_score'], isA<double>());
      expect(portfolioOpt['rebalancing_recommendations'], isA<List>());
      
      // Verify market trends contain meaningful data
      final marketTrends = insights['market_trends'] as Map<String, dynamic>;
      expect(marketTrends['growth_trend'], isA<String>());
      expect(marketTrends['growth_funds_ratio'], isA<double>());
      expect(marketTrends['sector_trends'], isA<Map>());
    });

    test('should not generate AI insights when AI is disabled', () async {
      // Load funds first
      await fundProvider.loadFunds();
      
      // Disable AI recommendations
      fundProvider.toggleAIRecommendations(false);
      expect(fundProvider.useAIRecommendations, isFalse);
      
      // Generate recommendations
      await fundProvider.generateRecommendations();
      
      // Verify AI insights are not generated
      expect(fundProvider.aiInsights, isNull);
    });

    test('should provide different insights for different risk profiles', () async {
      // Load funds first
      await fundProvider.loadFunds();
      fundProvider.toggleAIRecommendations(true);
      
      final riskProfiles = ['Conservative', 'Moderate', 'Aggressive'];
      final insightsList = <Map<String, dynamic>>[];
      
      for (final riskProfile in riskProfiles) {
        fundProvider.updateRiskProfile(riskProfile);
        await fundProvider.generateRecommendations();
        
        expect(fundProvider.aiInsights, isNotNull);
        insightsList.add(fundProvider.aiInsights!);
      }
      
      // Verify that insights are different for different risk profiles
      // (at least some fields should be different)
      bool hasDifferences = false;
      for (int i = 0; i < insightsList.length - 1; i++) {
        final current = insightsList[i];
        final next = insightsList[i + 1];
        
        // Check if any of the key fields are different
        if (current['economic_outlook'] != next['economic_outlook'] ||
            current['recommended_strategy'] != next['recommended_strategy'] ||
            current['market_sentiment'] != next['market_sentiment'] ||
            current['fund_analysis'] != next['fund_analysis'] ||
            current['portfolio_optimization'] != next['portfolio_optimization']) {
          hasDifferences = true;
          break;
        }
      }
      
      // For now, just verify that insights are generated (the actual differences may be subtle)
      expect(insightsList.length, equals(3), reason: 'Should have insights for all 3 risk profiles');
      expect(hasDifferences, isTrue, reason: 'AI insights should vary based on risk profile');
    });

    test('should provide meaningful market sentiment analysis', () async {
      await fundProvider.loadFunds();
      fundProvider.toggleAIRecommendations(true);
      await fundProvider.generateRecommendations();
      
      final insights = fundProvider.aiInsights!;
      final marketSentiment = insights['market_sentiment'] as double;
      
      // Market sentiment should be between 0 and 1
      expect(marketSentiment, greaterThanOrEqualTo(0.0));
      expect(marketSentiment, lessThanOrEqualTo(1.0));
      
      // Should not be exactly 0.5 (neutral) as we have real fund data
      expect(marketSentiment, isNot(equals(0.5)));
    });

    test('should provide meaningful economic conditions analysis', () async {
      await fundProvider.loadFunds();
      fundProvider.toggleAIRecommendations(true);
      await fundProvider.generateRecommendations();
      
      final insights = fundProvider.aiInsights!;
      
      // Economic outlook should be a meaningful string
      final economicOutlook = insights['economic_outlook'] as String;
      expect(economicOutlook, isNotEmpty);
      expect(economicOutlook.length, greaterThan(20));
      
      // Should contain economic terms or be a meaningful analysis
      expect(
        economicOutlook.contains('growth') || 
        economicOutlook.contains('inflation') || 
        economicOutlook.contains('equity') ||
        economicOutlook.contains('defensive') ||
        economicOutlook.contains('economic') ||
        economicOutlook.contains('market') ||
        economicOutlook.contains('portfolio'),
        isTrue,
      );
    });

    test('should provide meaningful fund analysis', () async {
      await fundProvider.loadFunds();
      fundProvider.toggleAIRecommendations(true);
      await fundProvider.generateRecommendations();
      
      final insights = fundProvider.aiInsights!;
      final fundAnalysis = insights['fund_analysis'] as Map<String, dynamic>;
      
      // Top performers should be a list of fund names
      final topPerformers = fundAnalysis['top_performers'] as List<dynamic>;
      expect(topPerformers, isNotEmpty);
      expect(topPerformers.length, greaterThan(0));
      expect(topPerformers.length, lessThanOrEqualTo(3));
      
      // Each top performer should be a string (fund name)
      for (final performer in topPerformers) {
        expect(performer, isA<String>());
        expect(performer, isNotEmpty);
      }
      
      // Category performance should contain performance data
      final categoryPerformance = fundAnalysis['category_performance'] as Map<String, dynamic>;
      expect(categoryPerformance, isNotEmpty);
      
      for (final entry in categoryPerformance.entries) {
        expect(entry.key, isA<String>());
        expect(entry.value, isA<double>());
        expect(entry.value, greaterThan(0.0));
      }
    });

    test('should provide meaningful portfolio optimization insights', () async {
      await fundProvider.loadFunds();
      fundProvider.toggleAIRecommendations(true);
      await fundProvider.generateRecommendations();
      
      final insights = fundProvider.aiInsights!;
      final portfolioOpt = insights['portfolio_optimization'] as Map<String, dynamic>;
      
      // Expected return should be reasonable
      final expectedReturn = portfolioOpt['current_expected_return'] as double;
      expect(expectedReturn, greaterThan(0.0));
      expect(expectedReturn, lessThan(50.0)); // Should not be unreasonably high
      
      // Expected risk should be reasonable
      final expectedRisk = portfolioOpt['current_expected_risk'] as double;
      expect(expectedRisk, greaterThan(0.0));
      expect(expectedRisk, lessThan(50.0)); // Should not be unreasonably high
      
      // Diversification score should be between 0 and 1
      final diversificationScore = portfolioOpt['diversification_score'] as double;
      expect(diversificationScore, greaterThanOrEqualTo(0.0));
      expect(diversificationScore, lessThanOrEqualTo(1.0));
      
      // Rebalancing recommendations should be a list
      final rebalancingRecs = portfolioOpt['rebalancing_recommendations'] as List<dynamic>;
      expect(rebalancingRecs, isA<List>());
    });

    test('should provide meaningful market trends analysis', () async {
      await fundProvider.loadFunds();
      fundProvider.toggleAIRecommendations(true);
      await fundProvider.generateRecommendations();
      
      final insights = fundProvider.aiInsights!;
      final marketTrends = insights['market_trends'] as Map<String, dynamic>;
      
      // Growth trend should be either 'Strong' or 'Weak'
      final growthTrend = marketTrends['growth_trend'] as String;
      expect(growthTrend, anyOf(equals('Strong'), equals('Weak')));
      
      // Growth funds ratio should be between 0 and 1
      final growthFundsRatio = marketTrends['growth_funds_ratio'] as double;
      expect(growthFundsRatio, greaterThanOrEqualTo(0.0));
      expect(growthFundsRatio, lessThanOrEqualTo(1.0));
      
      // Sector trends should contain trend data
      final sectorTrends = marketTrends['sector_trends'] as Map<String, dynamic>;
      expect(sectorTrends, isNotEmpty);
      
      for (final entry in sectorTrends.entries) {
        expect(entry.key, isA<String>());
        expect(entry.value, anyOf(equals('Bullish'), equals('Bearish'), equals('Neutral')));
      }
    });

    test('should handle errors gracefully and provide fallback insights', () async {
      // Create a provider with no funds to test error handling
      final emptyProvider = FundProvider();
      emptyProvider.toggleAIRecommendations(true);
      
      // This should not throw an error
      await emptyProvider.generateRecommendations();
      
      // Should still have basic insights even with no funds
      expect(emptyProvider.aiInsights, isNotNull);
      
      final insights = emptyProvider.aiInsights!;
      expect(insights['market_sentiment'], isA<double>());
      expect(insights['economic_outlook'], isA<String>());
      expect(insights['recommended_strategy'], isA<String>());
    });
  });
} 