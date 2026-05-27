@isTest
private class LeadScoreBatchTest {

    @isTest
    static void testLeadScoreBatch() {

        List<Lead> leads = new List<Lead>();

        for(Integer i = 0; i < 5; i++) {

            leads.add(
                new Lead(
                    FirstName = 'Test',
                    LastName = 'Lead ' + i,
                    Company = 'ABC',
                    Rating = 'Hot',
                    Industry = 'Technology',
                    LeadSource = 'Web',
                    Status = 'Open - Not Contacted'
                )
            );
        }

        insert leads;

        Test.startTest();

        LeadScoreBatch batch =
            new LeadScoreBatch();

        Database.executeBatch(batch, 200);

        Test.stopTest();

        List<Lead> updatedLeads =
        [
            SELECT Lead_Score__c
            FROM Lead
        ];

        for(Lead leadRecord : updatedLeads) {

            System.assert(
                leadRecord.Lead_Score__c > 0
            );
        }
    }
}