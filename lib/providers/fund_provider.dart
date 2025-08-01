import 'package:flutter/foundation.dart';
import '../models/fund_model.dart';
import '../services/fund_analysis_service.dart';
import '../services/ai_recommendation_service.dart';
class FundProvider with ChangeNotifier {
  final FundAnalysisService _analysisService = FundAnalysisService();
  final AIRecommendationService _aiService = AIRecommendationService();
  
  List<Fund> _funds = [];
  Portfolio? _currentPortfolio;
  bool _isLoading = false;
  String? _error;
  
  // User preferences
  String _selectedRiskProfile = 'Moderate';
  String _selectedInvestmentHorizon = 'Medium-term (3-7 years)';
  double _investmentAmount = 100000;
  String _portfolioName = 'My Portfolio';
  
  // AI recommendation settings
  bool _useAIRecommendations = false;
  Map<String, dynamic>? _aiInsights;

  // Getters
  List<Fund> get funds => _funds;
  Portfolio? get currentPortfolio => _currentPortfolio;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedRiskProfile => _selectedRiskProfile;
  String get selectedInvestmentHorizon => _selectedInvestmentHorizon;
  double get investmentAmount => _investmentAmount;
  String get portfolioName => _portfolioName;
  bool get useAIRecommendations => _useAIRecommendations;
  Map<String, dynamic>? get aiInsights => _aiInsights;

  // Risk profiles and investment horizons
  static const List<String> riskProfiles = ['Conservative', 'Moderate', 'Aggressive'];
  static const List<String> investmentHorizons = [
    'Short-term (1-3 years)',
    'Medium-term (3-7 years)',
    'Long-term (7+ years)',
  ];

  // Initialize the provider
  Future<void> initialize() async {
    try {
      await loadFunds();
    } catch (e) {
      _setError('Failed to initialize: $e');
    }
  }

  // Load all funds
  Future<void> loadFunds() async {
    _setLoading(true);
    _clearError();
    
    try {
      _funds = await _analysisService.getAllFunds();
      
      if (_funds.isEmpty) {
        _setError('No funds available. Please try again later.');
      } else {
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to load funds: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Generate recommendations
  Future<void> generateRecommendations() async {
    _setLoading(true);
    _clearError();
    
    try {
      // Validate inputs
      if (_investmentAmount <= 0) {
        throw Exception('Investment amount must be greater than 0');
      }
      
      if (_portfolioName.trim().isEmpty) {
        throw Exception('Portfolio name cannot be empty');
      }
      
      // Ensure funds are loaded
      if (_funds.isEmpty) {
        await loadFunds();
        if (_funds.isEmpty) {
          throw Exception('No funds available for recommendations');
        }
      }
      
      print('Generating recommendations with:');
      print('Risk Profile: $_selectedRiskProfile');
      print('Investment Horizon: $_selectedInvestmentHorizon');
      print('Investment Amount: $_investmentAmount');
      print('Portfolio Name: $_portfolioName');
      print('Use AI: $_useAIRecommendations');
      print('Available funds: ${_funds.length}');
      
      if (_useAIRecommendations) {
        await _generateAIRecommendations();
      } else {
        await _generateTraditionalRecommendations();
      }
      
      notifyListeners();
    } catch (e) {
      print('Error generating recommendations: $e');
      _setError('Failed to generate recommendations: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Generate traditional recommendations
  Future<void> _generateTraditionalRecommendations() async {
    _currentPortfolio = await _analysisService.generateRecommendations(
      riskProfile: _selectedRiskProfile,
      investmentHorizon: _selectedInvestmentHorizon,
      investmentAmount: _investmentAmount,
      portfolioName: _portfolioName,
    );
    
    if (_currentPortfolio == null) {
      throw Exception('Failed to generate portfolio');
    }
    
    print('Generated traditional portfolio with ${_currentPortfolio!.recommendations.length} recommendations');
    
    if (_currentPortfolio!.recommendations.isEmpty) {
      throw Exception('No suitable funds found for your preferences. Try adjusting your risk profile or investment horizon.');
    }
  }

  // Generate AI-powered recommendations
  Future<void> _generateAIRecommendations() async {
    // First get traditional recommendations to calculate base scores
    await _generateTraditionalRecommendations();
    
    // Then enhance with AI
    final aiRecommendations = await _aiService.generateAIRecommendations(
      availableFunds: _funds,
      riskProfile: _selectedRiskProfile,
      investmentHorizon: _selectedInvestmentHorizon,
      investmentAmount: _investmentAmount,
      portfolioName: _portfolioName,
    );
    
    if (aiRecommendations.isEmpty) {
      throw Exception('AI failed to generate recommendations');
    }
    
    // Calculate portfolio metrics
    final portfolioReturn = _calculatePortfolioReturn(aiRecommendations);
    final portfolioRisk = _calculatePortfolioRisk(aiRecommendations);
    
    // Create new portfolio with AI recommendations
    _currentPortfolio = Portfolio(
      name: _portfolioName,
      totalAmount: _investmentAmount,
      recommendations: aiRecommendations,
      expectedReturn: portfolioReturn,
      expectedRisk: portfolioRisk,
      riskProfile: _selectedRiskProfile,
      investmentHorizon: _selectedInvestmentHorizon,
      createdAt: DateTime.now(),
    );
    
    // Get AI insights with real market analysis
    _aiInsights = await _getRealAIInsights();
    
    print('Generated AI portfolio with ${_currentPortfolio!.recommendations.length} recommendations');
  }

  // Update user preferences
  void updateRiskProfile(String riskProfile) {
    if (riskProfiles.contains(riskProfile)) {
      _selectedRiskProfile = riskProfile;
      print('Risk profile updated to: $riskProfile');
      notifyListeners();
    }
  }

  void updateInvestmentHorizon(String horizon) {
    if (investmentHorizons.contains(horizon)) {
      _selectedInvestmentHorizon = horizon;
      print('Investment horizon updated to: $horizon');
      notifyListeners();
    }
  }

  void updateInvestmentAmount(double amount) {
    if (amount > 0) {
      _investmentAmount = amount;
      print('Investment amount updated to: $amount');
      notifyListeners();
    }
  }

  void updatePortfolioName(String name) {
    if (name.trim().isNotEmpty) {
      _portfolioName = name.trim();
      print('Portfolio name updated to: $_portfolioName');
      notifyListeners();
    }
  }

  // Toggle AI recommendations
  void toggleAIRecommendations(bool useAI) {
    _useAIRecommendations = useAI;
    print('AI recommendations ${useAI ? 'enabled' : 'disabled'}');
    notifyListeners();
  }

  // Get funds filtered by risk profile
  List<Fund> getFundsByRiskProfile(String riskProfile) {
    return _funds.where((fund) => fund.riskProfile == riskProfile).toList();
  }

  // Get top performing funds
  List<Fund> getTopPerformingFunds({int limit = 5}) {
    if (_funds.isEmpty) return [];
    
    final sortedFunds = List<Fund>.from(_funds);
    sortedFunds.sort((a, b) => b.annualizedReturn.compareTo(a.annualizedReturn));
    return sortedFunds.take(limit).toList();
  }

  // Get funds with best Sharpe ratio
  List<Fund> getBestSharpeRatioFunds({int limit = 5}) {
    if (_funds.isEmpty) return [];
    
    final sortedFunds = List<Fund>.from(_funds);
    sortedFunds.sort((a, b) => b.sharpeRatio.compareTo(a.sharpeRatio));
    return sortedFunds.take(limit).toList();
  }

  // Get top recommended funds based on current preferences
  List<Fund> getTopRecommendedFunds({int limit = 5}) {
    if (_funds.isEmpty) return [];
    
    final personalizedFunds = getFundsWithPersonalizedScores();
    if (personalizedFunds.isNotEmpty) {
      return personalizedFunds.take(limit).toList();
    }
    
    // Fallback to top performing funds if no personalized scores
    return getTopPerformingFunds(limit: limit);
  }

  // Check if recommendations are available for current preferences
  bool hasRecommendations() {
    if (_funds.isEmpty) return false;
    
    final personalizedFunds = getFundsWithPersonalizedScores();
    return personalizedFunds.isNotEmpty;
  }

  // Get funds with lowest volatility
  List<Fund> getLowestVolatilityFunds({int limit = 5}) {
    if (_funds.isEmpty) return [];
    
    final sortedFunds = List<Fund>.from(_funds);
    sortedFunds.sort((a, b) => a.volatility.compareTo(b.volatility));
    return sortedFunds.take(limit).toList();
  }

  // Search funds by name
  List<Fund> searchFunds(String query) {
    if (query.isEmpty) return _funds;
    
    return _funds.where((fund) => 
      fund.name.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  // Get fund performance data
  Future<Map<String, List<double>>> getFundPerformanceData(String fundName) async {
    try {
      return await _analysisService.getFundPerformanceData(fundName);
    } catch (e) {
      _setError('Failed to load performance data: $e');
      return {'nav': [], 'benchmark': []};
    }
  }

  // Calculate personalized scores for current preferences
  List<Fund> getFundsWithPersonalizedScores() {
    if (_funds.isEmpty) return [];
    
    final scoredFunds = _funds.map((fund) {
      try {
        final score = _analysisService.calculatePersonalizedScore(
          fund,
          _selectedRiskProfile,
          _selectedInvestmentHorizon,
          _investmentAmount,
        );
        return fund.copyWith(personalizedScore: score);
      } catch (e) {
        // Return fund with 0 score if calculation fails
        return fund.copyWith(personalizedScore: 0.0);
      }
    }).where((fund) => fund.personalizedScore > 0)
      .toList()
      ..sort((a, b) => b.personalizedScore.compareTo(a.personalizedScore));
    
    print('Personalized funds found: ${scoredFunds.length}');
    return scoredFunds;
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

  // Calculate portfolio risk
  double _calculatePortfolioRisk(List<FundRecommendation> recommendations) {
    double weightedRisk = 0;
    double totalAllocation = 0;
    
    for (final rec in recommendations) {
      weightedRisk += (rec.allocationPercentage / 100) * rec.expectedRisk;
      totalAllocation += rec.allocationPercentage;
    }
    
    return totalAllocation > 0 ? weightedRisk : 0;
  }

  // Get real AI insights based on current market conditions and fund performance
  Future<Map<String, dynamic>> _getRealAIInsights() async {
    try {
      // Analyze current fund performance to determine market sentiment
      final marketSentiment = _analyzeMarketSentiment();
      
      // Analyze economic conditions based on fund performance patterns
      final economicConditions = _analyzeEconomicConditions();
      
      // Get AI insights with real data
      final insights = _aiService.getAIInsights(
        riskProfile: _selectedRiskProfile,
        investmentHorizon: _selectedInvestmentHorizon,
        marketSentiment: marketSentiment,
        economicConditions: economicConditions,
      );
      
      // Add fund-specific insights
      insights['fund_analysis'] = _getFundSpecificInsights();
      insights['portfolio_optimization'] = _getPortfolioOptimizationInsights();
      insights['market_trends'] = _getMarketTrendInsights();
      
      return insights;
    } catch (e) {
      print('Error getting AI insights: $e');
      // Return basic insights if analysis fails
      return {
        'market_sentiment': 0.5,
        'economic_outlook': 'Market analysis temporarily unavailable',
        'recommended_strategy': 'Consider balanced approach',
        'risk_warnings': ['Market data analysis incomplete'],
        'opportunities': ['Diversification recommended'],
        'fund_analysis': 'Fund analysis temporarily unavailable',
        'portfolio_optimization': 'Portfolio optimization analysis unavailable',
        'market_trends': 'Market trend analysis unavailable',
      };
    }
  }

  // Analyze market sentiment based on fund performance
  double _analyzeMarketSentiment() {
    if (_funds.isEmpty) return 0.5;
    
    // Calculate average performance across all funds
    final avgReturn = _funds.fold<double>(0.0, (sum, fund) => sum + fund.annualizedReturn) / _funds.length;
    final avgVolatility = _funds.fold<double>(0.0, (sum, fund) => sum + fund.volatility) / _funds.length;
    final avgSharpe = _funds.fold<double>(0.0, (sum, fund) => sum + fund.sharpeRatio) / _funds.length;
    
    // Determine sentiment based on performance metrics
    double sentiment = 0.5; // Neutral base
    
    // High returns suggest bullish sentiment
    if (avgReturn > 15) sentiment += 0.2;
    else if (avgReturn > 10) sentiment += 0.1;
    else if (avgReturn < 5) sentiment -= 0.2;
    
    // Low volatility suggests stable market
    if (avgVolatility < 15) sentiment += 0.1;
    else if (avgVolatility > 25) sentiment -= 0.1;
    
    // High Sharpe ratio suggests good risk-adjusted returns
    if (avgSharpe > 0.7) sentiment += 0.1;
    else if (avgSharpe < 0.3) sentiment -= 0.1;
    
    // Analyze sector performance
    final sectorPerformance = _analyzeSectorPerformance();
    if (sectorPerformance > 0.6) sentiment += 0.1;
    else if (sectorPerformance < 0.4) sentiment -= 0.1;
    
    return sentiment.clamp(0.0, 1.0);
  }

  // Analyze economic conditions based on fund characteristics
  Map<String, double> _analyzeEconomicConditions() {
    if (_funds.isEmpty) {
      return {
        'gdp_growth': 0.5,
        'inflation': 0.5,
        'interest_rates': 0.5,
        'market_volatility': 0.5,
      };
    }
    
    // Calculate average volatility as market volatility indicator
    final avgVolatility = _funds.fold<double>(0.0, (sum, fund) => sum + fund.volatility) / _funds.length;
    final marketVolatility = (avgVolatility / 30.0).clamp(0.0, 1.0); // Normalize to 0-1
    
    // Analyze debt vs equity performance for economic indicators
    final debtFunds = _funds.where((f) => f.category.contains('Debt')).toList();
    final equityFunds = _funds.where((f) => !f.category.contains('Debt')).toList();
    
    double gdpGrowth = 0.5;
    double inflation = 0.5;
    double interestRates = 0.5;
    
    if (debtFunds.isNotEmpty && equityFunds.isNotEmpty) {
      final avgDebtReturn = debtFunds.fold<double>(0.0, (sum, fund) => sum + fund.annualizedReturn) / debtFunds.length;
      final avgEquityReturn = equityFunds.fold<double>(0.0, (sum, fund) => sum + fund.annualizedReturn) / equityFunds.length;
      
      // High equity returns relative to debt suggest strong GDP growth
      if (avgEquityReturn > avgDebtReturn + 5) gdpGrowth = 0.7;
      else if (avgEquityReturn < avgDebtReturn - 2) gdpGrowth = 0.3;
      
      // High debt returns suggest high interest rates
      if (avgDebtReturn > 8) interestRates = 0.7;
      else if (avgDebtReturn < 5) interestRates = 0.3;
      
      // Analyze inflation based on sector performance
      final inflationSensitiveSectors = _funds.where((f) => 
        f.category.contains('Infrastructure') || f.category.contains('Real Estate')
      ).toList();
      
      if (inflationSensitiveSectors.isNotEmpty) {
        final avgInflationSectorReturn = inflationSensitiveSectors.fold<double>(0.0, (sum, fund) => sum + fund.annualizedReturn) / inflationSensitiveSectors.length;
        if (avgInflationSectorReturn > 12) inflation = 0.7;
        else if (avgInflationSectorReturn < 6) inflation = 0.3;
      }
    }
    
    return {
      'gdp_growth': gdpGrowth,
      'inflation': inflation,
      'interest_rates': interestRates,
      'market_volatility': marketVolatility,
    };
  }

  // Analyze sector performance
  double _analyzeSectorPerformance() {
    if (_funds.isEmpty) return 0.5;
    
    final sectors = <String, List<Fund>>{};
    
    // Group funds by sector
    for (final fund in _funds) {
      final category = fund.category;
      if (!sectors.containsKey(category)) {
        sectors[category] = [];
      }
      sectors[category]!.add(fund);
    }
    
    // Calculate average return for each sector
    final sectorReturns = <String, double>{};
    for (final entry in sectors.entries) {
      final avgReturn = entry.value.fold<double>(0.0, (sum, fund) => sum + fund.annualizedReturn) / entry.value.length;
      sectorReturns[entry.key] = avgReturn;
    }
    
    // Calculate overall sector performance
    if (sectorReturns.isEmpty) return 0.5;
    
    final avgSectorReturn = sectorReturns.values.fold<double>(0.0, (sum, return_) => sum + return_) / sectorReturns.length;
    
    // Normalize to 0-1 scale (assuming 0-20% return range)
    return (avgSectorReturn / 20.0).clamp(0.0, 1.0);
  }

  // Get fund-specific insights
  Map<String, dynamic> _getFundSpecificInsights() {
    if (_funds.isEmpty) return {'message': 'No funds available for analysis'};
    
    final insights = <String, dynamic>{};
    
    // Find best performing funds
    final topPerformers = getTopPerformingFunds(limit: 3);
    insights['top_performers'] = topPerformers.map((f) => f.name).toList();
    
    // Find best risk-adjusted funds
    final bestSharpe = getBestSharpeRatioFunds(limit: 3);
    insights['best_risk_adjusted'] = bestSharpe.map((f) => f.name).toList();
    
    // Find most stable funds
    final mostStable = getLowestVolatilityFunds(limit: 3);
    insights['most_stable'] = mostStable.map((f) => f.name).toList();
    
    // Category analysis
    final categoryPerformance = <String, double>{};
    final categories = _funds.map((f) => f.category).toSet();
    
    for (final category in categories) {
      final categoryFunds = _funds.where((f) => f.category == category).toList();
      if (categoryFunds.isNotEmpty) {
        final avgReturn = categoryFunds.fold<double>(0.0, (sum, fund) => sum + fund.annualizedReturn) / categoryFunds.length;
        categoryPerformance[category] = avgReturn;
      }
    }
    
    insights['category_performance'] = categoryPerformance;
    
    return insights;
  }

  // Get portfolio optimization insights
  Map<String, dynamic> _getPortfolioOptimizationInsights() {
    final insights = <String, dynamic>{};
    
    if (_currentPortfolio != null) {
      insights['current_expected_return'] = _currentPortfolio!.expectedReturn;
      insights['current_expected_risk'] = _currentPortfolio!.expectedRisk;
      insights['diversification_score'] = _calculateDiversificationScore();
      insights['rebalancing_recommendations'] = _getRebalancingRecommendations();
    }
    
    return insights;
  }

  // Calculate diversification score
  double _calculateDiversificationScore() {
    if (_currentPortfolio == null || _currentPortfolio!.recommendations.isEmpty) return 0.0;
    
    final categories = _currentPortfolio!.recommendations.map((r) => r.fund.category).toSet();
    final totalFunds = _currentPortfolio!.recommendations.length;
    
    // Higher score for more categories and balanced allocations
    double categoryScore = categories.length / totalFunds;
    
    // Check allocation balance
    double allocationBalance = 1.0;
    if (totalFunds > 1) {
      final avgAllocation = 100.0 / totalFunds;
      final maxDeviation = _currentPortfolio!.recommendations.fold<double>(0.0, (max, rec) {
        final deviation = (rec.allocationPercentage - avgAllocation).abs() / avgAllocation;
        return deviation > max ? deviation : max;
      });
      allocationBalance = 1.0 - maxDeviation;
    }
    
    return (categoryScore + allocationBalance) / 2.0;
  }

  // Get rebalancing recommendations
  List<String> _getRebalancingRecommendations() {
    final recommendations = <String>[];
    
    if (_currentPortfolio == null) return recommendations;
    
    final diversificationScore = _calculateDiversificationScore();
    
    if (diversificationScore < 0.6) {
      recommendations.add('Consider adding funds from different categories for better diversification');
    }
    
    // Check for over-concentration
    final maxAllocation = _currentPortfolio!.recommendations.fold<double>(0.0, (max, rec) {
      return rec.allocationPercentage > max ? rec.allocationPercentage : max;
    });
    
    if (maxAllocation > 40) {
      recommendations.add('Consider reducing allocation to highest weighted fund to manage concentration risk');
    }
    
    return recommendations;
  }

  // Get market trend insights
  Map<String, dynamic> _getMarketTrendInsights() {
    final insights = <String, dynamic>{};
    
    if (_funds.isEmpty) return insights;
    
    // Analyze recent performance trends
    final highReturnFunds = _funds.where((f) => f.annualizedReturn > 15).length;
    final lowReturnFunds = _funds.where((f) => f.annualizedReturn < 8).length;
    
    insights['growth_trend'] = highReturnFunds > lowReturnFunds ? 'Strong' : 'Weak';
    insights['growth_funds_ratio'] = highReturnFunds / _funds.length;
    
    // Sector trends
    final sectorTrends = <String, String>{};
    final categories = _funds.map((f) => f.category).toSet();
    
    for (final category in categories) {
      final categoryFunds = _funds.where((f) => f.category == category).toList();
      if (categoryFunds.isNotEmpty) {
        final avgReturn = categoryFunds.fold<double>(0.0, (sum, fund) => sum + fund.annualizedReturn) / categoryFunds.length;
        if (avgReturn > 12) {
          sectorTrends[category] = 'Bullish';
        } else if (avgReturn < 8) {
          sectorTrends[category] = 'Bearish';
        } else {
          sectorTrends[category] = 'Neutral';
        }
      }
    }
    
    insights['sector_trends'] = sectorTrends;
    
    return insights;
  }

  // Get portfolio statistics
  Map<String, double> getPortfolioStatistics() {
    if (_currentPortfolio == null) return {};
    
    try {
      return {
        'totalAmount': _currentPortfolio!.totalAmount,
        'expectedReturn': _currentPortfolio!.expectedReturn,
        'expectedRisk': _currentPortfolio!.expectedRisk,
        'numberOfFunds': _currentPortfolio!.recommendations.length.toDouble(),
      };
    } catch (e) {
      print('Error calculating portfolio statistics: $e');
      return {};
    }
  }

  // Get fund allocation breakdown
  List<Map<String, dynamic>> getFundAllocationBreakdown() {
    if (_currentPortfolio == null) return [];
    
    try {
      return _currentPortfolio!.recommendations.map((rec) => {
        'fundName': rec.fund.name,
        'allocationPercentage': rec.allocationPercentage,
        'allocationAmount': rec.allocationAmount,
        'expectedReturn': rec.expectedReturn,
        'expectedRisk': rec.expectedRisk,
      }).toList();
    } catch (e) {
      print('Error getting allocation breakdown: $e');
      return [];
    }
  }

  // Clear current portfolio
  void clearPortfolio() {
    _currentPortfolio = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _clearError();
  }

  // Retry last operation
  Future<void> retry() async {
    if (_currentPortfolio == null) {
      await generateRecommendations();
    } else {
      await loadFunds();
    }
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // Reset all data
  void reset() {
    _funds = [];
    _currentPortfolio = null;
    _isLoading = false;
    _error = null;
    _selectedRiskProfile = 'Moderate';
    _selectedInvestmentHorizon = 'Medium-term (3-7 years)';
    _investmentAmount = 100000;
    _portfolioName = 'My Portfolio';
    notifyListeners();
  }
} 