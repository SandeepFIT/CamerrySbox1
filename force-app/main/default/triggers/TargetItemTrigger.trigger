trigger TargetItemTrigger on Target_Item__c (before insert , after insert,after Update) {
	
    if(trigger.isBefore)
    {
        Datetime currentDatetime = System.now();
        Integer currentYear = currentDatetime.year();  
        integer cuMonth=System.today().month();
        if(cuMonth<4){
            currentYear=currentYear-1;
        }
        //Date startYear = Date.newInstance(currentYear, 4, 1);
        Date startYear = Date.newInstance(currentDatetime.year(), cuMonth, 1);      
        Date endYear = Date.newInstance(currentYear+1, 3, 31);
        list<Period__c>Periods = [select id, name from period__c where section__c='Monthly'  and Start_Date__c >= :startYear AND end_Date__c <= :endYear order by Createddate ];
        map<string, string> periodmap = new  map<string, string>();
        for(Period__c pr : Periods)
        {
            periodmap.put(pr.Name,pr.id);
        }
        
        
        
        
        for(Target_Item__c tr : trigger.new)
        {
            //if it is coming from data upload we are doing this changes
            if(tr.From_DataUpload__c == true)
            {
                if(periodmap.containskey(tr.Period_Id__c))
                {
                    tr.Period_Id__c = periodmap.get(tr.Period_Id__c);
                }
                if(tr.Account_Code__c != null)
                {
                    tr.Customer_Code__c = tr.Account_Code__c;
                }
                tr.OwnerId= tr.Account_Owner__c;  
        	}
        }
    }
    //it will work for all the Targets Executive and Distributor
    if(trigger.isAfter)
    {
        
        
        //Getting Total sales logic
        string targetloic =[select id,OwnerId from Target_Logic__c where Name=: label.TargetLogicName].id;
        system.debug('LiogicId'+targetloic);
        
        //Gettiong Period for Distribtutor Targetitems
        string periodId;
        for(Target_Item__c tr : trigger.new){
            if(tr.Period_Id__c != null)
            {
                periodId =  tr.Period_Id__c;
                break;
            }
        }
        system.debug('PeriodId'+periodId);
        
        
        
        //=======================================================Adding the Ids For Quering========================================================
        //target Item Ids only for the Distributor TargetItems
        Set<Id> ids = new Set<Id>();
        //For Executive targetItems but for the Total sales logic
        Set<Id> ExecutiveTargetItemids = new Set<Id>();
        //For Executive targetItems  for Freezer and Account Logic
        Set<Id> ExecutiveIdsNotDis = new Set<Id>();
        
            for(Target_Item__c ti:trigger.new){
                if(trigger.isInsert || (trigger.isUpdate && ti.Target_Value__c != trigger.oldMap.get(ti.Id).Target_Value__c ))
                {   
                    //it is For the Only Distributor TargetItem
                    if(ti.Target_Logic__c != null && ti.Account__c != null){
                        ids.add(ti.Id);
                        system.debug('39lineTrigger-Distributor');
                    }
                    //It id for Executive but only for Total Sales Logic
                    if(ti.Target_Logic__c != null && ti.Account__c == null && ti.Target_Logic__c ==targetloic &&  TargetItemHelperApex.TargetUpdationLevel==0){
                        ExecutiveTargetItemids.add(ti.Id);
                        system.debug('43lineTrigger-ExecuvieTotalsales');
                    }
                    //It is for Executive but for Other logics
                    if(ti.Target_Logic__c != null && ti.Account__c == null && ti.Target_Logic__c !=targetloic)
                    {
                        ExecutiveIdsNotDis.add(ti.Id);
                        system.debug('44lineTrigger-Execuvie');
                    }
                    
                } 
                
            }
        
        //============================================================Main Content===================================================================
        
        //Distributor TargetItems(Creating Level 1 Exectuive "Target" and " Parent Target Item")
        
        if(ids.size() > 0){
            List<Target_Item__c> tilist = new List<Target_Item__c>();
            system.debug('DistributorID'+ids);
            //getting Inserted the Distributor target items
            tilist = [SELECT Id,Name,Target_Logic__r.Product_Category__c,Target_Value__c,Actual_Value__c,Target_Logic__c,
                                           Target_Logic__r.SOQL_Query__c,Target__r.Executive__c,Target__r.Account__c,Target__r.Period__c,OwnerId,
                                           Target__r.Period__r.Start_Date__c,Target__r.Period__r.End_Date__c,Target_Logic__r.Object__c,
                                           Account__c from Target_Item__c where Id IN:ids and Account__c != null];
          
            // We are getting the sum of total of Distributor targetItems added 
            // Used for Parent Targetitem target value
            List<AggregateResult> distributortargetItemsTotal = [
                SELECT OwnerId, SUM(Target_Value__c) totalTargetValue
                FROM Target_Item__c
                WHERE Target_Logic__c = :targetloic and Period_Id__c =:periodId and Account__c != null
                GROUP BY OwnerId
            ];
            // Creating a map with the total target amount and User
            Map<String, Decimal> targetsItemMap = new Map<String, Decimal>();
            for (AggregateResult ar : distributortargetItemsTotal) {
                String ownerId = (String) ar.get('OwnerId');
                Decimal totalTargetValue = (Decimal) ar.get('totalTargetValue');
                targetsItemMap.put(ownerId, totalTargetValue);
            }
            system.debug('TargetItemMap => ' + targetsItemMap);
            
            //============================Creating the Targets and Getting Exsting Targets=============================================
            
            //Getting Old the targets
            Map<String,Target__c> targetsMap = new Map<String,Target__c>();
            for(Target__c tr:[select Id,Name,Executive__c,Period__c from Target__c where  Period__c =:periodId ]){
                targetsMap.put(tr.Executive__c, tr);
            }
            Map<String,Target__c> newTargetlistMap = new Map<String,Target__c>();
            for(Target_Item__c ti:tilist){
                if(!targetsMap.containsKey(ti.OwnerId) && !newTargetlistMap.containsKey(ti.OwnerId))
                {
                    Target__c trec = new Target__c();
                    trec.Executive__c = ti.OwnerId;
                    trec.Period__c = periodId;
                    newTargetlistMap.put(ti.OwnerId,trec);
                } 
            }
            insert newTargetlistMap.values();
 
            //now we are getting all the targets
            targetsMap.clear();
            for(Target__c tr:[select Id,Name,Executive__c,Period__c from Target__c where  Period__c =:periodId ]){
                targetsMap.put(tr.Executive__c, tr);
            }

            
            //=================================For Creating Parent Executive Target Items =======================================================
            //to get exsiting parent TargetItems executive
            Map<String, string> targetsItemOldMap = new Map<String, string>();
            List<Target_Item__c> items = [  select Id,Target__c,OwnerId from Target_Item__c 
                                         where Target_Logic__c =:targetloic and Period_Id__c =:periodId and Account__c = null];
            if(items.size() >0)
            {
                for (Target_Item__c troldItm : items) {
                    targetsItemOldMap.put(troldItm.OwnerId, troldItm.id);
                }
            }

            //Here we are creating the parent Executive Target items for the distributor Target items
            //list< Target_Item__c> NewTargetItemstoCreateAndUpdate = new list< Target_Item__c>();
            Map<String,Target_Item__c> NewTargetItemstoCreateAndUpdate = new Map<String,Target_Item__c>();
            //for both updation and inserting of parent TargetItems
            for(Target_Item__c ti:tilist){
                if(!NewTargetItemstoCreateAndUpdate.containsKey(ti.OwnerId) && targetsItemMap.containsKey(ti.OwnerId) )
                {
                    System.debug('OLDTargetId===========>'+targetsItemOldMap.get(ti.OwnerId));
                    Target_Item__c item1 = new Target_Item__c();
                    if(targetsItemOldMap.containsKey(ti.OwnerId))
                    {
                        item1.Id = targetsItemOldMap.get(ti.OwnerId);
                    }
                    item1.SOQL_Query__c = 'SELECT Store__r.OwnerId stid,SUM(Grand_Total__c) FROM Invoice__c WHERE DAY_ONLY(CreatedDate)>=:dt1 and DAY_ONLY(CreatedDate)<=:dt2 GROUP BY Store__r.OwnerId';
                    item1.Target_Logic__c = targetloic;
                    item1.Period_Id__c=periodId;
                    item1.Target__c=targetsMap.get(ti.OwnerId).id;
                    item1.Target_Value__c = targetsItemMap.get(ti.OwnerId);
                    item1.OwnerId=ti.OwnerId;
                    NewTargetItemstoCreateAndUpdate.put(ti.OwnerId, item1);
                }
            }
            
            
            
            system.debug('----Level 1 For Distributor Target TargetItem Created----->'); 
            upsert NewTargetItemstoCreateAndUpdate.Values();
    
        }
        
        //Updating Distributor Targets with Executive TargetItems
        if(ExecutiveTargetItemids.size() > 0){
            List<Target_Item__c> tilistexecutive = new List<Target_Item__c>();
            system.debug('ExecutiveID'+ExecutiveTargetItemids);
            //getting the target items Which we Created Recently
            tilistexecutive = [SELECT Id,Name,Target_Logic__r.Product_Category__c,Target_Value__c,Actual_Value__c,Target_Logic__c,
                               Target_Logic__r.SOQL_Query__c,Target__r.Executive__c,Target__r.Account__c,Target__r.Period__c,
                               Target__r.Period__r.Start_Date__c,Target__r.Period__r.End_Date__c,Target_Logic__r.Object__c, OwnerId,
                               Account__c from Target_Item__c where Id IN:ExecutiveTargetItemids and Account__c= null and Target_Logic__c =: targetloic];
    		
    		System.debug('166-tilistexecutive===>'+tilistexecutive);
            //Here we Creating map with  Parent TargetItems 
            Map<String, string> targetsItemExecutiveLavel1 = new Map<String, string>();
            for (Target_Item__c trgetItmOld : tilistexecutive) {
                targetsItemExecutiveLavel1.put(trgetItmOld.OwnerId, trgetItmOld.id);
            }    
            
            //getting all the UserId for Manger
            Set<Id> ownerIds = new Set<Id>();
            for (Target_Item__c item : tilistexecutive) {
                ownerIds.add(item.OwnerId);
            }
            
            //==================================================Updating the Old Child Records with New Parent================================
            //Quering Child Records
            list<Target_Item__c> SubTargetITems = new list<Target_Item__c>();   
            //Here we are getting Distributor TargetItems
            SubTargetITems = [SELECT Id,Name,Target_Logic__r.Product_Category__c,Target_Value__c,Actual_Value__c,Target_Logic__c,
                              Target_Logic__r.SOQL_Query__c,Target__r.Executive__c,Target__r.Account__c,Target__r.Period__c,OwnerId,
                              Target__c,Parent__c,Target__r.Period__r.Start_Date__c,Target__r.Period__r.End_Date__c,Target_Logic__r.Object__c,
                              Account__c from Target_Item__c where OwnerId IN:ownerIds and Account__c != null and Target_Logic__c =: targetloic
                              and Period_Id__c =: periodId];
            
            
            //Getting Old the targets
            Map<String,Target__c> targetsMap = new Map<String,Target__c>();
            for(Target__c tr:[select Id,Name,Executive__c,Period__c from Target__c where  Period__c =:periodId ]){
                targetsMap.put(tr.Executive__c, tr);
            }
            
			//Here we are updating the Parent of the Child Reocords
            for(Target_Item__c tr : SubTargetITems)
            {
                tr.Parent__c=targetsItemExecutiveLavel1.get(tr.OwnerId);
                tr.Target__c= targetsMap.get(tr.OwnerId).id;
                tr.SOQL_Query__c='SELECT Store__c stid,SUM(Grand_Total__c) FROM Invoice__c WHERE DAY_ONLY(CreatedDate)>=:dt1 and DAY_ONLY(CreatedDate)<=:dt2 GROUP BY Store__c';
            } 
            
            TargetItemHelperApex.TargetUpdationLevel = 1;
         
            upsert SubTargetITems;
           
            
            
        }
   
       //Here for Freezer and Account Logic we are 
        if(ExecutiveIdsNotDis.size() > 0){
            system.debug('ID'+ids);
            //getting the target items
            List<Target_Item__c> TargetListforAddingSOQLQuery = [SELECT Id,Name,Target_Logic__r.Product_Category__c,Target_Value__c,Actual_Value__c,Target_Logic__c,
                                           Target_Logic__r.SOQL_Query__c,Target__r.Executive__c,Target__r.Account__c,Target__r.Period__c,
                                           Target__r.Period__r.Start_Date__c,Target__r.Period__r.End_Date__c,Target_Logic__r.Object__c,
                                           Account__c from Target_Item__c where Id IN:ExecutiveIdsNotDis];
            
            for(Target_Item__c ti:TargetListforAddingSOQLQuery){
                
                String query = ti.Target_Logic__r.SOQL_Query__c;
                system.debug('Query-35'+query);
                if(!query.contains('WHERE')){
                    query += ' WHERE ';
                }
                else{
                    query += ' AND ';
                }
                
                Date dt1 = ti.Target__r.Period__r.Start_Date__c;
                Date dt2 = ti.Target__r.Period__r.End_Date__c ;
                
                String groupby = '';
                String catId = '';
                String replaceStr = '';
                if(ti.Target__r.Executive__c != null){
                    if(ti.Target_Logic__r.Object__c == 'Invoice__c' || ti.Target_Logic__r.Object__c == 'Invoice_item__c'){
                        query += 'DAY_ONLY(CreatedDate)>=:dt1 and DAY_ONLY(CreatedDate)<=:dt2';//Created Date or Invoice Date ?
                        if(ti.Target_Logic__r.Object__c == 'Invoice__c')
                        {
                            groupby = 'Store__r.OwnerId';
                        }
                        if(ti.Target_Logic__r.Object__c == 'Invoice_item__c')
                        {
                             groupby = 'OwnerId';
                        }
                        
                        if(ti.Target_Logic__r.Product_Category__c!=null){
                            catId='Product__r.Product_Category1__c';  //here Product group
                        }
                    }
                    if(ti.Target_Logic__r.Object__c == 'Account'){
                        query += 'DAY_ONLY(CreatedDate)>=:dt1 and DAY_ONLY(CreatedDate)<=:dt2';
                        groupby = 'OwnerId';
                    }
                    replaceStr = 'SELECT ' + groupby + ' stid,';
                    if(ti.Target_Logic__r.Product_Category__c!=null){
                        replaceStr = 'SELECT ' + groupby + ' stid,'+catId+' catid,';  
                    }
                    
                }
                if(ti.Target__r.Account__c != null || ti.Account__c != null){
                    if(ti.Target_Logic__r.Object__c == 'Invoice__c' || ti.Target_Logic__r.Object__c == 'Invoice_item__c'){
                        
                        groupby = 'Store__c';
                    }
                    if(ti.Target_Logic__r.Object__c == 'Visit__c'){
                        query += 'Planned_Start_Time__c>=:dt1 and Planned_Start_Time__c<=:dt2';
                        groupby = 'Account1__c';
                    }
                    replaceStr = 'SELECT ' + groupby + ' stid,';
                    
                }
                query += ' GROUP BY ' + groupby;
                if(ti.Target_Logic__r.Product_Category__c!=null){
                    query += ','+catId;
                }
                query = query.replace('SELECT ', replaceStr );
                system.debug(query);
                ti.SOQL_Query__c = query;
                
                
                
            }

            system.debug(HandleRecursion.stopTargetItemRec);
            if(HandleRecursion.stopTargetItemRec == false){
                HandleRecursion.stopTargetItemRec = true;
                if(TargetListforAddingSOQLQuery.size()>0)
                {
                    update TargetListforAddingSOQLQuery;   
                }
                system.debug('Entered+1');
              
            } 
            
           
        }
    }
        
}