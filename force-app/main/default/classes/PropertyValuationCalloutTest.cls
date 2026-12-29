@isTest
private class PropertyValuationCalloutTest {

    private class ValuationMock implements HttpCalloutMock {
        private Integer statusCode;
        private String body;
        ValuationMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }
        public HttpResponse respond(HttpRequest req) {
            System.assertEquals('GET', req.getMethod());
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(statusCode);
            res.setBody(body);
            return res;
        }
    }

    @isTest
    static void updatesEstimatedValue() {
        Property__c p = TestDataFactory.createProperty('Baner', 5000000);
        Test.setMock(HttpCalloutMock.class, new ValuationMock(200, '{"estimatedValue": 5200000}'));
        Test.startTest();
        PropertyValuationCallout.updateValuationsAsync(new Set<Id>{ p.Id });
        Test.stopTest();
        System.assertEquals(5200000, [SELECT Estimated_Value__c FROM Property__c WHERE Id = :p.Id].Estimated_Value__c);
    }

    @isTest
    static void errorResponseLeavesValueEmpty() {
        Property__c p = TestDataFactory.createProperty('Baner', 5000000);
        Test.setMock(HttpCalloutMock.class, new ValuationMock(500, '{"error": "down"}'));
        Test.startTest();
        PropertyValuationCallout.updateValuationsAsync(new Set<Id>{ p.Id });
        Test.stopTest();
        System.assertEquals(null, [SELECT Estimated_Value__c FROM Property__c WHERE Id = :p.Id].Estimated_Value__c);
    }
}