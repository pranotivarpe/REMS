@isTest
private class AgentPerformanceReportTest {

    @isTest
    static void batchStoresKpis() {
        Property__c p1 = TestDataFactory.createProperty('Baner', 5000000);
        Property__c p2 = TestDataFactory.createProperty('Baner', 3000000);
        Agent__c a = TestDataFactory.createAgent('Senior', 'Baner');
        Deal__c closedDeal = TestDataFactory.createDeal(p1.Id, a.Id, 4800000);
        TestDataFactory.createDeal(p2.Id, a.Id, 3000000);
        DealService.closeDeals(new Set<Id>{ closedDeal.Id });

        Test.startTest();
        Database.executeBatch(new AgentPerformanceReport(), 200);
        Test.stopTest();

        Agent__c result = [SELECT Deals_Closed__c, Total_Revenue__c, Total_Commission__c, Conversion_Rate__c, KPI_Updated_On__c
                           FROM Agent__c WHERE Id = :a.Id];
        System.assertEquals(1, result.Deals_Closed__c);
        System.assertEquals(4800000, result.Total_Revenue__c);
        System.assertEquals(72000, result.Total_Commission__c);
        System.assertEquals(50, result.Conversion_Rate__c);
        System.assertEquals(Date.today(), result.KPI_Updated_On__c);
    }

    @isTest
    static void canBeScheduled() {
        Test.startTest();
        String jobId = System.schedule('KPI test', '0 0 2 1 * ?', new AgentPerformanceReport());
        Test.stopTest();
        System.assertNotEquals(null, jobId);
    }
}