@IsTest
public class PreventDuplicateSecondarySalesTest {

    @IsTest
    static void testTriggerPreventsDuplicates() {
        // Create a test account for Customer__c lookup
           Customer_Group__c gp = new   Customer_Group__c();
        gp.Name='Teat_1231';
        insert gp;
      Account acc = new Account();
              acc.Name = 'TEST CLASS';
        acc.Customer_Type__c='Modern Trade';
        acc.Price_Group__c='Distributer';
        acc.Customer_Group__c=gp.id;
        acc.Customer_Preference__c='Ice Cream';
        acc.Customer_Code__c=gp.id;
            insert acc;

        // === Step 1: Insert a unique record (should work) ===
        Secondary_Sales__c sale1 = new Secondary_Sales__c(
            Month__c = '1',
            Year__c = '2025',
            Customer__c = acc.Id
        );
        insert sale1;

        // === Step 2: Try inserting a duplicate record (should fail) ===
        Secondary_Sales__c duplicateSale = new Secondary_Sales__c(
            Month__c = '1',
            Year__c = '2025',
            Customer__c = acc.Id
        );
        try {
            insert duplicateSale;
            System.assert(false, 'Expected duplicate insert to fail');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Duplicate record'), 'Expected duplicate error');
        }

        // === Step 3: Insert a different record to use for update scenario ===
        Secondary_Sales__c sale2 = new Secondary_Sales__c(
            Month__c = '2',
            Year__c = '2025',
            Customer__c = acc.Id
        );
        insert sale2;

        // === Step 4: Update sale2 to match sale1 (should fail) ===
        sale2.Month__c = '1';
        try {
            update sale2;
            System.assert(false, 'Expected duplicate update to fail');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Duplicate record'), 'Expected duplicate error on update');
        }

        // === Step 5: Update sale1 without changing key fields (should work) ===
        sale1.Month__c = '1'; // same value
        update sale1; // Should not throw error due to skip condition in trigger
    }
}