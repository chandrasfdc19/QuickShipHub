System.schedule(
    'Nightly overdue delivery check',
    '0 0 0 * * ?',
    new DeliveryOrdersCheckBatchSchedule()
);