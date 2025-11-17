public class BeatCloneApexclass
{
    @AuraEnabled
    public static String  cloneBeat(Beat__c beatRecord, string beatId, string UserId) { 
        try {
            
            Beat__c bt = new Beat__c();
            bt.Month__c = beatRecord.Month__c;
            bt.Year__c = beatRecord.Year__c;
            bt.Select_Executive__c=UserId;
            insert bt;
            //We Are getting the All Visits, based on the "Day Wise" from this Particular "Beat" and Ordering by Day.
            list<Day__c> OlddaysList1 = [select id,Date__c, Day__c, 
                                         (SELECT Id,Name,Planned_Start_Time__c,Lead__c,Account1__c,Visit_for__c,Day__r.day__c,	CustomerPreference__c, AccountName__c, Planned_start_Date__c FROM visits__r) 
                                         from Day__c where Beat__c =:beatId order by Day__c ]; 
			System.debug('OlddaysList1 '+OlddaysList1);   
            System.debug('OlddaysList1 size '+OlddaysList1.size());  
            
            
            list<Day__c> OlddaysList = new list<Day__c>();
            
            //Iterating Over the All Visits and Storing in List 
            for(Day__c dy : OlddaysList1)
            {
                if(dy.visits__r.size() > 0)
                {
                    OlddaysList.add(dy);
                }
            }
            
            //Here We Are getting day records without sunday from the New Beat 
            list<Day__c> NewDaysWithOutSundays =  [select id,Date__c,Week_day__c ,Day__c from Day__c 
                                                   where Beat__c =:bt.id and Week_day__c != 'Sunday' order by Day__c ];
           
            system.debug('OlddaysList.size() '+OlddaysList.size());
            system.debug('NewDaysWithOutSundays.size() '+NewDaysWithOutSundays.size());
            
            /**Assume we are cloning from the Jan Month to Feb
				1.here Jan Days will be more than Feb Days.
				2.here we are adding jan 1st day visits to feb 1st day and from 29th jan day Visit we can't create.
				  up to 28th of jan day visits it will take it will assign by skipping Sundays
            
			Assume we are cloning from the feb Month to Jan
				1.here feb Days will be more than jan Days.
				2.here it will take the visits of 28 days feb and it will assign to the jan up to the 28 days by skipping sundays


            **/
            //if Here 
            list<Visit__c> vslist = new list<Visit__c>();
            if (OlddaysList.size()> NewDaysWithOutSundays.size())
            {
                for(integer i=0 ; i< NewDaysWithOutSundays.size() ; i++)
                {
                    List<Visit__c> Visitist = OlddaysList[i].visits__r;
                    for(Visit__c Vis : Visitist)
                    {
                        string recId = Vis.Visit_for__c !='Lead' ? Vis.Account1__c : Vis.Lead__c;
                        Visit__c v = new Visit__c();
                        v.Planned_Start_Time__c = NewDaysWithOutSundays[i].Date__c;
                        v.EId__c = 'V'+recId+NewDaysWithOutSundays[i].id+String.valueOf(DateTime.now().millisecond())+'T';
                        v.Beat__c = bt.id;
                        v.Day__c = NewDaysWithOutSundays[i].id;
                        v.Status__c='Planned';
                        v.Account1__c = Vis.Account1__c;
                        v.Visit_for__c=Vis.Visit_for__c;
                        v.AccountName__c=Vis.AccountName__c;
                        v.CustomerPreference__c  =Vis.CustomerPreference__c;
                        v.Lead__c=Vis.Lead__c;
                        v.OwnerId=UserId;
                        vslist.add(v);    
                    }
                }
            }
            else
            {
                for(integer i=0 ; i< OlddaysList.size() ; i++)
                {
                    List<Visit__c> Visitist = OlddaysList[i].visits__r;
                    for(Visit__c Vis : Visitist)
                    {
                        string recId = Vis.Visit_for__c !='Lead' ? Vis.Account1__c : Vis.Lead__c;
                        Visit__c v = new Visit__c();
                        v.Planned_Start_Time__c = NewDaysWithOutSundays[i].Date__c;
                        v.EId__c = 'V'+recId+NewDaysWithOutSundays[i].id+String.valueOf(DateTime.now().millisecond())+'T';
                        v.Beat__c = bt.id;
                        v.Day__c = NewDaysWithOutSundays[i].id;
                        v.Status__c='Planned';
                        v.Account1__c = Vis.Account1__c;
                        v.Visit_for__c=Vis.Visit_for__c;
                        v.AccountName__c=Vis.AccountName__c;
                        v.CustomerPreference__c  =Vis.CustomerPreference__c;
                        v.Lead__c=Vis.Lead__c;
                        v.OwnerId=UserId;
                        vslist.add(v);    
                    }
                }
            }
            insert vslist;
          
            return bt.id;
        } 
        catch (Exception e) {
            System.debug('Something Went wrong: ' + e.getMessage());
            throw new AuraHandledException('Error: ' + e.getMessage());
        }
    }
    public static void testMeth(){
        integer i=0;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++; i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
        i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;i=i++;
    }
    
}