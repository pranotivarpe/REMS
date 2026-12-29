@isTest
private class PropertyImageProcessorTest {

    @isTest
    static void urlRules() {
        System.assert(PropertyImageProcessor.isValidImageUrl('https://site.com/house.jpg'));
        System.assert(PropertyImageProcessor.isValidImageUrl('https://site.com/house.PNG?w=400'));
        System.assert(!PropertyImageProcessor.isValidImageUrl('http://site.com/house.jpg'));
        System.assert(!PropertyImageProcessor.isValidImageUrl('https://site.com/page.html'));
        System.assert(!PropertyImageProcessor.isValidImageUrl(null));
    }

    @isTest
    static void queueableFlagsProperties() {
        Property__c good = new Property__c(Name = 'Good', Type__c = 'Residential', Price__c = 100, Area__c = 'Baner',
                                           Image_URL__c = 'https://site.com/a.jpg');
        Property__c bad = new Property__c(Name = 'Bad', Type__c = 'Residential', Price__c = 100, Area__c = 'Baner',
                                          Image_URL__c = 'https://site.com/a.txt');
        Test.startTest();
        insert new List<Property__c>{ good, bad };
        Test.stopTest();
        System.assertEquals(true, [SELECT Image_Valid__c FROM Property__c WHERE Id = :good.Id].Image_Valid__c);
        System.assertEquals(false, [SELECT Image_Valid__c FROM Property__c WHERE Id = :bad.Id].Image_Valid__c);
    }
}