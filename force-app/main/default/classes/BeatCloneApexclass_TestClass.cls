@IsTest(SeeAllData=true)
public class BeatCloneApexclass_TestClass {
    static testMethod void testClass(){
        
        Profile profile = [SELECT Id FROM Profile WHERE Name='Area Sales Manager'];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@fingertip.com',
            Username = 'testuse2r@fingertip.com',
            ProfileId = profile.Id,
            Alias = 'tuser',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles'
        );
        insert testUser;
        
        Beat__c beat = new Beat__c();
        //beat.lead__c = vis.Id;
        beat.Year__c = '2024';
        beat.Month__c = '5';
        beat.OwnerId = testUser.Id;
        insert beat;
        
        Beat__c beat2 = new Beat__c();
        //beat.lead__c = vis.Id;
        beat2.Year__c = '2024';
        beat2.Month__c = '6';
        beat2.OwnerId = testUser.Id;
        insert beat2;
        
        Day__c days = new Day__c();
        days.Date__c = system.today();
        days.Beat__c = beat.Id;
        insert days;
 
        List<Day__c> testDaysList2=new List<Day__c>();
        for(integer i=0 ; i<40 ; i++) {
            Day__c days2 = new Day__c();
            days2.Date__c = system.today();
        	days2.Beat__c = beat2.Id;
            testDaysList2.add(days2);
        }
        
        insert testDaysList2;
        
        List<Day__c> testDaysList=new List<Day__c>();
        testDaysList.add(days);
        
        List<Visit__c> testVisitsList = new List<Visit__c>();		
        List<Visit__c> testVisitsList2 = new List<Visit__c>();
        
        for(Day__c day : testDaysList) {
            Visit__c testVisit = new Visit__c(Day__c = day.Id, Planned_Start_Time__c = day.Date__c);
            testVisitsList.add(testVisit);
        }
        insert testVisitsList;
        for(Day__c day : testDaysList2) {
            Visit__c testVisit = new Visit__c(Day__c = day.Id,Beat__c=beat2.Id, Planned_Start_Time__c = day.Date__c);
            testVisitsList2.add(testVisit);
        }
        
        insert testVisitsList2;
        system.runAs(testUser){
            BeatCloneApexclass.cloneBeat(beat,beat2.Id,testUser.Id);
              BeatCloneApexclass.testMeth();
            
            //BeatCloneApexclass.cloneBeat(beat2,beat.Id,testUser.Id);
        }
    }
    
}