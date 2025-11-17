public class TotalKmTravelledCalculator {
    public static void StartMethod(){
        Date Currdate = Date.newInstance(System.today().year(), System.today().month(), System.today().day());
        
        list<Daily_Log__c> daillst = [SELECT Id, OwnerId FROM Daily_Log__c WHERE CreatedDate = TODAY];
        
        for (Daily_Log__c log : daillst){
            TotalKmTravelledCalculator.calculateDistance(Currdate,log.OwnerId,log.Id);
        }
        
    }
    @ future (callout = true )
    public static void calculateDistance(Date logDate, String OwnerIds, string logid){
        //date logDate=Date.newInstance(2024, 02, 15); 
        //string OwnerIds='0055j00000BM6sJAAT';
        list<Daily_Log__c> dlog = [select id ,LogDate__c,Clock_In_Location__Longitude__s, Clock_In_Location__Latitude__s,Clock_Out_Location__Longitude__s, Clock_Out_Location__Latitude__s from Daily_Log__c where LogDate__c =: logDate and ownerId=:OwnerIds];
        List<Visit__c> vlist = [ SELECT Id,Account1__c, Distance_Travelled__c,Clockin_Longitude__c,Account_Name__c, ClockIn_Latitude__c,Actual_start_Time__c, Actual_End_Time__c FROM Visit__c where OwnerId=: OwnerIds and Visit_Date__c =:  logDate and ClockIn_Latitude__c!=null order by Actual_start_Time__c  asc]; //Actual_End_Time__c
        system.debug(vlist);
        
        integer len= vlist.size(); 
        decimal d = 0;
        
        if(len>0){
            system.debug('p '+dlog[0].Clock_In_Location__Latitude__s+','+dlog[0].Clock_In_Location__Longitude__s);
            system.debug('p '+vlist[0].ClockIn_Latitude__c+','+vlist[0].Clockin_Longitude__c);
            if(dlog.size()>0 && dlog[0].Clock_In_Location__Longitude__s!=null){
                Http http = new Http();
                HttpRequest req = new HttpRequest(); 
                req.setEndpoint('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+vlist[0].ClockIn_Latitude__c+','+vlist[0].Clockin_Longitude__c+'&origins='+dlog[0].Clock_In_Location__Latitude__s+','+dlog[0].Clock_In_Location__Longitude__s+'&key=AIzaSyDg3U48ZEeAo5-o5ed_bN7DiKqaoSA-Gb4');
                req.setMethod('GET');
                HttpResponse res = http.send(req);
                Map<String,object> resultMap = (Map<String,object>)json.deserializeUntyped(res.getBody());
                system.debug( resultMap.get('rows') );
                
                if( resultMap != null && resultMap.get('rows') != null){
                    try{
                        system.debug( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                        
                        d = d+    (decimal) ( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                    }catch(exception e){}
                }
                
            } 
        }  
        else{
            if(dlog.size()>0 && dlog[0].Clock_In_Location__Longitude__s!=null &&  dlog[0].Clock_Out_Location__Longitude__s!=null){                
                Http http = new Http();
                HttpRequest req = new HttpRequest(); 
                req.setEndpoint('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+dlog[0].Clock_Out_Location__Latitude__s+','+dlog[0].Clock_Out_Location__Longitude__s+'&origins='+dlog[0].Clock_In_Location__Latitude__s+','+dlog[0].Clock_In_Location__Longitude__s+'&key=AIzaSyDg3U48ZEeAo5-o5ed_bN7DiKqaoSA-Gb4');
                req.setMethod('GET');
                HttpResponse res = http.send(req);
                Map<String,object> resultMap = (Map<String,object>)json.deserializeUntyped(res.getBody());
                system.debug( resultMap.get('rows') );
                
                if( resultMap != null && resultMap.get('rows') != null){
                    try{
                        system.debug( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                        
                        d = d+    (decimal) ( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                    }catch(exception e){}
                }
            }  
        }
        system.debug('length>>'+len);
        if(len>1){
            integer i; 
            for( i=1; i<len; i++){
                system.debug(i+' '+vlist[i-1].ClockIn_Latitude__c+','+vlist[i-1].Clockin_Longitude__c);
                system.debug(i+' '+vlist[i].ClockIn_Latitude__c+','+vlist[i].Clockin_Longitude__c);
                
                Http http = new Http();
                HttpRequest req = new HttpRequest(); 
                req.setEndpoint('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+vlist[i].ClockIn_Latitude__c+','+vlist[i].Clockin_Longitude__c+'&origins='+vlist[i-1].ClockIn_Latitude__c+','+vlist[i-1].Clockin_Longitude__c+'&key=AIzaSyDg3U48ZEeAo5-o5ed_bN7DiKqaoSA-Gb4');
                req.setMethod('GET');
                HttpResponse res = http.send(req);
                Map<String,object> resultMap = (Map<String,object>)json.deserializeUntyped(res.getBody());
                system.debug( resultMap.get('rows') );
                
                if( resultMap != null && resultMap.get('rows') != null){
                    try{
                        system.debug( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                        
                        d = d+    (decimal) ( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                    }catch(exception e){}
                }
            }
        }    
        if(len>0){
            if(dlog.size()>0 && dlog[0].Clock_Out_Location__Longitude__s!=null){
                integer p= len-1;
                system.debug('p '+vlist[p].ClockIn_Latitude__c+','+vlist[p].Clockin_Longitude__c);
                system.debug('p '+dlog[0].Clock_Out_Location__Latitude__s+','+dlog[0].Clock_Out_Location__Longitude__s);

                Http http = new Http();
                HttpRequest req = new HttpRequest(); 
                req.setEndpoint('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+dlog[0].Clock_Out_Location__Latitude__s+','+dlog[0].Clock_Out_Location__Longitude__s+'&origins='+vlist[p].ClockIn_Latitude__c+','+vlist[p].Clockin_Longitude__c+'&key=AIzaSyDg3U48ZEeAo5-o5ed_bN7DiKqaoSA-Gb4');
                req.setMethod('GET');
                HttpResponse res = http.send(req);
                Map<String,object> resultMap = (Map<String,object>)json.deserializeUntyped(res.getBody());
                system.debug( resultMap.get('rows') );
                
                if( resultMap != null && resultMap.get('rows') != null){
                    try{
                        system.debug( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                        
                        d = d +    (decimal) ( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                    }catch(exception e){}
                }
            } 
        }  
        
        decimal distance = d/1000; 
        system.debug('Total Distance Travelled >>'+ distance);
        Daily_Log__c lg = new Daily_Log__c();
        lg.Id=logid;
        lg.KMs_Travelled__c=distance;
        update lg;
    }

    public static decimal calculateDistance1(Date logDate, String OwnerIds){
        //date logDate=Date.newInstance(2024, 02, 15); 
        //string OwnerIds='0055j00000BM6sJAAT';
        list<Daily_Log__c> dlog = [select id ,LogDate__c,Clock_In_Location__Longitude__s, Clock_In_Location__Latitude__s,Clock_Out_Location__Longitude__s, Clock_Out_Location__Latitude__s from Daily_Log__c where LogDate__c =: logDate and ownerId=:OwnerIds];
        List<Visit__c> vlist = [ SELECT Id,Account1__c, Distance_Travelled__c,Clockin_Longitude__c,Account_Name__c, ClockIn_Latitude__c,Actual_start_Time__c, Actual_End_Time__c FROM Visit__c where OwnerId=: OwnerIds and Visit_Date__c =:  logDate and ClockIn_Latitude__c!=null order by Actual_start_Time__c  asc]; //Actual_End_Time__c
        system.debug(vlist);
        
        integer len= vlist.size(); 
        decimal d = 0;
        
        if(len>0){
            system.debug('p '+dlog[0].Clock_In_Location__Latitude__s+','+dlog[0].Clock_In_Location__Longitude__s);
            system.debug('p '+vlist[0].ClockIn_Latitude__c+','+vlist[0].Clockin_Longitude__c);
            if(dlog.size()>0 && dlog[0].Clock_In_Location__Longitude__s!=null){
                Http http = new Http();
                HttpRequest req = new HttpRequest(); 
                req.setEndpoint('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+vlist[0].ClockIn_Latitude__c+','+vlist[0].Clockin_Longitude__c+'&origins='+dlog[0].Clock_In_Location__Latitude__s+','+dlog[0].Clock_In_Location__Longitude__s+'&key=AIzaSyDg3U48ZEeAo5-o5ed_bN7DiKqaoSA-Gb4');
                req.setMethod('GET');
                HttpResponse res = http.send(req);
                Map<String,object> resultMap = (Map<String,object>)json.deserializeUntyped(res.getBody());
                system.debug( resultMap.get('rows') );
                
                if( resultMap != null && resultMap.get('rows') != null){
                    try{
                        system.debug( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                        
                        d = d+    (decimal) ( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                    }catch(exception e){}
                }
                
            } 
        }  
        else{
            if(dlog.size()>0 && dlog[0].Clock_In_Location__Longitude__s!=null &&  dlog[0].Clock_Out_Location__Longitude__s!=null){                
                Http http = new Http();
                HttpRequest req = new HttpRequest(); 
                req.setEndpoint('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+dlog[0].Clock_Out_Location__Latitude__s+','+dlog[0].Clock_Out_Location__Longitude__s+'&origins='+dlog[0].Clock_In_Location__Latitude__s+','+dlog[0].Clock_In_Location__Longitude__s+'&key=AIzaSyDg3U48ZEeAo5-o5ed_bN7DiKqaoSA-Gb4');
                req.setMethod('GET');
                HttpResponse res = http.send(req);
                Map<String,object> resultMap = (Map<String,object>)json.deserializeUntyped(res.getBody());
                system.debug( resultMap.get('rows') );
                
                if( resultMap != null && resultMap.get('rows') != null){
                    try{
                        system.debug( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                        
                        d = d+    (decimal) ( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                    }catch(exception e){}
                }
            }  
        }
        system.debug('length>>'+len);
        if(len>1){
            integer i; 
            for( i=1; i<len; i++){
                system.debug(i+' '+vlist[i-1].ClockIn_Latitude__c+','+vlist[i-1].Clockin_Longitude__c);
                system.debug(i+' '+vlist[i].ClockIn_Latitude__c+','+vlist[i].Clockin_Longitude__c);
                
                Http http = new Http();
                HttpRequest req = new HttpRequest(); 
                req.setEndpoint('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+vlist[i].ClockIn_Latitude__c+','+vlist[i].Clockin_Longitude__c+'&origins='+vlist[i-1].ClockIn_Latitude__c+','+vlist[i-1].Clockin_Longitude__c+'&key=AIzaSyDg3U48ZEeAo5-o5ed_bN7DiKqaoSA-Gb4');
                req.setMethod('GET');
                HttpResponse res = http.send(req);
                Map<String,object> resultMap = (Map<String,object>)json.deserializeUntyped(res.getBody());
                system.debug( resultMap.get('rows') );
                
                if( resultMap != null && resultMap.get('rows') != null){
                    try{
                        system.debug( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                        
                        d = d+    (decimal) ( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                    }catch(exception e){}
                }
            }
        }    
        if(len>0){
            if(dlog.size()>0 && dlog[0].Clock_Out_Location__Longitude__s!=null){
                integer p= len-1;
                system.debug('p '+vlist[p].ClockIn_Latitude__c+','+vlist[p].Clockin_Longitude__c);
                system.debug('p '+dlog[0].Clock_Out_Location__Latitude__s+','+dlog[0].Clock_Out_Location__Longitude__s);

                Http http = new Http();
                HttpRequest req = new HttpRequest(); 
                req.setEndpoint('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+dlog[0].Clock_Out_Location__Latitude__s+','+dlog[0].Clock_Out_Location__Longitude__s+'&origins='+vlist[p].ClockIn_Latitude__c+','+vlist[p].Clockin_Longitude__c+'&key=AIzaSyDg3U48ZEeAo5-o5ed_bN7DiKqaoSA-Gb4');
                req.setMethod('GET');
                HttpResponse res = http.send(req);
                Map<String,object> resultMap = (Map<String,object>)json.deserializeUntyped(res.getBody());
                system.debug( resultMap.get('rows') );
                
                if( resultMap != null && resultMap.get('rows') != null){
                    try{
                        system.debug( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                        
                        d = d +    (decimal) ( ( (Map<String,object>)( (  (Map<String,object>)( (( List<Object>)( ( (Map<String,object>)( (( List<Object>)resultMap.get('rows'))[0] ) ).get('elements') ))[0] ) ).get('distance') ) ).get('value')   );
                    }catch(exception e){}
                }
            } 
        }  
        
        decimal distance = d/1000; 
        system.debug('Total Distance Travelled >>'+ distance);
        return distance;
    }
}