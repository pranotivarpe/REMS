public with sharing class PropertyValuationCallout {
    public static final String ENDPOINT = 'https://propertyvaluation.example.com/api/valuation';

    @future(callout=true)
    public static void updateValuationsAsync(Set<Id> propertyIds) {
        updateValuations(propertyIds);
    }

    public static void updateValuations(Set<Id> propertyIds) {
        List<Property__c> toUpdate = new List<Property__c>();
        for (Property__c p : [SELECT Id, Area__c FROM Property__c WHERE Id IN :propertyIds]) {
            Decimal value = getEstimatedValue(p.Id, p.Area__c);
            if (value != null) {
                toUpdate.add(new Property__c(Id = p.Id, Estimated_Value__c = value));
            }
        }
        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }

    // REST GET, expects JSON like {"estimatedValue": 9500000}
    public static Decimal getEstimatedValue(Id propertyId, String area) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(ENDPOINT + '?propertyId=' + propertyId
            + '&area=' + EncodingUtil.urlEncode(area == null ? '' : area, 'UTF-8'));
        req.setMethod('GET');
        req.setTimeout(10000);

        HttpResponse res = new Http().send(req);
        if (res.getStatusCode() != 200) {
            return null;
        }
        Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
        Object value = body.get('estimatedValue');
        return value == null ? null : Decimal.valueOf(String.valueOf(value));
    }
}