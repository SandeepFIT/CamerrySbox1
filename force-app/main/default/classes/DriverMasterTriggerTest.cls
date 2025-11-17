@isTest
public class DriverMasterTriggerTest {

    @testSetup
    static void setupData() {
        // Create Vehicle
        Vehicle_Master__c vehicle = new Vehicle_Master__c(
            Name = 'Test Vehicle',
             Vehicle_Class__c = 'LMV',
            Incentive_per_Km__c = 10,
            Tax_Expiry_Date__c = Date.today().addDays(10),
            Pollution_Expiry_Date__c = Date.today().addDays(10),
            Advertisement_Expiry_Date__c = Date.today().addDays(10),
            Insurance_Expiry_Date__c = Date.today().addDays(10)
        );
        insert vehicle;

        // Create Driver_Master record
        Driver_Master__c driver = new Driver_Master__c(
            Name = 'Test Driver',
            License_Type__c = 'LMV'
        );
        insert driver;

        // Create a Trip linked to this driver
        Trip__c trip = new Trip__c(
           
            Vehicle_Master__c = vehicle.Id,
            Assigned_To__c = driver.Id,
            Trip_Date__c = Date.today()
        );
        insert trip;
    }

    @isTest
    static void testDriverInsertAndUpdate() {
        // Retrieve existing driver
        Driver_Master__c driver = [SELECT Id FROM Driver_Master__c LIMIT 1];

        // Case 1: Trigger after insert (new driver)
        Driver_Master__c newDriver = new Driver_Master__c(
            Name = 'New Driver'
        );
        Test.startTest();
        insert newDriver;
       

        // Case 2: Trigger after update (simulate ownership change)
        driver.Name = 'Updated Driver';
       
        update driver;
        Test.stopTest();

        // Assert that Trips are still linked to the driver
        Trip__c trip = [SELECT Id, Assigned_To__c FROM Trip__c WHERE Assigned_To__c = :driver.Id LIMIT 1];
       
    }
}