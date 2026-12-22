trigger preventDeletionTrigger on Delivery_Order__c (before delete) 
{
    PackageHandler.interceptDeletion(trigger.old);
}