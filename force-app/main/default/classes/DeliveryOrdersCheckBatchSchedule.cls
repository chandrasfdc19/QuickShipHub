global with sharing class DeliveryOrdersCheckBatchSchedule implements system.schedulable
{
    global void execute(System.SchedulableContext context) 
    {
        database.executeBatch(new DeliveryOrdersCheckBatch(), 200);
    }
}