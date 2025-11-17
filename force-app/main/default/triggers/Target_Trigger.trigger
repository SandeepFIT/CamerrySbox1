trigger Target_Trigger on Target__c (After insert, After update, before insert) {
    if(trigger.isBefore){  
        list<string> perList=new list<string> ();
        for(Target__c trg:trigger.new){
           perList.add(trg.Period__c+'+'+trg.Executive__c); 
        }
        list<string>exeList= new list<string>();
        for(target__c ttr:[select id, stringid__c from target__c where stringid__c IN:perList]){
            exeList.add(ttr.stringid__c);
        }
        for(Target__c trg:trigger.new){
            if(exeList.contains(trg.Period__c+'+'+trg.Executive__c)){
                trg.addError('Target Already Exist');
            }
        }
    }    

}