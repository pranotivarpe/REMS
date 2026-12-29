trigger PropertyTrigger on Property__c (after insert, after update) {
    PropertyImageProcessor.enqueueChanged(Trigger.new, Trigger.oldMap);
}