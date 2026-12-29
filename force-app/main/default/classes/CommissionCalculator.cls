public with sharing class CommissionCalculator {
    public static final Decimal MAX_COMMISSION = 500000;

    private static final Map<String, Decimal> RATES = new Map<String, Decimal>{
        'Junior' => 0.01,
        'Senior' => 0.015,
        'Top'    => 0.02
    };

    public static Decimal calculate(Decimal dealValue, String tier) {
        if (dealValue == null || dealValue <= 0) {
            return 0;
        }
        Decimal rate = RATES.containsKey(tier) ? RATES.get(tier) : RATES.get('Junior');
        Decimal commission = (dealValue * rate).setScale(2, RoundingMode.HALF_UP);
        return commission > MAX_COMMISSION ? MAX_COMMISSION : commission;
    }
}