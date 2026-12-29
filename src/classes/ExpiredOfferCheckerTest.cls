@isTest
private class ExpiredOfferCheckerTest {

    @isTest
    static void marksPastOffersExpired() {
        Property__c p = TestDataFactory.createProperty('Baner', 1000000);
        Buyer__c b = TestDataFactory.createBuyer('Baner');
        Offer__c o = TestDataFactory.buildOffer(p.Id, b.Id, 900000);
        insert o;
        // The validation rule only blocks past dates on NEW offers, so move it to yesterday with an update
        o.Expiry_Date__c = Date.today().addDays(-1);
        update o;

        Test.startTest();
        Integer count = ExpiredOfferChecker.closeExpiredOffers();
        System.schedule('Expiry test', '0 0 1 * * ?', new ExpiredOfferChecker());
        Test.stopTest();

        System.assertEquals(1, count);
        System.assertEquals('Expired', [SELECT Status__c FROM Offer__c WHERE Id = :o.Id].Status__c);
    }
}