import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fund_provider.dart';
import '../models/fund_model.dart';
import '../widgets/performance_chart.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  Fund? selectedFund;
  Map<String, List<double>>? performanceData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Fund Analysis',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<FundProvider>(
        builder: (context, fundProvider, child) {
          if (fundProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (fundProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${fundProvider.error}',
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => fundProvider.loadFunds(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fund Selector
                _buildFundSelector(fundProvider),
                const SizedBox(height: 24),

                // Performance Chart
                if (selectedFund != null && performanceData != null)
                  _buildPerformanceSection(),
                const SizedBox(height: 24),

                // Risk Analysis
                if (selectedFund != null)
                  _buildRiskAnalysisSection(),
                const SizedBox(height: 24),

                // Comparison Analysis
                _buildComparisonSection(fundProvider),
                const SizedBox(height: 24),

                // Market Analysis
                _buildMarketAnalysisSection(fundProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFundSelector(FundProvider fundProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Fund for Analysis',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonFormField<Fund>(
            value: selectedFund,
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Choose a fund to analyze',
            ),
            items: fundProvider.funds.map((Fund fund) {
              return DropdownMenuItem<Fund>(
                value: fund,
                child: Text(
                  fund.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (Fund? newValue) async {
              setState(() {
                selectedFund = newValue;
                performanceData = null;
              });

              if (newValue != null) {
                final data = await fundProvider.getFundPerformanceData(newValue.name);
                setState(() {
                  performanceData = data;
                });
              }
            },
            isExpanded: true,
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Performance Analysis',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: PerformanceChart(
            navData: performanceData!['nav']!,
            benchmarkData: performanceData!['benchmark']!,
            fundName: selectedFund!.name,
          ),
        ),
      ],
    );
  }

  Widget _buildRiskAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Risk Analysis',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildRiskMetricCard(
              'Volatility',
              '${selectedFund!.volatility.toStringAsFixed(1)}%',
              'Standard deviation of returns',
              Icons.waves,
              Colors.orange,
            ),
            _buildRiskMetricCard(
              'Sharpe Ratio',
              selectedFund!.sharpeRatio.toStringAsFixed(2),
              'Risk-adjusted returns',
              Icons.analytics,
              selectedFund!.sharpeRatio > 0.5 ? Colors.green : Colors.grey,
            ),
            _buildRiskMetricCard(
              'Max Drawdown',
              '${selectedFund!.maxDrawdown.toStringAsFixed(1)}%',
              'Worst peak-to-trough decline',
              Icons.trending_down,
              Colors.red,
            ),
            _buildRiskMetricCard(
              'Beta',
              selectedFund!.beta.toStringAsFixed(2),
              'Market sensitivity',
              Icons.compare_arrows,
              Colors.blue,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRiskMetricCard(String title, String value, String description, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonSection(FundProvider fundProvider) {
    final topFunds = fundProvider.getTopPerformingFunds(limit: 5);
    final bestSharpeFunds = fundProvider.getBestSharpeRatioFunds(limit: 5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fund Comparison',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Top Performing Funds
        _buildComparisonCard(
          'Top Performing Funds',
          topFunds,
          'annualizedReturn',
          '%',
          Colors.green,
        ),
        const SizedBox(height: 16),

        // Best Sharpe Ratio Funds
        _buildComparisonCard(
          'Best Risk-Adjusted Returns',
          bestSharpeFunds,
          'sharpeRatio',
          '',
          Colors.blue,
        ),
      ],
    );
  }

  Widget _buildComparisonCard(String title, List<Fund> funds, String metric, String unit, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...funds.asMap().entries.map((entry) {
            final index = entry.key;
            final fund = entry.value;
            final value = _getMetricValue(fund, metric);
            final isSelected = selectedFund?.name == fund.name;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? color.withValues(alpha: 0.1) : Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: isSelected ? Border.all(color: color) : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fund.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          fund.riskProfile,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$value$unit',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: color,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  double _getMetricValue(Fund fund, String metric) {
    switch (metric) {
      case 'annualizedReturn':
        return fund.annualizedReturn;
      case 'sharpeRatio':
        return fund.sharpeRatio;
      case 'volatility':
        return fund.volatility;
      default:
        return 0.0;
    }
  }

  Widget _buildMarketAnalysisSection(FundProvider fundProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Market Analysis',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildMarketMetric('Total Funds Available', fundProvider.funds.length.toString()),
              _buildMarketMetric('Conservative Funds', fundProvider.getFundsByRiskProfile('Conservative').length.toString()),
              _buildMarketMetric('Moderate Funds', fundProvider.getFundsByRiskProfile('Moderate').length.toString()),
              _buildMarketMetric('Aggressive Funds', fundProvider.getFundsByRiskProfile('Aggressive').length.toString()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMarketMetric(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}