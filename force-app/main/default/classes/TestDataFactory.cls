@isTest
public class TestDataFactory {

    public static Property__c createProperty() {
        return createProperty('Baner', 5000000);
    }

    public static Property__c createProperty(String area, Decimal price) {
        Property__c p = new Property__c(
            Name = 'Test Property ' + area,
            Type__c = 'Residential',
            Price__c = price,
            Area__c = area,
            Status__c = 'Available'
        );
        insert p;
        return p;
    }

    public static Buyer__c createBuyer() {
        return createBuyer('Baner');
    }

    public static Buyer__c createBuyer(String area) {
        Buyer__c b = new Buyer__c(Name = 'Test Buyer', Email__c = 'buyer@test.com', Preferred_Area__c = area);
        insert b;
        return b;
    }

    public static Agent__c createAgent(String tier, String area) {
        Agent__c a = new Agent__c(Name = 'Test Agent ' + tier, Tier__c = tier, Territory__c = area, Is_Available__c = true);
        insert a;
        return a;
    }

    // Not inserted, so tests can insert one or 200 at once
    public static Offer__c buildOffer(Id propertyId, Id buyerId, Decimal amount) {
        return new Offer__c(
            Property__c = propertyId,
            Buyer__c = buyerId,
            Offer_Amount__c = amount,
            Expiry_Date__c = Date.today().addDays(7),
            Status__c = 'Submitted'
        );
    }

    public static Deal__c createDeal() {
        Property__c p = createProperty();
        return createDeal(p.Id, null, p.Price__c);
    }

    public static Deal__c createDeal(Id propertyId, Id agentId, Decimal salePrice) {
        Deal__c d = new Deal__c(Property__c = propertyId, Agent__c = agentId, Sale_Price__c = salePrice, Status__c = 'Open');
        insert d;
        return d;
    }
}