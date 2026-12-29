@isTest
private class OfferTriggerTest {

    @testSetup
    static void setup() {
        TestDataFactory.createProperty('Baner', 1000000);
        TestDataFactory.createBuyer('Baner');
    }

    @isTest
    static void validOfferIsSaved() {
        Id propId = [SELECT Id FROM Property__c LIMIT 1].Id;
        Id buyerId = [SELECT Id FROM Buyer__c LIMIT 1].Id;
        Test.startTest();
        insert TestDataFactory.buildOffer(propId, buyerId, 1050000);
        Test.stopTest();
        System.assertEquals(1, [SELECT COUNT() FROM Offer__c]);
    }

    @isTest
    static void offerAbove110PercentIsBlocked() {
        Id propId = [SELECT Id FROM Property__c LIMIT 1].Id;
        Id buyerId = [SELECT Id FROM Buyer__c LIMIT 1].Id;
        Test.startTest();
        Database.SaveResult sr = Database.insert(TestDataFactory.buildOffer(propId, buyerId, 1200000), false);
        Test.stopTest();
        System.assert(!sr.isSuccess(), 'Offer above 110% should fail');
        System.assert(sr.getErrors()[0].getMessage().contains('110%'));
    }

    @isTest
    static void bulkInsert200Offers() {
        Id propId = [SELECT Id FROM Property__c LIMIT 1].Id;
        Id buyerId = [SELECT Id FROM Buyer__c LIMIT 1].Id;
        List<Offer__c> offers = new List<Offer__c>();
        for (Integer i = 0; i < 200; i++) {
            offers.add(TestDataFactory.buildOffer(propId, buyerId, 900000 + i));
        }
        Test.startTest();
        insert offers;
        Test.stopTest();
        System.assertEquals(200, [SELECT COUNT() FROM Offer__c]);
    }

    @isTest
    static void acceptedOfferCreatesDeal() {
        Id propId = [SELECT Id FROM Property__c LIMIT 1].Id;
        Id buyerId = [SELECT Id FROM Buyer__c LIMIT 1].Id;
        Offer__c o = TestDataFactory.buildOffer(propId, buyerId, 950000);
        insert o;
        Test.startTest();
        o.Status__c = 'Accepted';
        update o;
        Test.stopTest();
        List<Deal__c> deals = [SELECT Sale_Price__c FROM Deal__c WHERE Offer__c = :o.Id];
        System.assertEquals(1, deals.size());
        System.assertEquals(950000, deals[0].Sale_Price__c);
    }
}