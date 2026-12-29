public with sharing class AgentPerformanceReport implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id FROM Agent__c');
    }

    public void execute(Database.BatchableContext bc, List<Agent__c> agents) {
        Map<Id, Agent__c> updates = new Map<Id, Agent__c>();
        for (Agent__c a : agents) {
            updates.put(a.Id, new Agent__c(
                Id = a.Id,
                Deals_Closed__c = 0,
                Total_Revenue__c = 0,
                Total_Commission__c = 0,
                Conversion_Rate__c = 0,
                KPI_Updated_On__c = Date.today()
            ));
        }

        Map<Id, Integer> totalDeals = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Agent__c agentId, COUNT(Id) total FROM Deal__c
            WHERE Agent__c IN :updates.keySet()
            GROUP BY Agent__c
        ]) {
            totalDeals.put((Id) ar.get('agentId'), (Integer) ar.get('total'));
        }

        for (AggregateResult ar : [
            SELECT Agent__c agentId, COUNT(Id) dealsClosed,
                   SUM(Sale_Price__c) revenue, SUM(Commission__c) commission
            FROM Deal__c
            WHERE Agent__c IN :updates.keySet() AND Status__c = 'Closed'
            GROUP BY Agent__c
        ]) {
            Id agentId = (Id) ar.get('agentId');
            Agent__c a = updates.get(agentId);
            Integer closedCount = (Integer) ar.get('dealsClosed');
            Integer allCount = totalDeals.get(agentId);
            a.Deals_Closed__c = closedCount;
            a.Total_Revenue__c = (Decimal) ar.get('revenue');
            a.Total_Commission__c = ar.get('commission') == null ? 0 : (Decimal) ar.get('commission');
            a.Conversion_Rate__c = allCount > 0 ? (closedCount * 100.0 / allCount).setScale(2) : 0;
        }
        update updates.values();
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('AgentPerformanceReport finished');
    }

    // Schedulable: lets the batch run itself every month
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new AgentPerformanceReport(), 200);
    }
}