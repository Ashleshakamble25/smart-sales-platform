@RestResource(urlMapping='/leads/*')
global with sharing class LeadIntegrationAPI {

    @HttpPost
    global static APIResponse createLead() {

        RestResponse response = RestContext.response;

        try {

            RestRequest request = RestContext.request;

            String requestBody = request.requestBody.toString();

            LeadRequest leadData =
                (LeadRequest) JSON.deserialize(
                    requestBody,
                    LeadRequest.class
                );

            // Duplicate Check
            List<Lead> existingLeads =
            [
                SELECT Id
                FROM Lead
                WHERE Email = :leadData.email
                LIMIT 1
            ];

            if (!existingLeads.isEmpty()) {

                response.statusCode = 400;

                return new APIResponse(
                    false,
                    'Lead already exists',
                    null
                );
            }

            Lead newLead = new Lead();

            newLead.FirstName = leadData.firstName;
            newLead.LastName = leadData.lastName;
            newLead.Company = leadData.company;
            newLead.Email = leadData.email;
            newLead.Phone = leadData.phone;
            newLead.Status = 'Open - Not Contacted';

            insert newLead;

            response.statusCode = 201;

            return new APIResponse(
                true,
                'Lead Created Successfully',
                newLead.Id
            );

        } catch (Exception e) {

            response.statusCode = 500;

            return new APIResponse(
                false,
                e.getMessage(),
                null
            );
        }
    }

    @HttpGet
global static List<Lead> getLeads() {

    return [
        SELECT Id,
               FirstName,
               LastName,
               Company,
               Email,
               Phone,
               Status
        FROM Lead
        ORDER BY CreatedDate DESC
        LIMIT 10
    ];
}

@HttpPut
global static APIResponse updateLead() {

    RestResponse response = RestContext.response;

    try {

        RestRequest request = RestContext.request;

        String requestBody =
            request.requestBody.toString();

        UpdateLeadRequest leadData =
            (UpdateLeadRequest)
            JSON.deserialize(
                requestBody,
                UpdateLeadRequest.class
            );

        Lead existingLead =
        [
            SELECT Id,
                   Company,
                   Phone
            FROM Lead
            WHERE Id = :leadData.leadId
            LIMIT 1
        ];

        existingLead.Company =
            leadData.company;

        existingLead.Phone =
            leadData.phone;

        update existingLead;

        response.statusCode = 200;

        return new APIResponse(
            true,
            'Lead Updated Successfully',
            existingLead.Id
        );

    } catch (Exception e) {

        response.statusCode = 500;

        return new APIResponse(
            false,
            e.getMessage(),
            null
        );
    }
}

@HttpDelete
global static APIResponse deleteLead() {

    RestResponse response = RestContext.response;

    try {

        String leadId =
            RestContext.request.params.get('id');

        Lead leadToDelete =
        [
            SELECT Id
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
        ];

        delete leadToDelete;

        response.statusCode = 200;

        return new APIResponse(
            true,
            'Lead Deleted Successfully',
            leadId
        );

    } catch (Exception e) {

        response.statusCode = 500;

        return new APIResponse(
            false,
            e.getMessage(),
            null
        );
    }
}

    // Request Wrapper
    global class LeadRequest {

        public String firstName;
        public String lastName;
        public String company;
        public String email;
        public String phone;
    }

    // Response Wrapper
    global class APIResponse {

        public Boolean success;
        public String message;
        public String leadId;

        public APIResponse(
            Boolean success,
            String message,
            String leadId
        ) {
            this.success = success;
            this.message = message;
            this.leadId = leadId;
        }
    }

    global class UpdateLeadRequest {

    public String leadId;
    public String company;
    public String phone;
}
}