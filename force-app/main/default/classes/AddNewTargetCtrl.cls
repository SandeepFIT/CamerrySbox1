public class AddNewTargetCtrl {
    public class databox{
        @AuraEnabled
        public list<Target_logic__c>LogicList;
        @AuraEnabled
        public list<Target_Item__c>TItemList;
    }
    @AuraEnabled
    public static databox getLogics(string period) {
        databox db=new databox();
        set<id>LogicIds= new set<id>();   
        string targetloic =[select id from Target_Logic__c where Name=: label.TargetLogicName].id;
        
        list<Target_Item__c>ItemList= [SELECT Id,Name,Target_Logic__c,Logic_Name__c,Target_Logic_Name__c,Target_Value__c,Target__r.Executive__c,Target__r.Period__c,(select id from Target_Items__r) from Target_Item__c where Target__r.Period__c=:period and Target_Logic__c !=: targetloic and Target__r.Executive__c=:userinfo.getuserId()];
        list<Target_Item__c>ItemfilList= new list<Target_Item__c>();
        if(ItemList.size()>0){
            for(Target_Item__c l:ItemList){
                if(l.Target_Items__r.size()==0){
                    ItemfilList.add(l);
                }
                LogicIds.add(l.Target_Logic__c);
                
            }
            db.TItemList=ItemfilList;  
        }
        
        list<Target_Logic__c>logicList=[SELECT Id, Name, Target_Type__c, Object__c, Field__c, SOQL_Query__c, Formula__c, Product__c, Product_Category__c, Account_Type__c FROM Target_Logic__c where isActive__c=true  and id NOT IN:LogicIds and id !=: targetloic ];
        if(logicList.size()>0){
            db.LogicList=logicList;
        }
        return db; 
    }
    @AuraEnabled
    public static User getCurrentUser() {
        return [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserId()];
    }
    
    @AuraEnabled
    public static List<period__c> getPeriods(){
        Datetime currentDatetime = System.now();
        Integer currentYear = currentDatetime.year();  
        integer cuMonth=System.today().month();
        Date startYear = Date.newInstance(currentYear, cuMonth, 1);        
        
        if(cuMonth<4){
            currentYear=currentYear-1;
        }
        Date endYear = Date.newInstance(currentYear + 1, 3, 31);
        
        
        List<period__c> periods = [select id, name from period__c where section__c='Monthly'  and Start_Date__c >= :startYear AND end_Date__c <= :endYear  order by Createddate ];
        //and  Id NOT IN (SELECT period__c FROM Target__c)
        // desc limit 12
        return periods;
    }
    
    @AuraEnabled
    public static List<period__c> getExisPeriod(){
        Datetime currentDatetime = System.now();
        Integer currentYear = currentDatetime.year();  
        integer cuMonth=System.today().month();
        if(cuMonth<4){
            currentYear=currentYear-1;
        }
        Date startYear = Date.newInstance(currentYear, 4, 1);        
        Date endYear = Date.newInstance(currentYear + 1, 3, 31);
        
        List<period__c> periods = [select id, name from period__c where section__c='Monthly'  and Start_Date__c >= :startYear AND end_Date__c <= :endYear and
                                   Id IN (SELECT period__c FROM Target__c) order by Createddate ];
        
        // desc limit 12
        return periods;
    }
    
    @AuraEnabled
    public static databox getTargetItems(string period){
        databox db=new databox();
        set<id>LogicIds= new set<id>(); 
        list<Target_Item__c>ItemList= [SELECT Id,Name,Target_Logic__c,Logic_Name__c,Target_Logic__r.Name,Target_Value__c,Target__r.Executive__c,Target__r.Period__c from Target_Item__c where Target__r.Period__c=:period and Target__r.Executive__c=:userinfo.getuserId()];
        if(ItemList.size()>0){
            for(Target_Item__c l:ItemList){
                LogicIds.add(l.Target_Logic__c);
            }
            db.TItemList=ItemList;  
        }
        
        list<Target_Logic__c>logicList=[SELECT Id, Name FROM Target_Logic__c where isActive__c=true  and id NOT IN:LogicIds];
        if(logicList.size()>0){
            db.LogicList=logicList;
        }
        return db;   
    }
    
    
    @AuraEnabled
    public static void saveRecords(List<Target_Item__c> newRecords,string period) {
        system.debug('newRecords '+newRecords);
        system.debug('period '+period);
        id usr= userinfo.getuserId();
        if(newRecords.size()>0){
            list<target__c> tar=[select id,executive__c from target__c where period__c=:period and executive__c=:usr];
            system.debug('tar 64'+ tar);
            if(tar.size()==0){
                target__c tts= new target__c();
                tts.Executive__c=usr;
                tts.Period__c=period;
                insert tts;
                tar=[select id,executive__c from target__c where period__c=:period and executive__c=:usr];
                system.debug(tar);
            }
            for(Target_Item__c tt:newRecords ){
                if(tt.target__c== null){  
                    tt.target__c=tar[0].id;
                }
            }
            system.debug('118 newRecords '+newRecords);
            upsert newRecords;
        }
        
    }
}