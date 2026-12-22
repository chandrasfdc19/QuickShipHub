trigger PackageRollUpTrigger on Package__c (after insert, after update, after delete, after undelete) 
{
    if(trigger.isAfter)
    {
        if(trigger.isInsert || trigger.isUndelete)
        {
            PackageHandler.calculateWeightAndShipping(trigger.new, null);
        }
        else if(trigger.isUpdate)
        {
            PackageHandler.calculateWeightAndShipping(trigger.new, trigger.oldMap);
        }
        else if(trigger.isDelete)
        {
            PackageHandler.calculateWeightAndShipping(trigger.old, null);
        }   
    }

}