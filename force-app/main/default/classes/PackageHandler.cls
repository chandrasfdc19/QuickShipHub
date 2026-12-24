public with sharing class PackageHandler 
{
    public static void calculateWeightAndShipping(list<package__c> packageList, map<id, package__c> oldPackageMap)
    {
        set<id> packageItemIds = new set<id>();
        if(packageList != null && !packageList.isEmpty())
        {
            for(package__C pkg :packageList)
            {
                if(pkg != null && pkg.delivery_order__c != null)
                {
                    packageItemIds.add(pkg.delivery_order__c);
                }

                if(oldPackageMap != null && !oldPackageMap.isEmpty())
                {
                    package__c oldPkg = oldPackageMap.get(pkg.id);
                    if(oldPkg != null && oldPkg.delivery_order__c != null)
                    {
                        packageItemIds.add(oldPkg.delivery_order__c);
                    }
                }

            }
        }
        if(packageItemIds.isEmpty())
        {
            return;
        }

        map<id, decimal> weightByOrderId = new map<id, decimal>();
        map<id, decimal> feesByOrderId = new map<id, decimal>();

        for(aggregateResult result : [select delivery_order__c orderId, sum(Weight_kg__c) totalWeight, sum(Shipping_Fees__c) totalFees 
            from package__c where delivery_order__c in : packageItemIds group by delivery_order__c])
        {
            Id orderId = (id) result.get('orderId');
            weightByOrderId.put(orderId, (decimal) result.get('totalWeight'));
            feesByOrderId.put(orderId, (decimal) result.get('totalFees'));
        }

        list<delivery_order__c> ordersToUpdate = new list<delivery_order__c>();

        for(id orderId :packageItemIds)
        {
            delivery_order__c order = new delivery_order__c(id = orderId);
            order.Total_Weight_Kg__c = weightByOrderId.containsKey(orderId) ? weightByOrderId.get(orderId) : 0;
            order.Base_Shipping_Cost__c = feesByOrderId.containsKey(orderId) ? feesByOrderId.get(orderId) : 0;
            ordersToUpdate.add(order);
        }

        update ordersToUpdate;

    }

    public static void interceptDeletion(list<delivery_order__c> orders)
    {
        if(orders !=null && !orders.isEmpty())
        {
            for(delivery_order__c order : orders)
            {
                if(order.Status__c == 'Delivered' || order.Status__c == 'In transit')
                {
                    order.addError('Cannot delete the order.');
                }
            }
        }
    }

    public static void countDeliveries(list<delivery_order__c> orders, map<id, delivery_order__c> oldOrderMap)
    {
        set<id> driverIds = new set<id>();

        if(orders != null && !orders.isEmpty())
        {
            for(delivery_order__c orderCount : orders)
            {
                if(orderCount != null && orderCount.assigned_driver__c != null)
                {
                    driverIds.add(orderCount.assigned_driver__c);
                }
                if(orderCount != null && oldOrderMap != null && oldOrderMap.containsKey(orderCount.id))
                {
                    delivery_order__c oldOrder = oldOrderMap.get(orderCount.id);
                    if(oldOrder != null && oldOrder.assigned_driver__c != null)
                    {
                        driverIds.add(oldOrder.assigned_driver__c);
                    }
                }
            }
        }
        if(driverIds.isEmpty())
        {
            return;
        }

        map<id, integer> deliveryCountByDriverId = new map<id, integer>();

        for (Id driverId : driverIds) 
            {
                deliveryCountByDriverId.put(driverId, 0);
            }

        for(aggregateResult result : [select assigned_driver__c driverId, count(id) deliveryCount from delivery_order__c 
                                        where assigned_driver__c in : driverIds and status__c not in ('Delivered', 'Cancelled') 
                                        group by assigned_driver__c])
        {
            Id driver = (id) result.get('driverId');
            deliveryCountByDriverId.put(driver, (integer) result.get('deliveryCount'));
        }

            list<driver__c> driversToUpdate = new list<driver__c>();
            
            for(id driverListId : driverIds)
            {
                driver__c driver = new driver__c(id = driverListId);
                driver.Active_Deliveries_count__c = deliveryCountByDriverId.get(driverListId);
                driversToUpdate.add(driver);
            }

            List<Database.SaveResult> results = Database.update(driversToUpdate, false);
            for(Database.SaveResult result : results)
            {
                if(!result.isSuccess())
                {
                    for(Database.Error err : result.getErrors())
                    {
                        System.debug('Update driver error: ' + err.getMessage());
                    }
                }
            }
        

    }
}