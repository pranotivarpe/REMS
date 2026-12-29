public with sharing class ExpiredOfferChecker implements Schedulable {

    public void execute(SchedulableContext sc) {
        closeExpiredOffers();
    }

    public static Integer closeExpiredOffers() {
        List<Offer__c> expired = [
            SELECT Id FROM Offer__c
            WHERE Expiry_Date__c < TODAY AND Status__c IN ('Submitted', 'Countered')
            LIMIT 10000
        ];
        for (Offer__c o : expired) {
            o.Status__c = 'Expired';
        }
        update expired;
        return expired.size();
    }
}