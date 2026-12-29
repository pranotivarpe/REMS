public with sharing class OfferTriggerHandler {
    public static final Decimal MAX_PERCENT = 1.10;

    // Before insert: offer cannot be more than 110% of the asking price
    public static void validateMaxOffer(List<Offer__c> offers) {
        Set<Id> propertyIds = new Set<Id>();
        for (Offer__c o : offers) {
            if (o.Property__c != null) {
                propertyIds.add(o.Property__c);
            }
        }
        if (propertyIds.isEmpty()) {
            return;
        }
        Map<Id, Property__c> properties = new Map<Id, Property__c>(
            [SELECT Id, Price__c FROM Property__c WHERE Id IN :propertyIds]
        );
        for (Offer__c o : offers) {
            Property__c p = properties.get(o.Property__c);
            if (p == null || p.Price__c == null || o.Offer_Amount__c == null) {
                continue;
            }
            Decimal maxAllowed = p.Price__c * MAX_PERCENT;
            if (o.Offer_Amount__c > maxAllowed) {
                o.Offer_Amount__c.addError('Offer cannot be more than 110% of the asking price (max ' + maxAllowed.setScale(0) + ').');
            }
        }
    }

    // After update: an Accepted offer creates an Open Deal (once)
    public static void handleStatusChange(List<Offer__c> offers, Map<Id, Offer__c> oldMap) {
        List<Offer__c> accepted = new List<Offer__c>();
        for (Offer__c o : offers) {
            Offer__c old = oldMap.get(o.Id);
            if (o.Status__c == 'Accepted' && old.Status__c != 'Accepted') {
                accepted.add(o);
            }
        }
        if (accepted.isEmpty()) {
            return;
        }
        Set<Id> offersWithDeal = new Set<Id>();
        for (Deal__c d : [SELECT Offer__c FROM Deal__c WHERE Offer__c IN :accepted]) {
            offersWithDeal.add(d.Offer__c);
        }
        List<Deal__c> newDeals = new List<Deal__c>();
        for (Offer__c o : accepted) {
            if (offersWithDeal.contains(o.Id)) {
                continue;
            }
            Decimal price = o.Counter_Amount__c != null ? o.Counter_Amount__c : o.Offer_Amount__c;
            newDeals.add(new Deal__c(
                Property__c = o.Property__c,
                Offer__c = o.Id,
                Sale_Price__c = price,
                Status__c = 'Open'
            ));
        }
        if (!newDeals.isEmpty()) {
            insert newDeals;
        }
    }
}