public class customPathStatusCtrl {
 
      @AuraEnabled
      public static Lead__c stageNamePath(String recId){
          Lead__c stageList = [SELECT Id, Name, Lead_Status__C FROM Lead__C WHERE Id=:recId];
          system.debug('stageList ' + stageList);
          RETURN stageList;
      }
 
}