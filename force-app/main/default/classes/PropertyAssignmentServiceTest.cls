@isTest
private class PropertyAssignmentServiceTest {

    @isTest
    static void buyersAreSpreadAcrossAgents() {
        Agent__c a1 = TestDataFactory.createAgent('Senior', 'Baner');
        Agent__c a2 = TestDataFactory.createAgent('Junior', 'Baner');
        List<Buyer__c> buyers = new List<Buyer__c>{
            new Buyer__c(Name = 'B1', Email__c = 'b1@test.com', Preferred_Area__c = 'Baner'),
            new Buyer__c(Name = 'B2', Email__c = 'b2@test.com', Preferred_Area__c = 'Baner')
        };
        Test.startTest();
        insert buyers;
        Test.stopTest();
        Set<Id> assigned = new Set<Id>();
        for (Buyer__c b : [SELECT Assigned_Agent__c FROM Buyer__c]) {
            assigned.add(b.Assigned_Agent__c);
        }
        System.assertEquals(new Set<Id>{ a1.Id, a2.Id }, assigned);
    }

    @isTest
    static void noAgentInAreaLeavesBlank() {
        Test.startTest();
        Buyer__c b = TestDataFactory.createBuyer('Wakad');
        Test.stopTest();
        System.assertEquals(null, [SELECT Assigned_Agent__c FROM Buyer__c WHERE Id = :b.Id].Assigned_Agent__c);
    }
}