List<Delivery_Order__c> deliveryOrders = [
    SELECT Id, Assigned_Driver__c
    FROM Delivery_Order__c
    WHERE Assigned_Driver__c != null
];

PackageHandler.countDeliveries(deliveryOrders, null);