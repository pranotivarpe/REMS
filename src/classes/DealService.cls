public with sharing class DealService {

    // Can be called from a button or LWC later: closes the given deals
    public static void closeDeals(Set<Id> dealIds) {
        List<Deal__c> deals = [
            SELECT Id, Close_Date__c FROM Deal__c
            WHERE Id IN :dealIds AND Status__c != 'Closed'
        ];
        for (Deal__c d : deals) {
            d.Status__c = 'Closed';
            if (d.Close_Date__c == null) {
                d.Close_Date__c = Date.today();
            }
        }
        update deals;   // DealTrigger does the rest
    }

    // Before update: set commission when a deal becomes Closed
    public static void setCommissionOnClose(List<Deal__c> deals, Map<Id, Deal__c> oldMap) {
        List<Deal__c> closing = getNewlyClosed(deals, oldMap);
        if (closing.isEmpty()) {
            return;
        }
        Set<Id> agentIds = new Set<Id>();
        for (Deal__c d : closing) {
            if (d.Agent__c != null) {
                agentIds.add(d.Agent__c);
            }
        }
        Map<Id, Agent__c> agents = new Map<Id, Agent__c>(
            [SELECT Id, Tier__c FROM Agent__c WHERE Id IN :agentIds]
        );
        for (Deal__c d : closing) {
            String tier = agents.containsKey(d.Agent__c) ? agents.get(d.Agent__c).Tier__c : null;
            d.Commission__c = CommissionCalculator.calculate(d.Sale_Price__c, tier);
        }
    }

    // After update: property becomes Sold, owner gets a notification
    public static void afterClose(List<Deal__c> deals, Map<Id, Deal__c> oldMap) {
        List<Deal__c> closed = getNewlyClosed(deals, oldMap);
        if (closed.isEmpty()) {
            return;
        }
        Map<Id, Property__c> soldProperties = new Map<Id, Property__c>();
        for (Deal__c d : closed) {
            if (d.Property__c != null) {
                soldProperties.put(d.Property__c, new Property__c(Id = d.Property__c, Status__c = 'Sold'));
            }
        }
        if (!soldProperties.isEmpty()) {
            update soldProperties.values();
        }
        notifyOwners(closed);
    }

    private static List<Deal__c> getNewlyClosed(List<Deal__c> deals, Map<Id, Deal__c> oldMap) {
        List<Deal__c> result = new List<Deal__c>();
        for (Deal__c d : deals) {
            if (d.Status__c == 'Closed' && oldMap.get(d.Id).Status__c != 'Closed') {
                result.add(d);
            }
        }
        return result;
    }

    private static void notifyOwners(List<Deal__c> deals) {
        List<CustomNotificationType> types = [
            SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Deal_Closed' LIMIT 1
        ];
        if (types.isEmpty()) {
            return;
        }
        for (Deal__c d : deals) {
            Messaging.CustomNotification note = new Messaging.CustomNotification();
            note.setNotificationTypeId(types[0].Id);
            note.setTitle('Deal closed: ' + d.Name);
            note.setBody('Commission: ' + d.Commission__c);
            note.setTargetId(d.Id);
            note.send(new Set<String>{ d.OwnerId });
        }
    }
}