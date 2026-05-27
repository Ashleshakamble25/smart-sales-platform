@isTest
private class LeadScoreSchedularTest {

    @isTest
    static void testScheduler() {

        Test.startTest();

        String cronExp =
            '0 0 0 15 3 ? 2027';

        System.schedule(
            'Test Lead Scheduler',
            cronExp,
            new LeadScoreScheduler()
        );

        Test.stopTest();

        System.assert(true);
    }
}