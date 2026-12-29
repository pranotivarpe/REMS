public with sharing class RemsController {

    @AuraEnabled(cacheable=true)
    public static List<Property__c> getProperties(String area, String propertyType, Decimal minPrice, Decimal maxPrice) {
        String soql = 'SELECT Id, Name, Price__c, Status__c, Area__c, Type__c, Image_URL__c, Address__c '
                    + 'FROM Property__c WHERE Status__c != \'Sold\'';
        if (String.isNotBlank(area)) {
            soql += ' AND Area__c = :area';
        }
        if (String.isNotBlank(propertyType)) {
            soql += ' AND Type__c = :propertyType';
        }
        if (minPrice != null) {
            soql += ' AND Price__c >= :minPrice';
        }
        if (maxPrice != null) {
            soql += ' AND Price__c <= :maxPrice';
        }
        soql += ' ORDER BY CreatedDate DESC LIMIT 50';
        return Database.query(soql, AccessLevel.USER_MODE);
    }

    @AuraEnabled(cacheable=true)
    public static List<Offer__c> getOffers(Id propertyId) {
        return [
            SELECT Id, Name, Buyer__r.Name, Offer_Amount__c, Counter_Amount__c, Status__c, Expiry_Date__c
            FROM Offer__c
            WHERE Property__c = :propertyId
            WITH USER_MODE
            ORDER BY Offer_Amount__c DESC
        ];
    }

    @AuraEnabled
    public static void updateOfferStatus(Id offerId, String status) {
        if (status != 'Accepted' && status != 'Rejected') {
            throw new AuraHandledException('Status must be Accepted or Rejected');
        }
        try {
            update new Offer__c(Id = offerId, Status__c = status);
        } catch (DmlException e) {
            throw new AuraHandledException(e.getDmlMessage(0));
        }
    }

    @AuraEnabled(cacheable=true)
    public static DashboardSummary getAgentDashboard() {
        DashboardSummary s = new DashboardSummary();
        List<Agent__c> agents = [SELECT Id, Name, Tier__c FROM Agent__c WHERE User__c = :UserInfo.getUserId() LIMIT 1];
        if (agents.isEmpty()) {
            s.agentName = UserInfo.getName();
            return s;
        }
        Agent__c a = agents[0];
        s.hasAgent = true;
        s.agentName = a.Name;
        s.tier = a.Tier__c;

        for (Deal__c d : [
            SELECT Id, Name, Property__r.Name, Sale_Price__c, Status__c, Commission__c, Close_Date__c
            FROM Deal__c WHERE Agent__c = :a.Id ORDER BY CreatedDate DESC
        ]) {
            if (d.Status__c == 'Closed') {
                s.closedDeals++;
                s.totalRevenue += d.Sale_Price__c == null ? 0 : d.Sale_Price__c;
                s.totalCommission += d.Commission__c == null ? 0 : d.Commission__c;
            } else if (d.Status__c != 'Cancelled') {
                s.openDeals++;
            }
            if (s.deals.size() < 10) {
                s.deals.add(d);
            }
        }

        s.visits = [
            SELECT Id, Name, Property__r.Name, Buyer__r.Name, Visit_Date__c, Status__c
            FROM Visit__c
            WHERE Property__r.Agent__c = :UserInfo.getUserId() AND Visit_Date__c >= :System.now()
            ORDER BY Visit_Date__c LIMIT 10
        ];
        return s;
    }

    public class DashboardSummary {
        @AuraEnabled public Boolean hasAgent = false;
        @AuraEnabled public String agentName;
        @AuraEnabled public String tier;
        @AuraEnabled public Integer openDeals = 0;
        @AuraEnabled public Integer closedDeals = 0;
        @AuraEnabled public Decimal totalRevenue = 0;
        @AuraEnabled public Decimal totalCommission = 0;
        @AuraEnabled public List<Deal__c> deals = new List<Deal__c>();
        @AuraEnabled public List<Visit__c> visits = new List<Visit__c>();
    }
}