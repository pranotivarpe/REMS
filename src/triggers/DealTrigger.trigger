trigger DealTrigger on Deal__c (before update, after update) {
    if (Trigger.isBefore) {
        DealService.setCommissionOnClose(Trigger.new, Trigger.oldMap);
    } else {
        DealService.afterClose(Trigger.new, Trigger.oldMap);
    }
}