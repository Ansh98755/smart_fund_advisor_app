import 'package:flutter/material.dart';
import '../models/fund_model.dart';

class FundCard extends StatelessWidget {
  final Fund fund;
  final VoidCallback onTap;

  const FundCard({
    super.key,
    required this.fund,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with fund name and risk profile
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fund.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
                  const SizedBox(width: 12),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _getRiskColor(fund.riskProfile).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.account_balance,
                      color: _getRiskColor(fund.riskProfile),
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Key metrics row
              Row(
                children: [
                  Expanded(
                    child: _buildMetricColumn(
                      'NAV',
                      '₹${fund.nav.toStringAsFixed(2)}',
                      Icons.attach_money,
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricColumn(
                      'Return',
                      '${fund.annualizedReturn.toStringAsFixed(1)}%',
                      Icons.trending_up,
                      fund.annualizedReturn >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricColumn(
                      'Risk',
                      '${fund.volatility.toStringAsFixed(1)}%',
                      Icons.security,
                      Colors.orange,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricColumn(
                      'Sharpe',
                      fund.sharpeRatio.toStringAsFixed(2),
                      Icons.analytics,
                      fund.sharpeRatio > 0.5 ? Colors.green : Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Additional info row
              Row(
                children: [
                  Expanded(
                    child: Text(
                      fund.category,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Beta: ${fund.beta.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricColumn(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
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