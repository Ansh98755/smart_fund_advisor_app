import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fund_provider.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/preference_selector.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _portfolioNameController = TextEditingController(text: 'My Portfolio');
  final _investmentAmountController = TextEditingController(text: '100000');

  @override
  void initState() {
    super.initState();
    // Set initial values from provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<FundProvider>();
      _portfolioNameController.text = provider.portfolioName;
      _investmentAmountController.text = provider.investmentAmount.toString();
    });
  }

  @override
  void dispose() {
    _portfolioNameController.dispose();
    _investmentAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Get Recommendations',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<FundProvider>(
        builder: (context, fundProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(),
                const SizedBox(height: 24),

                // Preferences Form
                _buildPreferencesForm(fundProvider),
                const SizedBox(height: 24),

                // Generate Button
                _buildGenerateButton(fundProvider),
                const SizedBox(height: 24),

                // Results Section
                if (fundProvider.currentPortfolio != null)
                  _buildResultsSection(fundProvider),
                
                // Error Section
                if (fundProvider.error != null)
                  _buildErrorSection(fundProvider),
                
                // Available Funds Section (when no recommendations)
                if (fundProvider.error != null && fundProvider.error!.contains('No suitable funds'))
                  _buildAvailableFundsSection(fundProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personalized Fund Recommendations',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tell us about your investment preferences and we\'ll recommend the best funds for you.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesForm(FundProvider fundProvider) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Investment Preferences',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Portfolio Name
          TextFormField(
            controller: _portfolioNameController,
            decoration: const InputDecoration(
              labelText: 'Portfolio Name',
              hintText: 'Enter portfolio name',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.account_balance_wallet),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a portfolio name';
              }
              return null;
            },
            onChanged: (value) {
              fundProvider.updatePortfolioName(value);
            },
          ),
          const SizedBox(height: 16),

          // Investment Amount
          TextFormField(
            controller: _investmentAmountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Investment Amount (₹)',
              hintText: 'Enter amount to invest',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.currency_rupee),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter investment amount';
              }
              final amount = double.tryParse(value);
              if (amount == null || amount <= 0) {
                return 'Please enter a valid amount';
              }
              return null;
            },
            onChanged: (value) {
              final amount = double.tryParse(value);
              if (amount != null && amount > 0) {
                fundProvider.updateInvestmentAmount(amount);
              }
            },
          ),
          const SizedBox(height: 16),

          // Risk Profile
          PreferenceSelector(
            title: 'Risk Profile',
            options: FundProvider.riskProfiles,
            selectedValue: fundProvider.selectedRiskProfile,
            onChanged: (value) {
              fundProvider.updateRiskProfile(value);
            },
          ),
          const SizedBox(height: 16),

          // Investment Horizon
          PreferenceSelector(
            title: 'Investment Horizon',
            options: FundProvider.investmentHorizons,
            selectedValue: fundProvider.selectedInvestmentHorizon,
            onChanged: (value) {
              fundProvider.updateInvestmentHorizon(value);
            },
          ),
          const SizedBox(height: 16),

          // AI Recommendations Toggle
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.psychology, color: Colors.blue[600]),
                    const SizedBox(width: 8),
                    const Text(
                      'AI-Powered Recommendations',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Enable AI to analyze market conditions, economic indicators, and sector trends for more intelligent recommendations.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Switch(
                      value: fundProvider.useAIRecommendations,
                      onChanged: (value) {
                        fundProvider.toggleAIRecommendations(value);
                      },
                      activeColor: Colors.blue,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      fundProvider.useAIRecommendations ? 'AI Enabled' : 'AI Disabled',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: fundProvider.useAIRecommendations ? Colors.blue[600] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenerateButton(FundProvider fundProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: fundProvider.isLoading
            ? null
            : () async {
                if (_formKey.currentState!.validate()) {
                  await fundProvider.generateRecommendations();
                  if (fundProvider.error == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Recommendations generated successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: fundProvider.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                'Generate Recommendations',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildResultsSection(FundProvider fundProvider) {
    final portfolio = fundProvider.currentPortfolio!;
    final stats = fundProvider.getPortfolioStatistics();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Recommendations',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Portfolio Summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Portfolio Name:'),
                  Text(
                    portfolio.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Investment:'),
                  Text(
                    '₹${portfolio.totalAmount.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Expected Return:'),
                  Text(
                    '${stats['expectedReturn']?.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Portfolio Risk:'),
                  Text(
                    '${stats['expectedRisk']?.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // AI Insights (if AI recommendations are enabled)
        if (fundProvider.useAIRecommendations && fundProvider.aiInsights != null)
          _buildAIInsightsSection(fundProvider),
        const SizedBox(height: 16),

        // Fund Recommendations
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: portfolio.recommendations.length,
          itemBuilder: (context, index) {
            final recommendation = portfolio.recommendations[index];
            return RecommendationCard(
              recommendation: recommendation,
              index: index + 1,
            );
          },
        ),
      ],
    );
  }

  Widget _buildErrorSection(FundProvider fundProvider) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red[600]),
              const SizedBox(width: 8),
              const Text(
                'Error',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            fundProvider.error!,
            style: TextStyle(
              color: Colors.red[700],
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => fundProvider.clearError(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableFundsSection(FundProvider fundProvider) {
    final availableFunds = fundProvider.funds.take(3).toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'Available Funds',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Here are some available funds you might consider:',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: availableFunds.length,
          itemBuilder: (context, index) {
            final fund = availableFunds[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fund.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Return: ${fund.annualizedReturn.toStringAsFixed(1)}%',
                        style: const TextStyle(color: Colors.green),
                      ),
                      Text(
                        'Risk: ${fund.volatility.toStringAsFixed(1)}%',
                        style: const TextStyle(color: Colors.orange),
                      ),
                      Text(
                        fund.riskProfile,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAIInsightsSection(FundProvider fundProvider) {
    final insights = fundProvider.aiInsights!;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology, color: Colors.blue[600]),
              const SizedBox(width: 8),
              const Text(
                'AI Market Insights',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Economic Outlook
          _buildInsightItem(
            'Economic Outlook',
            insights['economic_outlook'] ?? 'Analysis not available',
            Icons.trending_up,
            Colors.green,
          ),
          
          // Recommended Strategy
          _buildInsightItem(
            'Recommended Strategy',
            insights['recommended_strategy'] ?? 'Strategy not available',
            Icons.lightbulb,
            Colors.orange,
          ),
          
          // Risk Warnings
          if (insights['risk_warnings'] != null && (insights['risk_warnings'] as List).isNotEmpty)
            _buildInsightItem(
              'Risk Warnings',
              (insights['risk_warnings'] as List).join('. '),
              Icons.warning,
              Colors.red,
            ),
          
          // Opportunities
          if (insights['opportunities'] != null && (insights['opportunities'] as List).isNotEmpty)
            _buildInsightItem(
              'Opportunities',
              (insights['opportunities'] as List).join('. '),
              Icons.rocket_launch,
              Colors.purple,
            ),
          
          // Fund Analysis
          if (insights['fund_analysis'] != null)
            _buildFundAnalysisSection(insights['fund_analysis']),
          
          // Portfolio Optimization
          if (insights['portfolio_optimization'] != null)
            _buildPortfolioOptimizationSection(insights['portfolio_optimization']),
          
          // Market Trends
          if (insights['market_trends'] != null)
            _buildMarketTrendsSection(insights['market_trends']),
        ],
      ),
    );
  }

  Widget _buildInsightItem(String title, String content, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFundAnalysisSection(Map<String, dynamic> fundAnalysis) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, color: Colors.indigo[600], size: 20),
              const SizedBox(width: 8),
              Text(
                'Fund Analysis',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Top Performers
          if (fundAnalysis['top_performers'] != null) ...[
            _buildListInsight('Top Performers', fundAnalysis['top_performers']),
          ],
          
          // Best Risk-Adjusted
          if (fundAnalysis['best_risk_adjusted'] != null) ...[
            _buildListInsight('Best Risk-Adjusted', fundAnalysis['best_risk_adjusted']),
          ],
          
          // Most Stable
          if (fundAnalysis['most_stable'] != null) ...[
            _buildListInsight('Most Stable', fundAnalysis['most_stable']),
          ],
          
          // Category Performance
          if (fundAnalysis['category_performance'] != null) ...[
            _buildCategoryPerformance(fundAnalysis['category_performance']),
          ],
        ],
      ),
    );
  }

  Widget _buildPortfolioOptimizationSection(Map<String, dynamic> portfolioOpt) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune, color: Colors.teal[600], size: 20),
              const SizedBox(width: 8),
              Text(
                'Portfolio Optimization',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.teal[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Expected Return & Risk
          if (portfolioOpt['current_expected_return'] != null) ...[
            _buildInsightItem(
              'Expected Return',
              '${portfolioOpt['current_expected_return'].toStringAsFixed(1)}%',
              Icons.trending_up,
              Colors.green,
            ),
          ],
          
          if (portfolioOpt['current_expected_risk'] != null) ...[
            _buildInsightItem(
              'Expected Risk',
              '${portfolioOpt['current_expected_risk'].toStringAsFixed(1)}%',
              Icons.warning,
              Colors.orange,
            ),
          ],
          
          // Diversification Score
          if (portfolioOpt['diversification_score'] != null) ...[
            Builder(
              builder: (context) {
                final score = portfolioOpt['diversification_score'] as double;
                final scoreText = score > 0.7 ? 'Excellent' : score > 0.5 ? 'Good' : 'Needs Improvement';
                return _buildInsightItem(
                  'Diversification Score',
                  '$scoreText (${(score * 100).toStringAsFixed(0)}%)',
                  Icons.pie_chart,
                  score > 0.7 ? Colors.green : score > 0.5 ? Colors.orange : Colors.red,
                );
              },
            ),
          ],
          
          // Rebalancing Recommendations
          if (portfolioOpt['rebalancing_recommendations'] != null) ...[
            _buildListInsight('Rebalancing Tips', portfolioOpt['rebalancing_recommendations']),
          ],
        ],
      ),
    );
  }

  Widget _buildMarketTrendsSection(Map<String, dynamic> marketTrends) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up, color: Colors.purple[600], size: 20),
              const SizedBox(width: 8),
              Text(
                'Market Trends',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.purple[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Growth Trend
          if (marketTrends['growth_trend'] != null) ...[
            _buildInsightItem(
              'Growth Trend',
              marketTrends['growth_trend'],
              Icons.rocket_launch,
              marketTrends['growth_trend'] == 'Strong' ? Colors.green : Colors.orange,
            ),
          ],
          
          // Growth Funds Ratio
          if (marketTrends['growth_funds_ratio'] != null) ...[
            Builder(
              builder: (context) {
                final ratio = marketTrends['growth_funds_ratio'] as double;
                return _buildInsightItem(
                  'Growth Funds Ratio',
                  '${(ratio * 100).toStringAsFixed(0)}% of funds showing strong growth',
                  Icons.analytics,
                  ratio > 0.6 ? Colors.green : ratio > 0.4 ? Colors.orange : Colors.red,
                );
              },
            ),
          ],
          
          // Sector Trends
          if (marketTrends['sector_trends'] != null) ...[
            _buildSectorTrends(marketTrends['sector_trends']),
          ],
        ],
      ),
    );
  }

  Widget _buildListInsight(String title, List<dynamic> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 2),
            child: Text(
              '• $item',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildCategoryPerformance(Map<String, dynamic> categoryPerformance) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category Performance',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          ...categoryPerformance.entries.map((entry) => Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 2),
            child: Text(
              '• ${entry.key}: ${entry.value.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildSectorTrends(Map<String, dynamic> sectorTrends) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sector Trends',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          ...sectorTrends.entries.map((entry) {
            Color trendColor;
            switch (entry.value) {
              case 'Bullish':
                trendColor = Colors.green;
                break;
              case 'Bearish':
                trendColor = Colors.red;
                break;
              default:
                trendColor = Colors.orange;
            }
            
            return Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 2),
              child: Row(
                children: [
                  Text(
                    '• ${entry.key}: ',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 12,
                      color: trendColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
} 