@isTest
private class DealServiceTest {

    @isTest
    static void closeDealSetsCommissionAndSoldProperty() {
        Property__c p = TestDataFactory.createProperty('Baner', 5000000);
        Agent__c a = TestDataFactory.createAgent('Senior', 'Baner');
        Deal__c d = TestDataFactory.createDeal(p.Id, a.Id, 4800000);
        Test.startTest();
        DealService.closeDeals(new Set<Id>{ d.Id });
        Test.stopTest();
        d = [SELECT Status__c, Commission__c, Close_Date__c FROM Deal__c WHERE Id = :d.Id];
        System.assertEquals('Closed', d.Status__c);
        System.assertEquals(72000, d.Commission__c);
        System.assertEquals(Date.today(), d.Close_Date__c);
        System.assertEquals('Sold', [SELECT Status__c FROM Property__c WHERE Id = :p.Id].Status__c);
    }
}