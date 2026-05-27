global class LeadScoreScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {

        LeadScoreBatch batchJob = new LeadScoreBatch();

        Database.executeBatch(batchJob, 200);
    }
}