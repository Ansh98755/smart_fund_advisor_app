// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fund_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Fund _$FundFromJson(Map<String, dynamic> json) => Fund(
  name: json['name'] as String,
  category: json['category'] as String,
  nav: (json['nav'] as num).toDouble(),
  totalReturn: (json['totalReturn'] as num).toDouble(),
  annualizedReturn: (json['annualizedReturn'] as num).toDouble(),
  volatility: (json['volatility'] as num).toDouble(),
  sharpeRatio: (json['sharpeRatio'] as num).toDouble(),
  beta: (json['beta'] as num).toDouble(),
  maxDrawdown: (json['maxDrawdown'] as num).toDouble(),
  var95: (json['var95'] as num).toDouble(),
  sortinoRatio: (json['sortinoRatio'] as num).toDouble(),
  calmarRatio: (json['calmarRatio'] as num).toDouble(),
  jensenAlpha: (json['jensenAlpha'] as num).toDouble(),
  trackingError: (json['trackingError'] as num).toDouble(),
  informationRatio: (json['informationRatio'] as num).toDouble(),
  treynorRatio: (json['treynorRatio'] as num).toDouble(),
  excessReturn: (json['excessReturn'] as num).toDouble(),
  correlation: (json['correlation'] as num).toDouble(),
  riskProfile: json['riskProfile'] as String,
  personalizedScore: (json['personalizedScore'] as num?)?.toDouble() ?? 0.0,
  performanceData: json['performanceData'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$FundToJson(Fund instance) => <String, dynamic>{
  'name': instance.name,
  'category': instance.category,
  'nav': instance.nav,
  'totalReturn': instance.totalReturn,
  'annualizedReturn': instance.annualizedReturn,
  'volatility': instance.volatility,
  'sharpeRatio': instance.sharpeRatio,
  'beta': instance.beta,
  'maxDrawdown': instance.maxDrawdown,
  'var95': instance.var95,
  'sortinoRatio': instance.sortinoRatio,
  'calmarRatio': instance.calmarRatio,
  'jensenAlpha': instance.jensenAlpha,
  'trackingError': instance.trackingError,
  'informationRatio': instance.informationRatio,
  'treynorRatio': instance.treynorRatio,
  'excessReturn': instance.excessReturn,
  'correlation': instance.correlation,
  'riskProfile': instance.riskProfile,
  'personalizedScore': instance.personalizedScore,
  'performanceData': instance.performanceData,
};

FundRecommendation _$FundRecommendationFromJson(Map<String, dynamic> json) =>
    FundRecommendation(
      fund: Fund.fromJson(json['fund'] as Map<String, dynamic>),
      allocationPercentage: (json['allocationPercentage'] as num).toDouble(),
      allocationAmount: (json['allocationAmount'] as num).toDouble(),
      reasoning: json['reasoning'] as String,
      expectedReturn: (json['expectedReturn'] as num).toDouble(),
      expectedRisk: (json['expectedRisk'] as num).toDouble(),
    );

Map<String, dynamic> _$FundRecommendationToJson(FundRecommendation instance) =>
    <String, dynamic>{
      'fund': instance.fund,
      'allocationPercentage': instance.allocationPercentage,
      'allocationAmount': instance.allocationAmount,
      'reasoning': instance.reasoning,
      'expectedReturn': instance.expectedReturn,
      'expectedRisk': instance.expectedRisk,
    };

Portfolio _$PortfolioFromJson(Map<String, dynamic> json) => Portfolio(
  name: json['name'] as String,
  totalAmount: (json['totalAmount'] as num).toDouble(),
  recommendations: (json['recommendations'] as List<dynamic>)
      .map((e) => FundRecommendation.fromJson(e as Map<String, dynamic>))
      .toList(),
  expectedReturn: (json['expectedReturn'] as num).toDouble(),
  expectedRisk: (json['expectedRisk'] as num).toDouble(),
  riskProfile: json['riskProfile'] as String,
  investmentHorizon: json['investmentHorizon'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$PortfolioToJson(Portfolio instance) => <String, dynamic>{
  'name': instance.name,
  'totalAmount': instance.totalAmount,
  'recommendations': instance.recommendations,
  'expectedReturn': instance.expectedReturn,
  'expectedRisk': instance.expectedRisk,
  'riskProfile': instance.riskProfile,
  'investmentHorizon': instance.investmentHorizon,
  'createdAt': instance.createdAt.toIso8601String(),
};
