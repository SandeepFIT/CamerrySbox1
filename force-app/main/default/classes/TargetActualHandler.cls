public class TargetActualHandler {
    
    /* To Calculate Actuals every hour for each targets for the current period
	Created on:02/01/2023 by Mayuri*/
    
    public static void calculate(){
        //Current Period target Items we are fetching
        Period__c per = [select id, Start_Date__c, End_Date__c  from Period__c where Start_Date__c <= TODAY and End_Date__c>= TODAY];
        system.debug('per================'+per);
        List<Target_Item__c> items = [SELECT Id,ownerId,Name,Target__c,Target_Value__c,Actual_Value__c,Target_Logic__c,SOQL_Query__c,Owner_Name__c,
                                      Target__r.Account__c, Target__r.Executive__c,Parent__c,Account__c from Target_Item__c WHERE
                                      Target__r.Period__c =: per.id  ];        
        
        system.debug('Period__c  '+per+' Target_Item__c '+items);
        Set<String> queries = new Set<String>();
        Map<Id,Target_Item__c> itmMapToUpdate = new Map<Id,Target_Item__c>();
        Map<Id,Target_Item__c> itmMapToUpdate1 = new Map<Id,Target_Item__c>();
        
        //SOQL Query ---> (TagetItem Id , TargetItem Rec)
        Map<String,Map<Id,Target_Item__c>> tiMap = new Map<String,Map<Id,Target_Item__c>>();
        for(Target_Item__c ti: items){
            if(ti.SOQL_Query__c != null){
                Map<Id,Target_Item__c> itmMap = tiMap.get(ti.SOQL_Query__c);
                if(itmMap == null){
                    itmMap = new Map<Id,Target_Item__c>();
                }
                itmMap.put(ti.Id,ti);
                tiMap.put(ti.SOQL_Query__c, itmMap);
            }
        }
        system.debug('25 tiMap.keySet()  '+tiMap.keySet());  
        system.debug('26 tiMap.values.size  '+tiMap.values().size());
        
        //Updating Self Actual
        for(String query : tiMap.keySet()){
            system.debug('29 String query  '+query);  
            Map<Id,Target_Item__c> itmMap = tiMap.get(query);
            system.debug('31 itmMap size '+itmMap.size());
            system.debug('32 itmMap  '+itmMap);
            Date dt1 = per.Start_Date__c;
            Date dt2 = per.End_Date__c;
            
            system.debug('3dt1============='+dt1);
            system.debug('dt2 =============='+dt2);
            AggregateResult[] resList = Database.query(query); 
            system.debug('TargetITems list -->'+itmMap.values());
            system.debug('TargetITems Size() -->'+itmMap.values().size());
            system.debug('36 resList  '+resList);  
            for(Target_Item__c ti : itmMap.values()){
                for(AggregateResult res: resList){
                    
                    
                    if( res.get('stid') != null && (ti.Target__r.Executive__c == res.get('stid') || ti.Account__c == res.get('stid')) )
                    {
                        system.debug('true==============>'+ti.OwnerId +'==='+ti.Owner_Name__c);
                        system.debug('val----'+(Decimal)res.get('expr0'));
                        ti.Actual_Value__c = (Decimal)res.get('expr0');
                        itmMapToUpdate.put(ti.Id,ti);
                    }
                }
            }
        }
        update itmMapToUpdate.values();
        
        //update actual for Teams Actual      
        //AggregateResult[] resList1 = [select Profile_sort_Number__c, Parent__c prId, SUM(Target_Value__c),SUM(Total_Actual__c) from Target_Item__c where Parent__c != null and Target__r.Period__c =: per.id group by Profile_sort_Number__c,Parent__c ORDER BY Profile_sort_Number__c Asc];
        //this change is due to the if this sorting is not there means 
        //first get the aso user records and it will create the actual and team's acutal for his manager
        //if asm is creating for him it will add self acutal and team's atual for his manager for this below Profile_sort_Number__c used
        //So here we under One RSM -- ASO's Will be there
        //                         -- ASM's Will be there again under this ASM --ASO's will be there                       
        Decimal PrfNum = [select id, Profile_sort_Number__c from Target_Item__c order by Profile_sort_Number__c desc limit 1].Profile_sort_Number__c;
      
       
        
        //ASM as parent we will Update First
        for(integer i=0;i<=PrfNum;i++){
            AggregateResult[] resList1 = [select Parent__c prId, SUM(Target_Value__c),SUM(Total_Actual__c) from Target_Item__c
                                          where Parent__c != null and Target__r.Period__c =: per.id and Account__c = null And
                                          Profile_sort_Number__c =:i and Parent__r.Owner_Profile_Name__c = 'Area Sales Manager' 
                                          group by Parent__c]; 
          
            
            system.debug('==>'+i+'-----41 resList1  '+resList1);  
            if(resList1.size() > 0){
                for(AggregateResult res: resList1){
                    system.debug('44 tiUpd  '+(Decimal)res.get('expr1')); 
                    Target_Item__c tiUpd = new Target_Item__c();
                    tiUpd.Id = String.valueOf(res.get('prId'));
                    tiUpd.Team_s_Target__c = (Decimal)res.get('expr0');
                    tiUpd.Team_s_Actual__c = (Decimal)res.get('expr1');
                    system.debug('49 tiUpd  '+tiUpd);
                    itmMapToUpdate1.put(tiUpd.Id,tiUpd);
                }
            }
            system.debug('itmMapToUpdate1:'+itmMapToUpdate1);
            system.debug('------------------------------------');
            update itmMapToUpdate1.values();
        }
        
        //Execting the ASM as the Parent
        for(integer i=0;i<=PrfNum;i++){
            AggregateResult[] resList1 = [select Parent__c prId, SUM(Target_Value__c),SUM(Total_Actual__c) from Target_Item__c
                                          where Parent__c != null and Target__r.Period__c =: per.id and Account__c = null And
                                          Profile_sort_Number__c =:i and Parent__r.Owner_Profile_Name__c != 'Area Sales Manager'  
                                          group by Parent__c]; 

            system.debug('==>'+i+'-----41 resList1  '+resList1);  
            if(resList1.size() > 0){
                for(AggregateResult res: resList1){
                    system.debug('44 tiUpd  '+(Decimal)res.get('expr1')); 
                    Target_Item__c tiUpd = new Target_Item__c();
                    tiUpd.Id = String.valueOf(res.get('prId'));
                    tiUpd.Team_s_Target__c = (Decimal)res.get('expr0');
                    tiUpd.Team_s_Actual__c = (Decimal)res.get('expr1');
                    system.debug('49 tiUpd  '+tiUpd);
                    itmMapToUpdate1.put(tiUpd.Id,tiUpd);
                }
            }
            system.debug('itmMapToUpdate1:'+itmMapToUpdate1);
            system.debug('------------------------------------');
            update itmMapToUpdate1.values();
        }
        
    }
    
    
}