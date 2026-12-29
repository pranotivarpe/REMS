public with sharing class PropertyImageProcessor implements Queueable {
    private Set<Id> propertyIds;

    public PropertyImageProcessor(Set<Id> propertyIds) {
        this.propertyIds = propertyIds;
    }

    // Called by PropertyTrigger: queue a job only for new or changed image URLs
    public static void enqueueChanged(List<Property__c> props, Map<Id, Property__c> oldMap) {
        Set<Id> ids = new Set<Id>();
        for (Property__c p : props) {
            Property__c old = oldMap == null ? null : oldMap.get(p.Id);
            Boolean changed = old == null ? p.Image_URL__c != null : old.Image_URL__c != p.Image_URL__c;
            if (changed) {
                ids.add(p.Id);
            }
        }
        if (!ids.isEmpty() && !System.isQueueable() && !System.isBatch() && !System.isFuture()) {
            System.enqueueJob(new PropertyImageProcessor(ids));
        }
    }

    public void execute(QueueableContext ctx) {
        List<Property__c> updates = new List<Property__c>();
        for (Property__c p : [SELECT Id, Image_URL__c FROM Property__c WHERE Id IN :propertyIds]) {
            updates.add(new Property__c(Id = p.Id, Image_Valid__c = isValidImageUrl(p.Image_URL__c)));
        }
        if (!updates.isEmpty()) {
            update updates;
        }
    }

    public static Boolean isValidImageUrl(String url) {
        if (String.isBlank(url)) {
            return false;
        }
        String lower = url.trim().toLowerCase();
        if (!lower.startsWith('https://')) {
            return false;
        }
        String path = lower.substringBefore('?');
        return path.endsWith('.jpg') || path.endsWith('.jpeg') || path.endsWith('.png')
            || path.endsWith('.webp') || path.endsWith('.gif');
    }
}