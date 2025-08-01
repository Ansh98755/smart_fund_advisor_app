import 'package:json_annotation/json_annotation.dart';
part 'fund_model.g.dart';

@JsonSerializable()
class Fund {
  final String name;
  final String category;
  final double nav;
  final double totalReturn;
  final double annualizedReturn;
  final double volatility;
  final double sharpeRatio;
  final double beta;
  final double maxDrawdown;
  final double var95;
  final double sortinoRatio;
  final double calmarRatio;
  final double jensenAlpha;
  final double trackingError;
  final double informationRatio;
  final double treynorRatio;
  final double excessReturn;
  final double correlation;
  final String riskProfile;
  final double personalizedScore;
  final Map<String, dynamic>? performanceData;

  const Fund({
    required this.name,
    required this.category,
    required this.nav,
    required this.totalReturn,
    required this.annualizedReturn,
    required this.volatility,
    required this.sharpeRatio,
    required this.beta,
    required this.maxDrawdown,
    required this.var95,
    required this.sortinoRatio,
    required this.calmarRatio,
    required this.jensenAlpha,
    required this.trackingError,
    required this.informationRatio,
    required this.treynorRatio,
    required this.excessReturn,
    required this.correlation,
    required this.riskProfile,
    this.personalizedScore = 0.0,
    this.performanceData,
  });

  factory Fund.fromJson(Map<String, dynamic> json) => _$FundFromJson(json);
  Map<String, dynamic> toJson() => _$FundToJson(this);

  Fund copyWith({
    String? name,
    String? category,
    double? nav,
    double? totalReturn,
    double? annualizedReturn,
    double? volatility,
    double? sharpeRatio,
    double? beta,
    double? maxDrawdown,
    double? var95,
    double? sortinoRatio,
    double? calmarRatio,
    double? jensenAlpha,
    double? trackingError,
    double? informationRatio,
    double? treynorRatio,
    double? excessReturn,
    double? correlation,
    String? riskProfile,
    double personalizedScore = 0.0,
    Map<String, dynamic>? performanceData,
  }) {
    return Fund(
      name: name ?? this.name,
      category: category ?? this.category,
      nav: nav ?? this.nav,
      totalReturn: totalReturn ?? this.totalReturn,
      annualizedReturn: annualizedReturn ?? this.annualizedReturn,
      volatility: volatility ?? this.volatility,
      sharpeRatio: sharpeRatio ?? this.sharpeRatio,
      beta: beta ?? this.beta,
      maxDrawdown: maxDrawdown ?? this.maxDrawdown,
      var95: var95 ?? this.var95,
      sortinoRatio: sortinoRatio ?? this.sortinoRatio,
      calmarRatio: calmarRatio ?? this.calmarRatio,
      jensenAlpha: jensenAlpha ?? this.jensenAlpha,
      trackingError: trackingError ?? this.trackingError,
      informationRatio: informationRatio ?? this.informationRatio,
      treynorRatio: treynorRatio ?? this.treynorRatio,
      excessReturn: excessReturn ?? this.excessReturn,
      correlation: correlation ?? this.correlation,
      riskProfile: riskProfile ?? this.riskProfile,
      personalizedScore: personalizedScore ?? this.personalizedScore,
      performanceData: performanceData ?? this.performanceData,
    );
  }
}

@JsonSerializable()
class FundRecommendation {
  final Fund fund;
  final double allocationPercentage;
  final double allocationAmount;
  final String reasoning;
  final double expectedReturn;
  final double expectedRisk;

  const FundRecommendation({
    required this.fund,
    required this.allocationPercentage,
    required this.allocationAmount,
    required this.reasoning,
    required this.expectedReturn,
    required this.expectedRisk,
  });

  factory FundRecommendation.fromJson(Map<String, dynamic> json) => _$FundRecommendationFromJson(json);
  Map<String, dynamic> toJson() => _$FundRecommendationToJson(this);
}

@JsonSerializable()
class Portfolio {
  final String name;
  final double totalAmount;
  final List<FundRecommendation> recommendations;
  final double expectedReturn;
  final double expectedRisk;
  final String riskProfile;
  final String investmentHorizon;
  final DateTime createdAt;

  const Portfolio({
    required this.name,
    required this.totalAmount,
    required this.recommendations,
    required this.expectedReturn,
    required this.expectedRisk,
    required this.riskProfile,
    required this.investmentHorizon,
    required this.createdAt,
  });

  factory Portfolio.fromJson(Map<String, dynamic> json) => _$PortfolioFromJson(json);
  Map<String, dynamic> toJson() => _$PortfolioToJson(this);
} 