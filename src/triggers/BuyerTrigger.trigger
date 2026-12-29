trigger BuyerTrigger on Buyer__c (before insert) {
    PropertyAssignmentService.assignAgents(Trigger.new);
}