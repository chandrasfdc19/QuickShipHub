trigger ActiveDeliveryCount on Delivery_Order__c (after insert, after update, after delete, after undelete) 
{
    if(trigger.isAfter)
    {
        if(trigger.isInsert || trigger.isUndelete)
        {
            PackageHandler.countDeliveries(trigger.new, null);
        }
        else if(trigger.isUpdate)
        {
            PackageHandler.countDeliveries(trigger.new, trigger.oldMap);
        }
        else if(trigger.isDelete)
        {
            PackageHandler.countDeliveries(trigger.old, null);
        }
    }
}