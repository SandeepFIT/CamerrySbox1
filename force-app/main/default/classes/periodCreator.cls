public class periodCreator implements Schedulable  {
    /**
    it will run every april 1st and create all period for that FY **/
    
    
    public static void createPeriodRecords() {
        List<Period__c> periodRecords = new List<Period__c>();
        Map<integer,string> monthMap = new Map<integer,string>{1=>'January',2=>'February',3=>'March',4=>'April',5=>'May',6=>'June',7=>'July',8=>'August',9=>'September',10=>'October',11=>'November',12=>'December'};

            
        //Create monthly records
        Date currentDate = Date.today();
        Integer currentYear = currentDate.year();
        //Integer currentMonth = currentDate.month();

        for (Integer Mon = 1; Mon <= 12; Mon++) {
            Integer startMonth = (Mon - 1) + 4;   // 1-1 +4 == 4 
            Integer endMonth = startMonth + 2; // 6
            
            Date startDate = Date.newInstance(currentYear, startMonth, 1); // for ex: 2024 - 4 - 1
            Date endDate = startDate.addMonths(1).addDays(-1); // 2024-4-31
            
            Period__c MonPeriod = new Period__c(
                Name = monthMap.get(startDate.month())+'_'+startDate.year(),
                Section__c='Monthly',
                Start_Date__c = startDate,
                End_Date__c = endDate
            );
            
            system.debug('monthlyPeriod11 '+MonPeriod);
            periodRecords.add(MonPeriod);
        }
        
      /*  // Create quarterly records (starting from April)
        for (Integer quarter = 1; quarter <= 4; quarter++) {
            Integer startMonth = (quarter - 1) * 3 + 4; // April, July, October, January
            Integer endMonth = startMonth + 2;
            
            Date startDate = Date.newInstance(currentYear, startMonth, 1); // 2024-4-1
            Date endDate = Date.newInstance(currentYear, endMonth, Date.daysInMonth(currentYear, endMonth)); //2024-6-31
            integer yearVal=startDate.year();
            if(quarter==4){
                yearVal= yearVal-1;
            }            
            Period__c quarterlyPeriod = new Period__c(
                Name = 'Q' + quarter + ' ' + yearVal,
                Section__c='Quarterly',
                Start_Date__c = startDate,
                End_Date__c = endDate
            );
            system.debug('quarterlyPeriod '+quarterlyPeriod);
            
            periodRecords.add(quarterlyPeriod);
        }
        
        //Yearly
        Integer YrstartMonth=4;
        Date startDate = Date.newInstance(currentYear, YrstartMonth, 1);
        Date endDate = startDate.addMonths(12).addDays(-1);
        Period__c yrPeriod = new Period__c(
            Name = 'Y ' + startDate.year()+' - '+endDate.year() ,
            Section__c='Yearly',
            Start_Date__c = startDate,
            End_Date__c = endDate
        );
        system.debug('yrPeriod '+yrPeriod);
        periodRecords.add(yrPeriod);*/
        
        
        // Insert all period records
        insert periodRecords;
    }
    public void execute(SchedulableContext context) {
        periodCreator.createPeriodRecords();
    }
    public static void scheduleBatch() {
        String DateTimevalue = '0 30 7 1 4 ? *';
        System.schedule('Period Creator', DateTimevalue, new periodCreator());
    }
}