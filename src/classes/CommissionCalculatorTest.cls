@isTest
private class CommissionCalculatorTest {

    @isTest
    static void allTiers() {
        System.assertEquals(90000, CommissionCalculator.calculate(9000000, 'Junior'));
        System.assertEquals(135000, CommissionCalculator.calculate(9000000, 'Senior'));
        System.assertEquals(180000, CommissionCalculator.calculate(9000000, 'Top'));
    }

    @isTest
    static void edgeCases() {
        System.assertEquals(0, CommissionCalculator.calculate(0, 'Senior'));
        System.assertEquals(0, CommissionCalculator.calculate(null, 'Senior'));
        System.assertEquals(10000, CommissionCalculator.calculate(1000000, null)); // unknown tier = Junior rate
    }

    @isTest
    static void maximumCommissionCap() {
        System.assertEquals(CommissionCalculator.MAX_COMMISSION, CommissionCalculator.calculate(30000000, 'Top'));
    }
}