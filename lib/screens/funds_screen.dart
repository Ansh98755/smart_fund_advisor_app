import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fund_provider.dart';
import '../models/fund_model.dart';
import '../widgets/fund_card.dart';

class FundsScreen extends StatefulWidget {
  const FundsScreen({super.key});

  @override
  State<FundsScreen> createState() => _FundsScreenState();
}

class _FundsScreenState extends State<FundsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  String _selectedSortBy = 'Name';

  final List<String> _filterOptions = ['All', 'Conservative', 'Moderate', 'Aggressive'];
  final List<String> _sortOptions = ['Name', 'Return', 'Risk', 'Sharpe Ratio'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Browse Funds',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              _showFilterDialog();
            },
          ),
        ],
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

          List<Fund> filteredFunds = _getFilteredAndSortedFunds(fundProvider);

          return Column(
            children: [
              // Search Bar
              _buildSearchBar(),

              // Filter and Sort Info
              _buildFilterInfo(),

              // Funds List
              Expanded(
                child: filteredFunds.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () => fundProvider.loadFunds(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredFunds.length,
                          itemBuilder: (context, index) {
                            return FundCard(
                              fund: filteredFunds[index],
                              onTap: () {
                                _showFundDetails(filteredFunds[index]);
                              },
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search funds...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        onChanged: (value) {
          setState(() {});
        },
      ),
    );
  }

  Widget _buildFilterInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Filter: $_selectedFilter',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.blue,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Sort: $_selectedSortBy',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.green,
              ),
            ),
          ),
          const Spacer(),
          Text(
            '${_getFilteredAndSortedFunds(context.read<FundProvider>()).length} funds',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No funds found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  List<Fund> _getFilteredAndSortedFunds(FundProvider fundProvider) {
    List<Fund> funds = fundProvider.funds;

    // Apply search filter
    if (_searchController.text.isNotEmpty) {
      funds = fundProvider.searchFunds(_searchController.text);
    }

    // Apply category filter
    if (_selectedFilter != 'All') {
      funds = funds.where((fund) => fund.riskProfile == _selectedFilter).toList();
    }

    // Apply sorting
    switch (_selectedSortBy) {
      case 'Name':
        funds.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'Return':
        funds.sort((a, b) => b.annualizedReturn.compareTo(a.annualizedReturn));
        break;
      case 'Risk':
        funds.sort((a, b) => a.volatility.compareTo(b.volatility));
        break;
      case 'Sharpe Ratio':
        funds.sort((a, b) => b.sharpeRatio.compareTo(a.sharpeRatio));
        break;
    }

    return funds;
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter & Sort'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Filter options
            const Text(
              'Filter by Risk Profile:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...(_filterOptions.map((option) => RadioListTile<String>(
              title: Text(option),
              value: option,
              groupValue: _selectedFilter,
              onChanged: (value) {
                setState(() {
                  _selectedFilter = value!;
                });
                Navigator.pop(context);
              },
            ))),

            const Divider(),

            // Sort options
            const Text(
              'Sort by:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...(_sortOptions.map((option) => RadioListTile<String>(
              title: Text(option),
              value: option,
              groupValue: _selectedSortBy,
              onChanged: (value) {
                setState(() {
                  _selectedSortBy = value!;
                });
                Navigator.pop(context);
              },
            ))),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedFilter = 'All';
                _selectedSortBy = 'Name';
              });
              Navigator.pop(context);
            },
            child: const Text('Reset'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showFundDetails(Fund fund) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: _getRiskColor(fund.riskProfile).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Icon(
                        Icons.account_balance,
                        color: _getRiskColor(fund.riskProfile),
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fund.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getRiskColor(fund.riskProfile).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              fund.riskProfile,
                              style: TextStyle(
                                color: _getRiskColor(fund.riskProfile),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Key Metrics
                const Text(
                  'Key Metrics',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildMetricsGrid(fund),
                const SizedBox(height: 24),

                // Performance Metrics
                const Text(
                  'Performance Metrics',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildPerformanceMetrics(fund),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(Fund fund) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.0,
      children: [
        _buildMetricTile('NAV', '₹${fund.nav.toStringAsFixed(2)}', Icons.attach_money),
        _buildMetricTile('Total Return', '${fund.totalReturn.toStringAsFixed(1)}%', Icons.trending_up),
        _buildMetricTile('Annualized Return', '${fund.annualizedReturn.toStringAsFixed(1)}%', Icons.show_chart),
        _buildMetricTile('Volatility', '${fund.volatility.toStringAsFixed(1)}%', Icons.waves),
      ],
    );
  }

  Widget _buildMetricTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetrics(Fund fund) {
    return Column(
      children: [
        _buildMetricRow('Sharpe Ratio', fund.sharpeRatio.toStringAsFixed(2)),
        _buildMetricRow('Beta', fund.beta.toStringAsFixed(2)),
        _buildMetricRow('Max Drawdown', '${fund.maxDrawdown.toStringAsFixed(1)}%'),
        _buildMetricRow('Sortino Ratio', fund.sortinoRatio.toStringAsFixed(2)),
        _buildMetricRow('Information Ratio', fund.informationRatio.toStringAsFixed(2)),
        _buildMetricRow('Tracking Error', '${fund.trackingError.toStringAsFixed(1)}%'),
      ],
    );
  }

  Widget _buildMetricRow(String label, String value) {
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

  Color _getRiskColor(String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative':
        return Colors.green;
      case 'moderate':
        return Colors.orange;
      case 'aggressive':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }
}