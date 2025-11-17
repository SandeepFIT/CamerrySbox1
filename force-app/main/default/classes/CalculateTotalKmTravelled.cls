public class CalculateTotalKmTravelled {
    public static boolean is_classCalled = false;
    
    //From Trigger setting Km Travelled in Dailylog
    @future(callout=true)
    public static void StartMethod(String DlogId){ 
        Daily_Log__c Logrec = [Select Id, OwnerId, Day_started_time__c, Day_ended_time__c, Clock_In_Location__Latitude__s, Clock_In_Location__Longitude__s, Clock_Out_Location__Latitude__s, Clock_Out_Location__Longitude__s from Daily_Log__c where id =:DlogId];
        List<Visit__c> vlist = [ SELECT Id, Daily_log__c, ClockIn_Latitude__c, Clockin_Longitude__c, Actual_start_Time__c, Actual_End_Time__c FROM Visit__c where Daily_log__c =:DlogId AND ClockIn_Latitude__c!=null AND ClockIn_Latitude__c !=0 AND Clockin_Longitude__c != null AND Clockin_Longitude__c != 0 order by Actual_start_Time__c];
        
        String dest = '';
        String orig = '';
        string endday = '';
        integer var=1;
        integer intr = 8;
        integer recordcount=1;
        string ApiKey = label.DistanceMatrixApi_Key;
        
        orig = Logrec.Clock_In_Location__Latitude__s + ',' + Logrec.Clock_In_Location__Longitude__s ;
        
        if(Logrec.Clock_Out_Location__Latitude__s != 0 && Logrec.Clock_Out_Location__Longitude__s!= 0 && Logrec.Clock_Out_Location__Latitude__s != null && Logrec.Clock_Out_Location__Longitude__s!= null){
            endday = Logrec.Clock_Out_Location__Latitude__s + ',' + Logrec.Clock_Out_Location__Longitude__s ;
        }
        
        Map<String,Map<String,String>> dlMap = new Map<String,Map<String,String>>();
        List<Daily_Log__c> resList = new List<Daily_Log__c>();
        Map<String,Decimal> kmMap = new Map<String,Decimal>();
        
        List<Apex_Log__c> logList = new List<Apex_Log__c>();
        
        for(Visit__c vis:vlist){
            if(vis.ClockIn_Latitude__c != null && vis.Clockin_Longitude__c != null && vis.Clockin_Longitude__c != 0 && vis.ClockIn_Latitude__c !=0){
                Map<String,String> coordMap = new Map<String,String>();
                
                if(recordcount != vlist.size() && var != intr){
                    orig += '|' + vis.ClockIn_Latitude__c + ',' + vis.Clockin_Longitude__c;
                }
                else if(recordcount == vlist.size() && endday != ''){
                    orig += '|' + vis.ClockIn_Latitude__c + ',' + vis.Clockin_Longitude__c;
                }
                
                if(dest=='' || dest == null){
                   dest = vis.ClockIn_Latitude__c + ',' + vis.Clockin_Longitude__c;
                }
                else{
                    dest += '|' + vis.ClockIn_Latitude__c + ',' + vis.Clockin_Longitude__c;
                }
                system.debug('11');
                if(var == intr || recordcount == vlist.size()){
                    if( recordcount == vlist.size() && endday != '' ){
                        dest += '|' + endday;
                    }
                    intr += 8;
                    system.debug('inside if');
                    
                    
                    Apex_Log__c log = new Apex_Log__c();
                    log.orgin__c = orig;
                    log.Destination__c = dest;
                    log.Request__c ='https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+dest+'&origins='+orig+'&key='+ApiKey;
                    log.Request_Type__c ='Google Matrix Api';
                    
                    try {    
                        Http http = new Http();
                        HttpRequest req = new HttpRequest(); 
                        system.debug('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+dest+'&origins='+orig+'&key='+ApiKey);
                        system.debug(dest);
                        system.debug(orig);
                        system.debug(ApiKey);
                        req.setEndpoint('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+dest+'&origins='+orig+'&key='+ApiKey);
                        req.setMethod('GET');
                        HttpResponse res = http.send(req);
                        Map<String,object> resultMap = (Map<String,object>)json.deserializeUntyped(res.getBody());
                        
                        log.response__c = res.getBody();
                        if ((res.getStatusCode() == 200 || res.getStatusCode() == 201) && res.getBody() != null )
                        {
                            log.status__c='Success-'+res.getStatusCode();  
                        }
                        else
                        {
                            log.status__c='FAILED';
                            log.Error_Message__c = 'Status code : '+res.getStatusCode()+ 'Error';
                        }
                      
                        
                        
                        
                        
                        system.debug('resultMap-rows:'+ resultMap.get('rows') );
                        
                        if( resultMap != null && resultMap.get('rows') != null){
                            try{
                                decimal kmtravelled = kmMap.containsKey(vis.Daily_log__c)? kmMap.get(vis.Daily_log__c):0;
                                List<Object> rows = ( List<Object>)resultMap.get('rows') ;
                                system.debug('rows-size:'+rows.size());
                                
                                for(integer i=0;i<rows.size();i++){
                                    List<Object> elements =  ( List<Object>)((Map<String,object>) rows[i]).get('elements') ;
                                    system.debug('elements:'+elements);
                                    decimal distance = (decimal)( (Map<String,object>)( (  (Map<String,object>)( elements[i] ) ).get('distance') ) ).get('value');
                                    system.debug('distance:'+distance);
                                    decimal distanceinkm = distance/1000;
                                    system.debug('distanceinkm:' + distanceinkm);
                                    kmtravelled = kmtravelled +  (distanceinkm == null? 0 :   distanceinkm );
                                    system.debug('kmtravelled:'+kmtravelled);
                                }
                                kmMap.put(vis.Daily_log__c,kmtravelled);
                                
                            }
                            catch(exception e){}
                            
                        }
                        orig = vis.ClockIn_Latitude__c + ',' + vis.Clockin_Longitude__c;
                        dest='';
                        var = var+1;
                        
                    } catch (exception e) {
                        log.status__c='FAILED';
                        log.Error_Message__c = e.getMessage();
                        system.debug('e.getMessage() '+e.getMessage() );
                    }
                    
                    logList.add(log);
                    
                }
                else{
                    var = var+1;
                }
                
                recordcount = recordcount+1;
            }
        }
        
        if(logList.size()>0)
        {
            insert logList;
        }
        
        
        system.debug('dlMap:'+dlMap);
        system.debug('origins:' + orig);
        system.debug('destinations:' + dest);
        system.debug('resList:'+resList);
        
       /* if(kmMap.keyset().size()>0){
            for(string logId: kmMap.keyset()){
                Daily_Log__c dl = new Daily_Log__c();
                dl.Id = logId;
                dl.KMs_Travelled__c = kmMap.get(logId);
                If(dl.Day_ended_time__c == null){
                    Datetime now = Datetime.now();
                    dl.Day_ended_time__c = now;
                    dl.Is_System_Ended__c = true;
                }
                resList.add(dl);
            }
            Update resList;
        }*/
        
        if(DlogId != ''){
            Daily_Log__c dl = new Daily_Log__c();
            dl.Id = DlogId;
            if(kmMap.keyset().size()>0 && kmMap.containskey(DlogId)){
                dl.KMs_Travelled__c = kmMap.get(DlogId);
            }
           /* if(Logrec.Day_ended_time__c == null){
                Datetime now = Datetime.now();
                dl.Day_ended_time__c = now;
                dl.Is_System_Ended__c = true;
            }*/
            Update dl;
        }
        
    }
    
    //From Batch we calling setting KM travved and Is System Ended
    public static void StartMethod1(String DlogId){ 
        Daily_Log__c Logrec = [Select Id, OwnerId, Day_started_time__c, Day_ended_time__c, Clock_In_Location__Latitude__s, Clock_In_Location__Longitude__s, Clock_Out_Location__Latitude__s, Clock_Out_Location__Longitude__s from Daily_Log__c where id =:DlogId limit 1];
     
        if(DlogId != ''){
            Daily_Log__c dl = new Daily_Log__c();
            dl.Id = DlogId;
        
            if(Logrec.Day_ended_time__c == null){
                Datetime now = Datetime.now();
                dl.Day_ended_time__c = now;
                dl.Is_System_Ended__c = true;
            }
            is_classCalled = true;
            Update dl;
        }
    }
    
    //From Expense Returing KM Travelled
    public static decimal StartMethod2(String DlogId){ 
        system.debug('DlogId: >>> '+DlogId);
       
            
     
        
        Daily_Log__c Logrec = [Select Id, OwnerId, Day_started_time__c, Day_ended_time__c, Clock_In_Location__Latitude__s, Clock_In_Location__Longitude__s, Clock_Out_Location__Latitude__s, Clock_Out_Location__Longitude__s from Daily_Log__c where id =:DlogId];
        system.debug(Logrec+' Logrec');
        
        //List<Visit__c> vlist = [ SELECT Id, Daily_log__c, ClockIn_Latitude__c, Clockin_Longitude__c, Actual_start_Time__c, Actual_End_Time__c FROM Visit__c where Daily_log__c =:DlogId AND ClockIn_Latitude__c!=null AND ClockIn_Latitude__c !=0 AND Clockin_Longitude__c != null AND Clockin_Longitude__c != 0 order by Actual_start_Time__c];
        List<Visit__c> vlist = [ SELECT Id, Daily_log__c, ClockIn_Latitude__c, Clockin_Longitude__c, Actual_start_Time__c, Actual_End_Time__c FROM Visit__c where Daily_log__c =:Logrec.Id AND ClockIn_Latitude__c!=null AND ClockIn_Latitude__c !=0 AND Clockin_Longitude__c != null AND Clockin_Longitude__c != 0 order by Actual_start_Time__c];
        
        String dest = '';
        String orig = '';
        string endday = '';
        integer var=1;
        integer intr = 8;
        integer recordcount=1;
        string ApiKey = label.DistanceMatrixApi_Key;
        
        orig = Logrec.Clock_In_Location__Latitude__s + ',' + Logrec.Clock_In_Location__Longitude__s ;
        
        if(Logrec.Clock_Out_Location__Latitude__s != 0 && Logrec.Clock_Out_Location__Longitude__s!= 0 && Logrec.Clock_Out_Location__Latitude__s != null && Logrec.Clock_Out_Location__Longitude__s!= null){
            endday = Logrec.Clock_Out_Location__Latitude__s + ',' + Logrec.Clock_Out_Location__Longitude__s ;
        }
        
        
        Map<String,Map<String,String>> dlMap = new Map<String,Map<String,String>>();
        List<Daily_Log__c> resList = new List<Daily_Log__c>();
        Map<String,Decimal> kmMap = new Map<String,Decimal>();
        
        for(Visit__c vis:vlist){
            if(vis.ClockIn_Latitude__c != null && vis.Clockin_Longitude__c != null && vis.Clockin_Longitude__c != 0 && vis.ClockIn_Latitude__c !=0){
                Map<String,String> coordMap = new Map<String,String>();
                
                
                if(recordcount != vlist.size() && var != intr){
                    orig += '|' + vis.ClockIn_Latitude__c + ',' + vis.Clockin_Longitude__c;
                }
                else if(recordcount == vlist.size() && endday != ''){
                    orig += '|' + vis.ClockIn_Latitude__c + ',' + vis.Clockin_Longitude__c;
                }
                
                if(dest=='' || dest == null){
                    dest = vis.ClockIn_Latitude__c + ',' + vis.Clockin_Longitude__c;
                }
                else{
                    dest += '|' + vis.ClockIn_Latitude__c + ',' + vis.Clockin_Longitude__c;
                }
                system.debug('11');
                if(var == intr || recordcount == vlist.size()){
                    if( recordcount == vlist.size() && endday != ''){
                        dest += '|' + endday;
                    }
                    intr += 8;
                    
                    system.debug('inside if');
                    Http http = new Http();
                    HttpRequest req = new HttpRequest(); 
                    req.setEndpoint('https://maps.googleapis.com/maps/api/distancematrix/json?destinations='+dest+'&origins='+orig+'&key='+ApiKey);
                    req.setMethod('GET');
                    HttpResponse res = http.send(req);
                    Map<String,object> resultMap = (Map<String,object>)json.deserializeUntyped(res.getBody());
                    
                    system.debug('resultMap-rows:'+ resultMap.get('rows') );
                    
                    if( resultMap != null && resultMap.get('rows') != null){
                        try{
                            decimal kmtravelled = kmMap.containsKey(vis.Daily_log__c)? kmMap.get(vis.Daily_log__c):0;
                            List<Object> rows = ( List<Object>)resultMap.get('rows') ;
                            system.debug('rows-size:'+rows.size());
                            
                            for(integer i=0;i<rows.size();i++){
                                List<Object> elements =  ( List<Object>)((Map<String,object>) rows[i]).get('elements') ;
                                system.debug('elements:'+elements);
                                
                                decimal distance = (decimal)( (Map<String,object>)( (  (Map<String,object>)( elements[i] ) ).get('distance') ) ).get('value');
                                system.debug('distance:'+distance);
                                
                                decimal distanceinkm = distance/1000;
                                system.debug('distanceinkm:' + distanceinkm);
                                
                                kmtravelled = kmtravelled +  (distanceinkm == null? 0 :   distanceinkm );
                                system.debug('kmtravelled:'+kmtravelled);
                            }
                             system.debug('vis.Daily_log__c: '+vis.Daily_log__c);
                            kmMap.put(vis.Daily_log__c,kmtravelled);
                        }
                        catch(exception e){}
                    }
                    orig = vis.ClockIn_Latitude__c + ',' + vis.Clockin_Longitude__c;
                    dest='';
                    var = var+1;
                }
                else{
                    var = var+1;
                }
                recordcount = recordcount+1;
            }
        }
        system.debug('dlMap:'+dlMap);
        system.debug('origins:' + orig);
        system.debug('destinations:' + dest);
        system.debug('resList:'+resList);
        system.debug('kmMap:'+kmMap);
        
        system.debug('TotalKmmmm:'+ kmMap.get(DlogId));
        //decimal TotalKms;
        
        /*if(kmMap.keyset().size()>0){
            for(string logId: kmMap.keyset()){
                Daily_Log__c dl = new Daily_Log__c();
                dl.Id = logId;
                dl.KMs_Travelled__c = kmMap.get(logId);
                TotalKms = kmMap.get(logId);
                
                resList.add(dl);
            }
            Update resList;
        }*/
        
        if(DlogId != ''){
            Daily_Log__c dl = new Daily_Log__c();
            dl.Id = DlogId;
            dl.KMs_Travelled__c = kmMap.get(DlogId);
            Update dl;
        }
        
        //system.debug('totalkms '+TotalKms);
        return kmMap.get(DlogId);
               
       
    }
}