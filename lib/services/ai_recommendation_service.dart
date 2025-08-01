import 'dart:math';
import '../models/fund_model.dart';

class AIRecommendationService {
  // Market sentiment analysis (simulated)
  static const Map<String, double> _marketSentiment = {
    'bullish': 0.7,
    'neutral': 0.5,
    'bearish': 0.3,
  };

  // Sector performance trends (simulated)
  static const Map<String, double> _sectorTrends = {
    'Technology': 0.8,
    'Banking': 0.6,
    'Healthcare': 0.7,
    'Consumer': 0.5,
    'Energy': 0.4,
    'Infrastructure': 0.6,
  };

  // Economic indicators (simulated)
  static const Map<String, double> _economicIndicators = {
    'gdp_growth': 0.6,
    'inflation': 0.4,
    'interest_rates': 0.5,
    'market_volatility': 0.6,
  };

  // AI-powered fund recommendation
  Future<List<FundRecommendation>> generateAIRecommendations({
    required List<Fund> availableFunds,
    required String riskProfile,
    required String investmentHorizon,
    required double investmentAmount,
    required String portfolioName,
    Map<String, dynamic>? additionalPreferences,
  }) async {
    try {
      // Simulate AI processing time
      await Future.delayed(Duration(milliseconds: 800));
      
      // Get current market sentiment
      final marketSentiment = _getCurrentMarketSentiment();
      
      // Analyze economic conditions
      final economicConditions = _analyzeEconomicConditions();
      
      // Calculate AI-enhanced scores
      final aiScoredFunds = _calculateAIScores(
        availableFunds,
        riskProfile,
        investmentHorizon,
        marketSentiment,
        economicConditions,
        additionalPreferences,
      );
      
      // Select optimal portfolio using AI algorithms
      final selectedFunds = _selectOptimalPortfolio(
        aiScoredFunds,
        riskProfile,
        investmentHorizon,
        marketSentiment,
      );
      
      // Calculate allocations using AI optimization
      final allocations = _calculateAIOptimalAllocations(
        selectedFunds,
        investmentAmount,
        riskProfile,
        marketSentiment,
      );
      
      // Generate AI reasoning
      final recommendations = _generateAIRecommendations(
        selectedFunds,
        allocations,
        riskProfile,
        investmentHorizon,
        marketSentiment,
        economicConditions,
      );
      
      return recommendations;
    } catch (e) {
      throw Exception('AI recommendation generation failed: $e');
    }
  }

  // Get current market sentiment
  double _getCurrentMarketSentiment() {
    // Simulate real-time market sentiment analysis
    final random = Random();
    final sentimentValues = _marketSentiment.values.toList();
    return sentimentValues[random.nextInt(sentimentValues.length)];
  }

  // Analyze economic conditions
  Map<String, double> _analyzeEconomicConditions() {
    final random = Random();
    final conditions = <String, double>{};
    
    for (final indicator in _economicIndicators.keys) {
      conditions[indicator] = _economicIndicators[indicator]! + (random.nextDouble() - 0.5) * 0.2;
    }
    
    return conditions;
  }

  // Calculate AI-enhanced scores
  List<Fund> _calculateAIScores(
    List<Fund> funds,
    String riskProfile,
    String investmentHorizon,
    double marketSentiment,
    Map<String, double> economicConditions,
    Map<String, dynamic>? additionalPreferences,
  ) {
    return funds.map((fund) {
      double aiScore = 0.0;
      
      // Base score from original algorithm
      final baseScore = fund.personalizedScore;
      
      // Market sentiment adjustment
      final sentimentAdjustment = _calculateSentimentAdjustment(fund, marketSentiment);
      
      // Economic conditions adjustment
      final economicAdjustment = _calculateEconomicAdjustment(fund, economicConditions);
      
      // Sector trend adjustment
      final sectorAdjustment = _calculateSectorAdjustment(fund);
      
      // Risk profile alignment
      final riskAlignment = _calculateRiskAlignment(fund, riskProfile);
      
      // Investment horizon optimization
      final horizonOptimization = _calculateHorizonOptimization(fund, investmentHorizon);
      
      // Combine all factors
      aiScore = baseScore * 0.3 +
                sentimentAdjustment * 0.2 +
                economicAdjustment * 0.15 +
                sectorAdjustment * 0.15 +
                riskAlignment * 0.1 +
                horizonOptimization * 0.1;
      
      return fund.copyWith(personalizedScore: aiScore.clamp(0.0, 1.0));
    }).toList();
  }

  // Calculate sentiment adjustment
  double _calculateSentimentAdjustment(Fund fund, double marketSentiment) {
    // Bullish market favors growth funds, bearish favors defensive funds
    if (fund.category.contains('Technology') || fund.category.contains('Small Cap')) {
      return marketSentiment; // Higher sentiment = better for growth funds
    } else if (fund.category.contains('Debt') || fund.category.contains('Large Cap')) {
      return 1 - marketSentiment; // Lower sentiment = better for defensive funds
    }
    return 0.5; // Neutral for others
  }

  // Calculate economic adjustment
  double _calculateEconomicAdjustment(Fund fund, Map<String, double> conditions) {
    double adjustment = 0.5;
    
    // High GDP growth favors equity funds
    if (fund.category.contains('Debt')) {
      adjustment = 1 - conditions['gdp_growth']!;
    } else {
      adjustment = conditions['gdp_growth']!;
    }
    
    // High inflation favors real assets
    if (fund.category.contains('Infrastructure') || fund.category.contains('Real Estate')) {
      adjustment = conditions['inflation']!;
    }
    
    return adjustment;
  }

  // Calculate sector adjustment
  double _calculateSectorAdjustment(Fund fund) {
    for (final sector in _sectorTrends.keys) {
      if (fund.category.contains(sector)) {
        return _sectorTrends[sector]!;
      }
    }
    return 0.5; // Neutral for non-sector funds
  }

  // Calculate risk alignment
  double _calculateRiskAlignment(Fund fund, String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative':
        return fund.volatility < 15 ? 1.0 : 0.3;
      case 'moderate':
        return fund.volatility >= 15 && fund.volatility < 25 ? 1.0 : 0.5;
      case 'aggressive':
        return fund.volatility >= 25 ? 1.0 : 0.3;
      default:
        return 0.5;
    }
  }

  // Calculate horizon optimization
  double _calculateHorizonOptimization(Fund fund, String investmentHorizon) {
    switch (investmentHorizon) {
      case 'Short-term (1-3 years)':
        return fund.volatility < 20 ? 1.0 : 0.3;
      case 'Medium-term (3-7 years)':
        return fund.volatility >= 15 && fund.volatility < 30 ? 1.0 : 0.5;
      case 'Long-term (7+ years)':
        return fund.annualizedReturn > 12 ? 1.0 : 0.5;
      default:
        return 0.5;
    }
  }

  // Select optimal portfolio using AI
  List<Fund> _selectOptimalPortfolio(
    List<Fund> aiScoredFunds,
    String riskProfile,
    String investmentHorizon,
    double marketSentiment,
  ) {
    // Sort by AI score
    aiScoredFunds.sort((a, b) => b.personalizedScore.compareTo(a.personalizedScore));
    
    final selectedFunds = <Fund>[];
    final selectedCategories = <String>{};
    
    // Select top AI-scored funds with category diversification
    for (final fund in aiScoredFunds) {
      if (selectedFunds.length >= 5) break;
      
      // Prefer different categories for diversification
      if (!selectedCategories.contains(fund.category)) {
        selectedFunds.add(fund);
        selectedCategories.add(fund.category);
      }
    }
    
    // Ensure minimum 3 funds
    if (selectedFunds.length < 3) {
      for (final fund in aiScoredFunds) {
        if (selectedFunds.length >= 3) break;
        if (!selectedFunds.contains(fund)) {
          selectedFunds.add(fund);
        }
      }
    }
    
    return selectedFunds;
  }

  // Calculate AI-optimized allocations
  List<Map<String, double>> _calculateAIOptimalAllocations(
    List<Fund> selectedFunds,
    double investmentAmount,
    String riskProfile,
    double marketSentiment,
  ) {
    final allocations = <Map<String, double>>[];
    
    // AI-optimized allocation based on risk profile and market sentiment
    double totalScore = selectedFunds.fold(0.0, (sum, fund) => sum + fund.personalizedScore);
    
    if (totalScore == 0) {
      // Equal allocation if no scores
      final equalPercentage = 100.0 / selectedFunds.length;
      for (final fund in selectedFunds) {
        allocations.add({
          'percentage': equalPercentage,
          'amount': (equalPercentage / 100) * investmentAmount,
        });
      }
    } else {
      // Weighted allocation with AI adjustments
      for (final fund in selectedFunds) {
        double basePercentage = (fund.personalizedScore / totalScore) * 100;
        
        // Adjust based on market sentiment
        if (marketSentiment > 0.6) {
          // Bullish market - favor growth funds
          if (fund.category.contains('Small Cap') || fund.category.contains('Technology')) {
            basePercentage *= 1.2;
          }
        } else if (marketSentiment < 0.4) {
          // Bearish market - favor defensive funds
          if (fund.category.contains('Debt') || fund.category.contains('Large Cap')) {
            basePercentage *= 1.2;
          }
        }
        
        final amount = (basePercentage / 100) * investmentAmount;
        
        allocations.add({
          'percentage': basePercentage,
          'amount': amount,
        });
      }
    }
    
    // Normalize to 100%
    final totalPercentage = allocations.fold(0.0, (sum, alloc) => sum + alloc['percentage']!);
    if (totalPercentage > 0) {
      for (final allocation in allocations) {
        allocation['percentage'] = (allocation['percentage']! / totalPercentage) * 100;
        allocation['amount'] = (allocation['percentage']! / 100) * investmentAmount;
      }
    }
    
    return allocations;
  }

  // Generate AI-powered recommendations with detailed reasoning
  List<FundRecommendation> _generateAIRecommendations(
    List<Fund> selectedFunds,
    List<Map<String, double>> allocations,
    String riskProfile,
    String investmentHorizon,
    double marketSentiment,
    Map<String, double> economicConditions,
  ) {
    final recommendations = <FundRecommendation>[];
    
    for (int i = 0; i < selectedFunds.length; i++) {
      final fund = selectedFunds[i];
      final allocation = allocations[i];
      
      final reasoning = _generateAIReasoning(
        fund,
        riskProfile,
        investmentHorizon,
        marketSentiment,
        economicConditions,
      );
      
      recommendations.add(FundRecommendation(
        fund: fund,
        allocationPercentage: allocation['percentage']!,
        allocationAmount: allocation['amount']!,
        reasoning: reasoning,
        expectedReturn: fund.annualizedReturn,
        expectedRisk: fund.volatility,
      ));
    }
    
    return recommendations;
  }

  // Generate AI reasoning for each fund
  String _generateAIReasoning(
    Fund fund,
    String riskProfile,
    String investmentHorizon,
    double marketSentiment,
    Map<String, double> economicConditions,
  ) {
    final reasons = <String>[];
    
    // Market sentiment analysis
    if (marketSentiment > 0.6) {
      reasons.add('Strong market sentiment favors growth-oriented funds');
    } else if (marketSentiment < 0.4) {
      reasons.add('Cautious market sentiment suggests defensive positioning');
    }
    
    // Economic conditions
    if (economicConditions['gdp_growth']! > 0.6) {
      reasons.add('Strong GDP growth supports equity investments');
    }
    if (economicConditions['inflation']! > 0.6) {
      reasons.add('Elevated inflation environment favors real assets');
    }
    
    // Fund-specific analysis
    if (fund.sharpeRatio > 0.7) {
      reasons.add('Excellent risk-adjusted returns based on AI analysis');
    }
    if (fund.annualizedReturn > 15) {
      reasons.add('Strong historical performance validated by AI models');
    }
    if (fund.volatility < 20) {
      reasons.add('Low volatility suitable for current market conditions');
    }
    
    // Category-specific insights
    if (fund.category.contains('Technology')) {
      reasons.add('Technology sector showing strong momentum');
    } else if (fund.category.contains('Debt')) {
      reasons.add('Debt funds provide stability in current environment');
    } else if (fund.category.contains('International')) {
      reasons.add('International diversification reduces portfolio risk');
    }
    
    // Risk profile alignment
    reasons.add('Optimized for $riskProfile risk profile');
    reasons.add('Tailored for $investmentHorizon investment horizon');
    
    if (reasons.isEmpty) {
      reasons.add('AI analysis indicates balanced performance across key metrics');
    }
    
    return reasons.join('. ');
  }

  // Get AI insights for portfolio
  Map<String, dynamic> getAIInsights({
    required String riskProfile,
    required String investmentHorizon,
    required double marketSentiment,
    required Map<String, double> economicConditions,
  }) {
    return {
      'market_sentiment': marketSentiment,
      'economic_outlook': _getEconomicOutlook(economicConditions),
      'recommended_strategy': _getRecommendedStrategy(riskProfile, marketSentiment),
      'risk_warnings': _getRiskWarnings(riskProfile, economicConditions),
      'opportunities': _getOpportunities(marketSentiment, economicConditions),
    };
  }

  String _getEconomicOutlook(Map<String, double> conditions) {
    final gdpGrowth = conditions['gdp_growth']!;
    final inflation = conditions['inflation']!;
    
    if (gdpGrowth > 0.6 && inflation < 0.5) {
      return 'Strong economic growth with controlled inflation - favorable for equities';
    } else if (gdpGrowth < 0.4 && inflation > 0.6) {
      return 'Economic slowdown with high inflation - consider defensive positioning';
    } else {
      return 'Mixed economic signals - balanced portfolio approach recommended';
    }
  }

  String _getRecommendedStrategy(String riskProfile, double marketSentiment) {
    if (marketSentiment > 0.6) {
      return 'Bullish market conditions favor growth strategies';
    } else if (marketSentiment < 0.4) {
      return 'Cautious market conditions suggest defensive positioning';
    } else {
      return 'Neutral market conditions support balanced approach';
    }
  }

  List<String> _getRiskWarnings(String riskProfile, Map<String, double> conditions) {
    final warnings = <String>[];
    
    if (conditions['market_volatility']! > 0.7) {
      warnings.add('High market volatility - consider reducing equity exposure');
    }
    if (conditions['inflation']! > 0.7) {
      warnings.add('Elevated inflation may impact real returns');
    }
    if (riskProfile == 'Aggressive' && conditions['market_volatility']! > 0.6) {
      warnings.add('Aggressive profile in volatile market - monitor closely');
    }
    
    return warnings;
  }

  List<String> _getOpportunities(double marketSentiment, Map<String, double> conditions) {
    final opportunities = <String>[];
    
    if (marketSentiment > 0.6) {
      opportunities.add('Growth sectors showing momentum');
      opportunities.add('Small-cap funds may outperform in bullish market');
    }
    if (conditions['gdp_growth']! > 0.6) {
      opportunities.add('Strong economic growth supports equity investments');
    }
    if (conditions['inflation']! > 0.6) {
      opportunities.add('Real assets may provide inflation protection');
    }
    
    return opportunities;
  }
} 