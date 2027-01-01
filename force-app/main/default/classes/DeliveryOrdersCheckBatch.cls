public with sharing class DeliveryOrdersCheckBatch implements Database.Batchable<SObject> 
{

    public Database.QueryLocator start(Database.BatchableContext context) 
    { 
        return Database.getQueryLocator([SELECT Id FROM Delivery_order__c 
                                                where Expected_Delivery_Date__c  < TODAY 
                                                and status__c not in ('Delivered', 'Cancelled', 'Delayed')]);
    }

    public void execute(Database.BatchableContext context, List<SObject> scope) 
    {
        list<delivery_order__c> ordersToUpdate = new list<delivery_order__c>();
        for (SObject record : scope) 
        {
            Delivery_Order__c orderRecord = (Delivery_Order__c) record;
            orderRecord.Status__c = 'Delayed';
            ordersToUpdate.add(orderRecord);
        }
        if(!ordersToUpdate.isEmpty())
        {
            update ordersToUpdate;
        }
    }

    public void finish(Database.BatchableContext context) 
    {

    }
}
