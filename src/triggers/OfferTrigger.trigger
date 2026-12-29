trigger OfferTrigger on Offer__c (before insert, after update) {
    if (Trigger.isBefore && Trigger.isInsert) {
        OfferTriggerHandler.validateMaxOffer(Trigger.new);
    }
    if (Trigger.isAfter && Trigger.isUpdate) {
        OfferTriggerHandler.handleStatusChange(Trigger.new, Trigger.oldMap);
    }
}