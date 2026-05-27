global class LeadScoreBatch implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext bc) {

        return Database.getQueryLocator(
            'SELECT Id, Rating, Industry, LeadSource, Lead_Score__c FROM Lead'
        );
    }

    global void execute(Database.BatchableContext bc, List<Lead> scope) {

        List<Lead> leadsToUpdate = new List<Lead>();

        for(Lead leadRecord : scope) {

            Integer score = 0;

            // Rating based score
            if(leadRecord.Rating == 'Hot') {
                score += 50;
            }
            else if(leadRecord.Rating == 'Warm') {
                score += 30;
            }
            else {
                score += 10;
            }

            // Industry based score
            if(leadRecord.Industry == 'Technology') {
                score += 25;
            }

            // Lead source score
            if(leadRecord.LeadSource == 'Web') {
                score += 15;
            }

            leadRecord.Lead_Score__c = score;

            leadsToUpdate.add(leadRecord);
        }

        if(!leadsToUpdate.isEmpty()) {
            update leadsToUpdate;
        }
    }

    global void finish(Database.BatchableContext bc) {

        System.debug('Lead Score Batch Completed');
    }
}