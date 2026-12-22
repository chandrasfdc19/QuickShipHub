public class InsertAccountsHelper
{
    public static void createAccount()
    {
        list<string> accNames = new List<string>{'VN Minerals', 'SR Exports and Imports', 'Viva Condos'};
        list<string> accIndustry = new list<string>{'Mining', 'Export/Import', 'Real Estate'};
        list<string> accType = new list<string>{'Customer - Direct'};

        list<Account> accList = new list<Account>();

        for(integer i = 0; i < accNames.size(); i++)
        {
            Account acc = new Account();
            acc.Name = accNames[i];
            acc.Industry = accIndustry[i];
            acc.Type = accType[0]; 
            accList.add(acc);
        }

        if(!accList.isEmpty())
        {
            list<database.saveResult> saveResults = database.insert(accList, False);
            for(database.saveResult sr : saveResults)
            {
                if(sr.isSuccess())
                {
                    system.debug('Account Creation Successful:' +sr.getId());

                }
                else
                {
                    for(database.Error err : sr.getErrors())
                    {
                        system.debug('Account Creation failed:' +err.getMessage());
                        system.debug('Status cod is:' +err.getStatusCode());
                        system.debug('Effected fields are:' +err.getFields());
                    }
                }
            }
        }
        else
        {
            system.debug('Account list is empty');
        }

        createContact(accList);
    }

    public static void createContact(list<Account> accList)
    {
        list<string> conFirstName = new list<string>{'John', 'Peter', 'David'};
        list<string> conLastName = new list<string>{'Doe', 'Parker', 'Smith'};

        list<contact> conList = new list<contact>();

        for(integer i = 0; i < conFirstName.size(); i++)
        {
            contact con = new contact();
            con.FirstName = conFirstName[i];  
            con.LastName = conLastName[i];
            con.AccountId = accList[i].Id;
            conList.add(con);
        }
        if(!conList.isEmpty()) {
            insert conList;
        }

    }
}