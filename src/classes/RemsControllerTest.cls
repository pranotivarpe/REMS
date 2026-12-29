@isTest
private class RemsControllerTest {

    @testSetup
    static void setup() {
        Property__c p = TestDataFactory.createProperty('Baner', 5000000);
        TestDataFactory.createProperty('Wakad', 9000000);
        Buyer__c b = TestDataFactory.createBuyer('Baner');
        insert TestDataFactory.buildOffer(p.Id, b.Id, 4800000);
        Agent__c a = new Agent__c(Name = 'Me', Tier__c = 'Senior', Territory__c = 'Baner',
                                  User__c = UserInfo.getUserId(), Is_Available__c = true);
        insert a;
        TestDataFactory.createDeal(p.Id, a.Id, 4800000);
    }

    @isTest
    static void filtersProperties() {
        System.assertEquals(2, RemsController.getProperties(null, null, null, null).size());
        System.assertEquals(1, RemsController.getProperties('Baner', 'Residential', 1000000, 6000000).size());
    }

    @isTest
    static void offersAndStatusUpdate() {
        Id propId = [SELECT Id FROM Property__c WHERE Area__c = 'Baner' LIMIT 1].Id;
        List<Offer__c> offers = RemsController.getOffers(propId);
        System.assertEquals(1, offers.size());
        Test.startTest();
        RemsController.updateOfferStatus(offers[0].Id, 'Rejected');
        Test.stopTest();
        System.assertEquals('Rejected', [SELECT Status__c FROM Offer__c WHERE Id = :offers[0].Id].Status__c);
    }

    @isTest
    static void invalidStatusIsRejected() {
        Offer__c o = [SELECT Id FROM Offer__c LIMIT 1];
        Boolean failed = false;
        try {
            RemsController.updateOfferStatus(o.Id, 'Expired');
        } catch (AuraHandledException e) {
            failed = true;
        }
        System.assert(failed);
    }

    @isTest
    static void dashboardForAgentUser() {
        RemsController.DashboardSummary s = RemsController.getAgentDashboard();
        System.assert(s.hasAgent);
        System.assertEquals(1, s.openDeals);
        System.assertEquals(1, s.deals.size());
    }
}