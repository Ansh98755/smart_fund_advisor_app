import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/fund_model.dart';

class FundAnalysisService {
  // Remove the dummy API URL since we're using sample data
  static const double _riskFreeRate = 0.06; // 6% risk-free rate for India

  // Enhanced fund data with diverse categories and characteristics
  static final List<Map<String, dynamic>> _sampleFunds = [
    // Small Cap Funds
    {
      'name': 'Axis Small Cap Fund Direct Growth',
      'category': 'Small Cap',
      'nav': 45.67,
      'totalReturn': 18.5,
      'annualizedReturn': 15.2,
      'volatility': 22.3,
      'sharpeRatio': 0.68,
      'beta': 0.85,
      'maxDrawdown': -12.5,
      'var95': -8.2,
      'sortinoRatio': 0.92,
      'calmarRatio': 1.22,
      'jensenAlpha': 2.1,
      'trackingError': 4.5,
      'informationRatio': 0.47,
      'treynorRatio': 0.11,
      'excessReturn': 3.2,
      'correlation': 0.78,
      'riskProfile': 'Moderate',
      'personalizedScore': 0.0,
    },
    {
      'name': 'HDFC Small Cap Fund Direct Growth',
      'category': 'Small Cap',
      'nav': 52.34,
      'totalReturn': 20.1,
      'annualizedReturn': 16.8,
      'volatility': 24.7,
      'sharpeRatio': 0.72,
      'beta': 0.92,
      'maxDrawdown': -14.2,
      'var95': -9.1,
      'sortinoRatio': 0.98,
      'calmarRatio': 1.18,
      'jensenAlpha': 2.8,
      'trackingError': 5.2,
      'informationRatio': 0.54,
      'treynorRatio': 0.12,
      'excessReturn': 4.1,
      'correlation': 0.82,
      'riskProfile': 'Aggressive',
      'personalizedScore': 0.0,
    },
    {
      'name': 'SBI Small Cap Fund Direct Growth',
      'category': 'Small Cap',
      'nav': 38.91,
      'totalReturn': 16.8,
      'annualizedReturn': 14.1,
      'volatility': 20.5,
      'sharpeRatio': 0.61,
      'beta': 0.78,
      'maxDrawdown': -10.8,
      'var95': -7.3,
      'sortinoRatio': 0.85,
      'calmarRatio': 1.31,
      'jensenAlpha': 1.9,
      'trackingError': 3.8,
      'informationRatio': 0.42,
      'treynorRatio': 0.10,
      'excessReturn': 2.7,
      'correlation': 0.75,
      'riskProfile': 'Conservative',
      'personalizedScore': 0.0,
    },
    {
      'name': 'ICICI Prudential Small Cap Fund Direct Growth',
      'category': 'Small Cap',
      'nav': 41.23,
      'totalReturn': 19.2,
      'annualizedReturn': 15.9,
      'volatility': 23.1,
      'sharpeRatio': 0.65,
      'beta': 0.88,
      'maxDrawdown': -13.1,
      'var95': -8.7,
      'sortinoRatio': 0.89,
      'calmarRatio': 1.21,
      'jensenAlpha': 2.3,
      'trackingError': 4.9,
      'informationRatio': 0.49,
      'treynorRatio': 0.11,
      'excessReturn': 3.5,
      'correlation': 0.79,
      'riskProfile': 'Moderate',
      'personalizedScore': 0.0,
    },
    {
      'name': 'Kotak Small Cap Fund Direct Growth',
      'category': 'Small Cap',
      'nav': 47.89,
      'totalReturn': 21.5,
      'annualizedReturn': 17.3,
      'volatility': 26.2,
      'sharpeRatio': 0.74,
      'beta': 0.95,
      'maxDrawdown': -15.8,
      'var95': -10.2,
      'sortinoRatio': 1.02,
      'calmarRatio': 1.09,
      'jensenAlpha': 3.1,
      'trackingError': 5.8,
      'informationRatio': 0.58,
      'treynorRatio': 0.13,
      'excessReturn': 4.8,
      'correlation': 0.85,
      'riskProfile': 'Aggressive',
      'personalizedScore': 0.0,
    },
    {
      'name': 'Nippon India Small Cap Fund Direct Growth',
      'category': 'Small Cap',
      'nav': 43.56,
      'totalReturn': 17.9,
      'annualizedReturn': 14.8,
      'volatility': 21.8,
      'sharpeRatio': 0.63,
      'beta': 0.82,
      'maxDrawdown': -11.5,
      'var95': -7.8,
      'sortinoRatio': 0.87,
      'calmarRatio': 1.29,
      'jensenAlpha': 2.0,
      'trackingError': 4.2,
      'informationRatio': 0.44,
      'treynorRatio': 0.10,
      'excessReturn': 2.9,
      'correlation': 0.76,
      'riskProfile': 'Conservative',
      'personalizedScore': 0.0,
    },
    {
      'name': 'Tata Small Cap Fund Direct Growth',
      'category': 'Small Cap',
      'nav': 39.78,
      'totalReturn': 19.8,
      'annualizedReturn': 16.2,
      'volatility': 25.1,
      'sharpeRatio': 0.70,
      'beta': 0.90,
      'maxDrawdown': -13.8,
      'var95': -9.5,
      'sortinoRatio': 0.95,
      'calmarRatio': 1.17,
      'jensenAlpha': 2.6,
      'trackingError': 5.1,
      'informationRatio': 0.51,
      'treynorRatio': 0.12,
      'excessReturn': 3.8,
      'correlation': 0.81,
      'riskProfile': 'Moderate',
      'personalizedScore': 0.0,
    },
    
    // Large Cap Funds
    {
      'name': 'HDFC Top 100 Fund Direct Growth',
      'category': 'Large Cap',
      'nav': 125.45,
      'totalReturn': 12.8,
      'annualizedReturn': 10.5,
      'volatility': 15.2,
      'sharpeRatio': 0.75,
      'beta': 0.95,
      'maxDrawdown': -8.5,
      'var95': -5.8,
      'sortinoRatio': 1.05,
      'calmarRatio': 1.24,
      'jensenAlpha': 1.8,
      'trackingError': 2.8,
      'informationRatio': 0.64,
      'treynorRatio': 0.09,
      'excessReturn': 2.1,
      'correlation': 0.92,
      'riskProfile': 'Conservative',
      'personalizedScore': 0.0,
    },
    {
      'name': 'ICICI Prudential Bluechip Fund Direct Growth',
      'category': 'Large Cap',
      'nav': 98.32,
      'totalReturn': 13.2,
      'annualizedReturn': 11.1,
      'volatility': 16.8,
      'sharpeRatio': 0.72,
      'beta': 0.98,
      'maxDrawdown': -9.2,
      'var95': -6.1,
      'sortinoRatio': 1.02,
      'calmarRatio': 1.21,
      'jensenAlpha': 1.9,
      'trackingError': 3.1,
      'informationRatio': 0.61,
      'treynorRatio': 0.08,
      'excessReturn': 2.3,
      'correlation': 0.94,
      'riskProfile': 'Conservative',
      'personalizedScore': 0.0,
    },
    {
      'name': 'SBI Bluechip Fund Direct Growth',
      'category': 'Large Cap',
      'nav': 112.67,
      'totalReturn': 14.5,
      'annualizedReturn': 12.3,
      'volatility': 18.5,
      'sharpeRatio': 0.78,
      'beta': 1.02,
      'maxDrawdown': -10.1,
      'var95': -6.8,
      'sortinoRatio': 1.08,
      'calmarRatio': 1.22,
      'jensenAlpha': 2.2,
      'trackingError': 3.5,
      'informationRatio': 0.63,
      'treynorRatio': 0.10,
      'excessReturn': 2.8,
      'correlation': 0.91,
      'riskProfile': 'Moderate',
      'personalizedScore': 0.0,
    },
    
    // Mid Cap Funds
    {
      'name': 'Axis Midcap Fund Direct Growth',
      'category': 'Mid Cap',
      'nav': 67.89,
      'totalReturn': 16.8,
      'annualizedReturn': 14.2,
      'volatility': 20.1,
      'sharpeRatio': 0.71,
      'beta': 0.88,
      'maxDrawdown': -11.5,
      'var95': -7.2,
      'sortinoRatio': 0.98,
      'calmarRatio': 1.23,
      'jensenAlpha': 2.4,
      'trackingError': 4.1,
      'informationRatio': 0.58,
      'treynorRatio': 0.11,
      'excessReturn': 3.1,
      'correlation': 0.85,
      'riskProfile': 'Moderate',
      'personalizedScore': 0.0,
    },
    {
      'name': 'HDFC Mid-Cap Opportunities Fund Direct Growth',
      'category': 'Mid Cap',
      'nav': 89.45,
      'totalReturn': 18.2,
      'annualizedReturn': 15.8,
      'volatility': 22.8,
      'sharpeRatio': 0.76,
      'beta': 0.92,
      'maxDrawdown': -12.8,
      'var95': -8.1,
      'sortinoRatio': 1.03,
      'calmarRatio': 1.23,
      'jensenAlpha': 2.7,
      'trackingError': 4.8,
      'informationRatio': 0.62,
      'treynorRatio': 0.12,
      'excessReturn': 3.5,
      'correlation': 0.87,
      'riskProfile': 'Moderate',
      'personalizedScore': 0.0,
    },
    {
      'name': 'Kotak Emerging Equity Fund Direct Growth',
      'category': 'Mid Cap',
      'nav': 78.23,
      'totalReturn': 19.5,
      'annualizedReturn': 16.9,
      'volatility': 24.2,
      'sharpeRatio': 0.79,
      'beta': 0.94,
      'maxDrawdown': -13.5,
      'var95': -8.9,
      'sortinoRatio': 1.06,
      'calmarRatio': 1.25,
      'jensenAlpha': 3.1,
      'trackingError': 5.2,
      'informationRatio': 0.65,
      'treynorRatio': 0.13,
      'excessReturn': 3.9,
      'correlation': 0.89,
      'riskProfile': 'Aggressive',
      'personalizedScore': 0.0,
    },
    
    // Multi Cap Funds
    {
      'name': 'Axis Growth Opportunities Fund Direct Growth',
      'category': 'Multi Cap',
      'nav': 95.67,
      'totalReturn': 17.2,
      'annualizedReturn': 14.8,
      'volatility': 19.8,
      'sharpeRatio': 0.74,
      'beta': 0.89,
      'maxDrawdown': -10.8,
      'var95': -6.9,
      'sortinoRatio': 1.01,
      'calmarRatio': 1.37,
      'jensenAlpha': 2.5,
      'trackingError': 3.9,
      'informationRatio': 0.64,
      'treynorRatio': 0.11,
      'excessReturn': 3.2,
      'correlation': 0.86,
      'riskProfile': 'Moderate',
      'personalizedScore': 0.0,
    },
    {
      'name': 'ICICI Prudential Multicap Fund Direct Growth',
      'category': 'Multi Cap',
      'nav': 87.34,
      'totalReturn': 16.5,
      'annualizedReturn': 14.1,
      'volatility': 18.9,
      'sharpeRatio': 0.72,
      'beta': 0.87,
      'maxDrawdown': -10.2,
      'var95': -6.5,
      'sortinoRatio': 0.99,
      'calmarRatio': 1.38,
      'jensenAlpha': 2.3,
      'trackingError': 3.7,
      'informationRatio': 0.62,
      'treynorRatio': 0.10,
      'excessReturn': 3.0,
      'correlation': 0.84,
      'riskProfile': 'Moderate',
      'personalizedScore': 0.0,
    },
    
    // Sector Funds
    {
      'name': 'HDFC Technology Fund Direct Growth',
      'category': 'Sector - Technology',
      'nav': 156.78,
      'totalReturn': 25.6,
      'annualizedReturn': 22.1,
      'volatility': 28.5,
      'sharpeRatio': 0.85,
      'beta': 1.15,
      'maxDrawdown': -18.2,
      'var95': -12.8,
      'sortinoRatio': 1.18,
      'calmarRatio': 1.21,
      'jensenAlpha': 4.2,
      'trackingError': 8.5,
      'informationRatio': 0.49,
      'treynorRatio': 0.16,
      'excessReturn': 5.8,
      'correlation': 0.75,
      'riskProfile': 'Aggressive',
      'personalizedScore': 0.0,
    },
    {
      'name': 'ICICI Prudential Banking & Financial Services Fund Direct Growth',
      'category': 'Sector - Banking',
      'nav': 134.56,
      'totalReturn': 14.8,
      'annualizedReturn': 12.5,
      'volatility': 21.2,
      'sharpeRatio': 0.68,
      'beta': 1.08,
      'maxDrawdown': -14.5,
      'var95': -9.2,
      'sortinoRatio': 0.92,
      'calmarRatio': 0.86,
      'jensenAlpha': 1.8,
      'trackingError': 6.8,
      'informationRatio': 0.26,
      'treynorRatio': 0.08,
      'excessReturn': 2.1,
      'correlation': 0.82,
      'riskProfile': 'Moderate',
      'personalizedScore': 0.0,
    },
    
    // International Funds
    {
      'name': 'HDFC Global Opportunities Fund Direct Growth',
      'category': 'International',
      'nav': 45.23,
      'totalReturn': 11.2,
      'annualizedReturn': 9.8,
      'volatility': 16.5,
      'sharpeRatio': 0.65,
      'beta': 0.72,
      'maxDrawdown': -9.8,
      'var95': -6.2,
      'sortinoRatio': 0.88,
      'calmarRatio': 1.00,
      'jensenAlpha': 1.2,
      'trackingError': 5.2,
      'informationRatio': 0.23,
      'treynorRatio': 0.07,
      'excessReturn': 1.5,
      'correlation': 0.65,
      'riskProfile': 'Conservative',
      'personalizedScore': 0.0,
    },
    {
      'name': 'ICICI Prudential US Bluechip Equity Fund Direct Growth',
      'category': 'International',
      'nav': 38.91,
      'totalReturn': 13.5,
      'annualizedReturn': 11.9,
      'volatility': 18.2,
      'sharpeRatio': 0.71,
      'beta': 0.78,
      'maxDrawdown': -11.2,
      'var95': -7.1,
      'sortinoRatio': 0.95,
      'calmarRatio': 1.06,
      'jensenAlpha': 1.8,
      'trackingError': 5.8,
      'informationRatio': 0.31,
      'treynorRatio': 0.09,
      'excessReturn': 2.2,
      'correlation': 0.68,
      'riskProfile': 'Moderate',
      'personalizedScore': 0.0,
    },
    
    // Debt Funds
    {
      'name': 'HDFC Corporate Bond Fund Direct Growth',
      'category': 'Debt - Corporate Bond',
      'nav': 25.67,
      'totalReturn': 8.5,
      'annualizedReturn': 7.2,
      'volatility': 4.8,
      'sharpeRatio': 0.45,
      'beta': 0.12,
      'maxDrawdown': -2.1,
      'var95': -1.5,
      'sortinoRatio': 0.68,
      'calmarRatio': 3.43,
      'jensenAlpha': 0.8,
      'trackingError': 1.2,
      'informationRatio': 0.67,
      'treynorRatio': 0.02,
      'excessReturn': 1.2,
      'correlation': 0.15,
      'riskProfile': 'Conservative',
      'personalizedScore': 0.0,
    },
    {
      'name': 'ICICI Prudential All Seasons Bond Fund Direct Growth',
      'category': 'Debt - Dynamic Bond',
      'nav': 28.45,
      'totalReturn': 9.2,
      'annualizedReturn': 7.8,
      'volatility': 5.2,
      'sharpeRatio': 0.52,
      'beta': 0.15,
      'maxDrawdown': -2.8,
      'var95': -1.8,
      'sortinoRatio': 0.72,
      'calmarRatio': 2.79,
      'jensenAlpha': 1.1,
      'trackingError': 1.5,
      'informationRatio': 0.73,
      'treynorRatio': 0.03,
      'excessReturn': 1.8,
      'correlation': 0.18,
      'riskProfile': 'Conservative',
      'personalizedScore': 0.0,
    },
  ];

  // Risk profile configurations (similar to Python project)
  static const Map<String, Map<String, double>> _riskProfiles = {
    'Conservative': {
      'volatilityWeight': 0.4,
      'returnWeight': 0.2,
      'sharpeWeight': 0.3,
      'drawdownWeight': 0.1,
      'maxVolatility': 0.35, // Further increased to allow more funds
      'minSharpe': 0.1, // Further reduced to allow more funds
    },
    'Moderate': {
      'volatilityWeight': 0.25,
      'returnWeight': 0.3,
      'sharpeWeight': 0.3,
      'drawdownWeight': 0.15,
      'maxVolatility': 0.40, // Further increased to allow more funds
      'minSharpe': 0.0, // Further reduced to allow more funds
    },
    'Aggressive': {
      'volatilityWeight': 0.15,
      'returnWeight': 0.4,
      'sharpeWeight': 0.25,
      'drawdownWeight': 0.2,
      'maxVolatility': 0.50, // Further increased to allow more funds
      'minSharpe': -0.5, // Allow negative Sharpe ratios for aggressive funds
    },
  };

  static const Map<String, Map<String, double>> _investmentHorizons = {
    'Short-term (1-3 years)': {'minSharpe': 0.2, 'volatilityPenalty': 1.2}, // Further reduced
    'Medium-term (3-7 years)': {'minSharpe': 0.0, 'volatilityPenalty': 1.0}, // Further reduced
    'Long-term (7+ years)': {'minSharpe': -0.2, 'volatilityPenalty': 0.8}, // Further reduced
  };

  // Fetch all funds (currently returns sample data)
  Future<List<Fund>> getAllFunds() async {
    try {
      // Simulate API delay
      await Future.delayed(Duration(milliseconds: 500));
      
      // Return sample data with proper error handling
      final List<Fund> funds = [];
      for (final fundData in _sampleFunds) {
        try {
          final fund = Fund.fromJson(fundData);
          funds.add(fund);
        } catch (e) {
          print('Error parsing fund data: $e');
          // Continue with other funds
        }
      }
      
      if (funds.isEmpty) {
        throw Exception('No valid fund data available');
      }
      
      return funds;
    } catch (e) {
      throw Exception('Failed to fetch funds: $e');
    }
  }

  // Calculate personalized score for a fund
  double calculatePersonalizedScore(
    Fund fund,
    String riskProfile,
    String investmentHorizon,
    double investmentAmount,
  ) {
    try {
      final profile = _riskProfiles[riskProfile];
      final horizon = _investmentHorizons[investmentHorizon];
      
      if (profile == null || horizon == null) {
        return 0.0;
      }

      // Normalize metrics
      final annualizedReturn = fund.annualizedReturn / 100;
      final volatility = fund.volatility / 100;
      final sharpeRatio = fund.sharpeRatio;
      final maxDrawdown = (fund.maxDrawdown.abs()) / 100;

      // Apply filters with more lenient criteria
      if (volatility > profile['maxVolatility']!) {
        print('Fund ${fund.name} filtered out: volatility ${volatility.toStringAsFixed(3)} > ${profile['maxVolatility']}');
        return 0.0;
      }

      if (sharpeRatio < horizon['minSharpe']!) {
        print('Fund ${fund.name} filtered out: Sharpe ratio ${sharpeRatio.toStringAsFixed(3)} < ${horizon['minSharpe']}');
        return 0.0;
      }

      // Calculate weighted score
      double score = 0.0;

      // Return component
      score += (annualizedReturn * profile['returnWeight']!);

      // Volatility component (inverse - lower is better)
      final volatilityScore = 1 - (volatility / profile['maxVolatility']!);
      score += (volatilityScore * profile['volatilityWeight']! * horizon['volatilityPenalty']!);

      // Sharpe ratio component
      final sharpeScore = (sharpeRatio / 2).clamp(0.0, 1.0); // Normalize to 0-1
      score += (sharpeScore * profile['sharpeWeight']!);

      // Drawdown component (inverse - lower is better)
      final drawdownScore = 1 - (maxDrawdown / 0.5); // Assume max acceptable drawdown is 50%
      score += (drawdownScore.clamp(0.0, 1.0) * profile['drawdownWeight']!);

      return score.clamp(0.0, 1.0); // Ensure score is between 0 and 1
    } catch (e) {
      print('Error calculating personalized score: $e');
      return 0.0;
    }
  }

  // Generate personalized recommendations
  Future<Portfolio> generateRecommendations({
    required String riskProfile,
    required String investmentHorizon,
    required double investmentAmount,
    required String portfolioName,
  }) async {
    try {
      final funds = await getAllFunds();
      final List<FundRecommendation> recommendations = [];
      final List<Fund> scoredFunds = [];

      // Calculate personalized scores
      for (final fund in funds) {
        final score = calculatePersonalizedScore(
          fund,
          riskProfile,
          investmentHorizon,
          investmentAmount,
        );
        
        print('Fund: ${fund.name}, Score: $score');
        
        if (score > 0) {
          scoredFunds.add(fund.copyWith(personalizedScore: score));
        }
      }
      
      print('Funds with positive scores: ${scoredFunds.length}');

      // Sort by score and take top 3-5 funds
      scoredFunds.sort((a, b) => b.personalizedScore.compareTo(a.personalizedScore));
      
      // If no funds match strict criteria, use top funds by different metrics
      List<Fund> selectedFunds;
      if (scoredFunds.isEmpty) {
        // Fallback: select top funds by different criteria
        selectedFunds = _getFallbackFunds(funds, riskProfile);
      } else {
        // Use intelligent fund selection for diversity
        selectedFunds = _selectDiverseFunds(scoredFunds, riskProfile, investmentHorizon);
      }

      // If still no funds, use all available funds
      if (selectedFunds.isEmpty) {
        selectedFunds = funds.take(3).toList();
      }

      if (selectedFunds.isEmpty) {
        throw Exception('No suitable funds found for the given risk profile and investment horizon.');
      }

      // Calculate allocations using Modern Portfolio Theory principles
      final allocations = _calculateOptimalAllocations(selectedFunds, investmentAmount);

      // Create recommendations
      for (int i = 0; i < selectedFunds.length; i++) {
        final fund = selectedFunds[i];
        final allocation = allocations[i];
        
        recommendations.add(FundRecommendation(
          fund: fund,
          allocationPercentage: allocation['percentage'] as double,
          allocationAmount: allocation['amount'] as double,
          reasoning: _generateReasoning(fund, riskProfile, investmentHorizon),
          expectedReturn: fund.annualizedReturn,
          expectedRisk: fund.volatility,
        ));
      }

      // Calculate portfolio metrics
      final portfolioReturn = _calculatePortfolioReturn(recommendations);
      final portfolioRisk = _calculatePortfolioRisk(recommendations);

      return Portfolio(
        name: portfolioName,
        totalAmount: investmentAmount,
        recommendations: recommendations,
        expectedReturn: portfolioReturn,
        expectedRisk: portfolioRisk,
        riskProfile: riskProfile,
        investmentHorizon: investmentHorizon,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to generate recommendations: $e');
    }
  }

  // Intelligent fund selection for diversity
  List<Fund> _selectDiverseFunds(List<Fund> scoredFunds, String riskProfile, String investmentHorizon) {
    final List<Fund> selectedFunds = [];
    final Set<String> selectedCategories = {};
    final Set<String> selectedFundNames = {};
    
    // First, select the top scoring fund
    if (scoredFunds.isNotEmpty) {
      selectedFunds.add(scoredFunds.first);
      selectedCategories.add(scoredFunds.first.category);
      selectedFundNames.add(scoredFunds.first.name);
    }
    
    // Then select funds from different categories for diversification
    for (final fund in scoredFunds.skip(1)) {
      if (selectedFunds.length >= 5) break; // Limit to 5 funds
      
      // Prefer funds from different categories
      if (!selectedCategories.contains(fund.category)) {
        selectedFunds.add(fund);
        selectedCategories.add(fund.category);
        selectedFundNames.add(fund.name);
      }
    }
    
    // If we still need more funds, add the best remaining ones
    if (selectedFunds.length < 3) {
      for (final fund in scoredFunds) {
        if (selectedFunds.length >= 3) break;
        if (!selectedFundNames.contains(fund.name)) {
          selectedFunds.add(fund);
          selectedFundNames.add(fund.name);
        }
      }
    }
    
    // Ensure we have at least 3 funds
    if (selectedFunds.length < 3 && scoredFunds.length >= 3) {
      for (final fund in scoredFunds) {
        if (selectedFunds.length >= 3) break;
        if (!selectedFundNames.contains(fund.name)) {
          selectedFunds.add(fund);
        }
      }
    }
    
    return selectedFunds;
  }

  // Fallback method to get funds when strict criteria don't match
  List<Fund> _getFallbackFunds(List<Fund> funds, String riskProfile) {
    final List<Fund> fallbackFunds = [];
    
    // Get funds by risk profile first
    final riskProfileFunds = funds.where((f) => f.riskProfile == riskProfile).toList();
    
    if (riskProfileFunds.isNotEmpty) {
      // Sort by Sharpe ratio and take top 2
      riskProfileFunds.sort((a, b) => b.sharpeRatio.compareTo(a.sharpeRatio));
      fallbackFunds.addAll(riskProfileFunds.take(2));
    }
    
    // If still not enough, add funds with best Sharpe ratio
    if (fallbackFunds.length < 3) {
      final remainingFunds = funds.where((f) => !fallbackFunds.contains(f)).toList();
      remainingFunds.sort((a, b) => b.sharpeRatio.compareTo(a.sharpeRatio));
      fallbackFunds.addAll(remainingFunds.take(3 - fallbackFunds.length));
    }
    
    // If still not enough, add any remaining funds
    if (fallbackFunds.length < 3) {
      final allFunds = funds.where((f) => !fallbackFunds.contains(f)).toList();
      fallbackFunds.addAll(allFunds.take(3 - fallbackFunds.length));
    }
    
    return fallbackFunds;
  }

  // Calculate optimal allocations using simplified Modern Portfolio Theory
  List<Map<String, double>> _calculateOptimalAllocations(List<Fund> funds, double totalAmount) {
    final allocations = <Map<String, double>>[];
    
    // Simple allocation strategy based on scores
    final totalScore = funds.fold(0.0, (sum, fund) => sum + fund.personalizedScore);
    
    if (totalScore == 0) {
      // Equal allocation if no scores
      final equalPercentage = 100.0 / funds.length;
      for (final fund in funds) {
        allocations.add({
          'percentage': equalPercentage,
          'amount': (equalPercentage / 100) * totalAmount,
        });
      }
    } else {
      for (final fund in funds) {
        final percentage = (fund.personalizedScore / totalScore) * 100;
        final amount = (percentage / 100) * totalAmount;
        
        allocations.add({
          'percentage': percentage,
          'amount': amount,
        });
      }
    }
    
    return allocations;
  }

  // Generate reasoning for recommendation
  String _generateReasoning(Fund fund, String riskProfile, String investmentHorizon) {
    final reasons = <String>[];
    
    if (fund.sharpeRatio > 0.7) {
      reasons.add('Excellent risk-adjusted returns');
    } else if (fund.sharpeRatio > 0.5) {
      reasons.add('Good risk-adjusted returns');
    } else if (fund.sharpeRatio > 0.3) {
      reasons.add('Acceptable risk-adjusted returns');
    }
    
    if (fund.volatility < 20) {
      reasons.add('Low volatility suitable for $riskProfile investors');
    } else if (fund.volatility < 25) {
      reasons.add('Moderate volatility appropriate for $riskProfile profile');
    } else if (fund.volatility < 30) {
      reasons.add('Higher volatility but manageable for $riskProfile profile');
    }
    
    if (fund.annualizedReturn > 15) {
      reasons.add('Strong historical performance');
    } else if (fund.annualizedReturn > 12) {
      reasons.add('Good historical performance');
    }
    
    if (fund.maxDrawdown.abs() < 12) {
      reasons.add('Controlled downside risk');
    } else if (fund.maxDrawdown.abs() < 15) {
      reasons.add('Moderate downside risk');
    }
    
    if (reasons.isEmpty) {
      reasons.add('Balanced performance across key metrics');
    }
    
    return reasons.join('. ');
  }

  // Calculate portfolio return
  double _calculatePortfolioReturn(List<FundRecommendation> recommendations) {
    double weightedReturn = 0;
    double totalAllocation = 0;
    
    for (final rec in recommendations) {
      weightedReturn += (rec.allocationPercentage / 100) * rec.expectedReturn;
      totalAllocation += rec.allocationPercentage;
    }
    
    return totalAllocation > 0 ? weightedReturn : 0;
  }

  // Calculate portfolio risk (simplified)
  double _calculatePortfolioRisk(List<FundRecommendation> recommendations) {
    double weightedRisk = 0;
    double totalAllocation = 0;
    
    for (final rec in recommendations) {
      weightedRisk += (rec.allocationPercentage / 100) * rec.expectedRisk;
      totalAllocation += rec.allocationPercentage;
    }
    
    return totalAllocation > 0 ? weightedRisk : 0;
  }

  // Get fund performance data for charts
  Future<Map<String, List<double>>> getFundPerformanceData(String fundName) async {
    try {
      // Simulate performance data (in real app, this would come from API)
      await Future.delayed(Duration(milliseconds: 300));
      
      final random = Random();
      final List<double> navData = [];
      final List<double> benchmarkData = [];
      
      double nav = 100;
      double benchmark = 10000;
      
      for (int i = 0; i < 252; i++) { // 1 year of trading days
        final navReturn = (random.nextDouble() - 0.5) * 0.04; // ±2% daily return
        final benchmarkReturn = (random.nextDouble() - 0.5) * 0.02; // ±1% daily return
        
        nav *= (1 + navReturn);
        benchmark *= (1 + benchmarkReturn);
        
        navData.add(nav);
        benchmarkData.add(benchmark);
      }
      
      return {
        'nav': navData,
        'benchmark': benchmarkData,
      };
    } catch (e) {
      throw Exception('Failed to load performance data: $e');
    }
  }
} 