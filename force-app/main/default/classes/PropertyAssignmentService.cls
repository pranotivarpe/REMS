public with sharing class PropertyAssignmentService {

    // Gives each new buyer the available agent in their area with the fewest buyers
    public static void assignAgents(List<Buyer__c> buyers) {
        Set<String> areas = new Set<String>();
        for (Buyer__c b : buyers) {
            if (b.Assigned_Agent__c == null && b.Preferred_Area__c != null) {
                areas.add(b.Preferred_Area__c);
            }
        }
        if (areas.isEmpty()) {
            return;
        }

        Map<String, List<Agent__c>> agentsByArea = new Map<String, List<Agent__c>>();
        Map<Id, Integer> buyerCount = new Map<Id, Integer>();
        for (Agent__c a : [
            SELECT Id, Territory__c FROM Agent__c
            WHERE Is_Available__c = true AND Territory__c IN :areas
        ]) {
            if (!agentsByArea.containsKey(a.Territory__c)) {
                agentsByArea.put(a.Territory__c, new List<Agent__c>());
            }
            agentsByArea.get(a.Territory__c).add(a);
            buyerCount.put(a.Id, 0);
        }
        if (buyerCount.isEmpty()) {
            return;
        }

        for (AggregateResult ar : [
            SELECT Assigned_Agent__c agentId, COUNT(Id) total FROM Buyer__c
            WHERE Assigned_Agent__c IN :buyerCount.keySet()
            GROUP BY Assigned_Agent__c
        ]) {
            buyerCount.put((Id) ar.get('agentId'), (Integer) ar.get('total'));
        }

        for (Buyer__c b : buyers) {
            if (b.Assigned_Agent__c != null) {
                continue;
            }
            List<Agent__c> candidates = agentsByArea.get(b.Preferred_Area__c);
            if (candidates == null) {
                continue;
            }
            Agent__c best;
            for (Agent__c a : candidates) {
                if (best == null || buyerCount.get(a.Id) < buyerCount.get(best.Id)) {
                    best = a;
                }
            }
            b.Assigned_Agent__c = best.Id;
            buyerCount.put(best.Id, buyerCount.get(best.Id) + 1);
        }
    }
}