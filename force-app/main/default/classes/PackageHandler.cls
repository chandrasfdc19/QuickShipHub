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
}
