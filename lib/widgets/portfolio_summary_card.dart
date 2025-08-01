import 'package:flutter/material.dart';
import '../models/fund_model.dart';

class PortfolioSummaryCard extends StatelessWidget {
  final Portfolio portfolio;
  final Map<String, double> stats;

  const PortfolioSummaryCard({
    super.key,
    required this.portfolio,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(
                Icons.message,
                color: Colors.white,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  portfolio.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  portfolio.riskProfile,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Key Metrics
          Row(
            children: [
              Expanded(
                child: _buildMetricColumn(
                  'Total Investment',
                  '₹${portfolio.totalAmount.toStringAsFixed(0)}',
                  Icons.account_balance_wallet,
                ),
              ),
              Expanded(
                child: _buildMetricColumn(
                  'Expected Return',
                  '${stats['expectedReturn']?.toStringAsFixed(1)}%',
                  Icons.trending_up,
                ),
              ),
              Expanded(
                child: _buildMetricColumn(
                  'Portfolio Risk',
                  '${stats['expectedRisk']?.toStringAsFixed(1)}%',
                  Icons.security,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Additional Info
          Row(
            children: [
              Expanded(
                child: _buildInfoRow(
                  'Investment Horizon',
                  portfolio.investmentHorizon,
                ),
              ),
              Expanded(
                child: _buildInfoRow(
                  'Number of Funds',
                  '${portfolio.recommendations.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Created Date
          Text(
            'Created on ${_formatDate(portfolio.createdAt)}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
} 