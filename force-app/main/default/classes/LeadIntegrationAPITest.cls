@isTest
private class LeadIntegrationAPITest {

    @isTest
    static void testCreateLead() {

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestUri = '/services/apexrest/leads/';
        req.httpMethod = 'POST';

        req.requestBody = Blob.valueOf(
            '{"firstName":"John","lastName":"Doe","company":"TechNova","email":"john@test.com","phone":"9999999999"}'
        );

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();

        LeadIntegrationAPI.APIResponse response =
            LeadIntegrationAPI.createLead();

        Test.stopTest();

        System.assertEquals(true, response.success);

        List<Lead> leads =
        [
            SELECT Id, Email
            FROM Lead
            WHERE Email = 'john@test.com'
        ];

        System.assertEquals(1, leads.size());
    }

    @isTest
    static void testGetLeads() {

        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'ABC',
            Status = 'Open - Not Contacted'
        );

        insert testLead;

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestUri = '/services/apexrest/leads/';
        req.httpMethod = 'GET';

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();

        List<Lead> leads =
            LeadIntegrationAPI.getLeads();

        Test.stopTest();

        System.assert(leads.size() > 0);
    }

    @isTest
    static void testUpdateLead() {

        Lead testLead = new Lead(
            FirstName = 'Old',
            LastName = 'Lead',
            Company = 'Old Company',
            Status = 'Open - Not Contacted'
        );

        insert testLead;

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestUri = '/services/apexrest/leads/';
        req.httpMethod = 'PUT';

        req.requestBody = Blob.valueOf(
            '{"leadId":"' + testLead.Id + '","company":"New Company","phone":"8888888888"}'
        );

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();

        LeadIntegrationAPI.APIResponse response =
            LeadIntegrationAPI.updateLead();

        Test.stopTest();

        System.assertEquals(true, response.success);

        Lead updatedLead =
        [
            SELECT Company, Phone
            FROM Lead
            WHERE Id = :testLead.Id
        ];

        System.assertEquals(
            'New Company',
            updatedLead.Company
        );
    }

    @isTest
    static void testDeleteLead() {

        Lead testLead = new Lead(
            FirstName = 'Delete',
            LastName = 'Lead',
            Company = 'ABC',
            Status = 'Open - Not Contacted'
        );

        insert testLead;

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestUri =
            '/services/apexrest/leads?id=' +
            testLead.Id;

        req.httpMethod = 'DELETE';

        req.addParameter(
            'id',
            testLead.Id
        );

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();

        LeadIntegrationAPI.APIResponse response =
            LeadIntegrationAPI.deleteLead();

        Test.stopTest();

        System.assertEquals(true, response.success);

        Integer countLead =
        [
            SELECT Count()
            FROM Lead
            WHERE Id = :testLead.Id
        ];

        System.assertEquals(0, countLead);
    }
}