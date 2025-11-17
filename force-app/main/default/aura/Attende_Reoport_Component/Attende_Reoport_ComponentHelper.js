({
    getUsers : function(component,helper,event){
        
        var action = component.get("c.getUserList");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                component.set("v.users", result);
                
            }
        });
        $A.enqueueAction(action);
    },
    
    validateList: function(component, event) {
        component.set("v.contnt", true);
        var isValid = true;
        var dt=(component.get('v.startdate'));
        var userId= component.get("v.users.Ids");
        var Enddate= component.get('v.Enddate');
        
        if (userId  == '' || userId==undefined) {
            isValid = false;
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "type":'Error',
                "message":  ' please Select the Sales Executive' });
            toastEvent.fire();
               component.set("v.Spinner", false);
        }
        else if(dt == '' || dt==null){
            isValid = false;
            
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "type":'Error',
                "message":  'Please Enter the Start date'
            });
            toastEvent.fire();
               component.set("v.Spinner", false);
        }
        else if(Enddate == '' ||Enddate==null){
                isValid = false;
                
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type":'Error',
                    "message":  'Please Enter the End date'
                });
                toastEvent.fire();
                   component.set("v.Spinner", false);
            }
        return isValid;
    },
    
    convertListToCSV : function(component, sObjectLists){
        //let sObjectList=[{"avaliableQty":0,"productCode":"FIT Test 002","productgroup":"TOMTOMA AC FILTER","productId":"01t6D00000GxCODQA3","productName":"FIT Test 002","sourceName":"ALOOB"},{"avaliableQty":0,"branchPrice":45,"productCode":"0000901251D36","productgroup":"OTHER BRAND","productId":"01t2y000000bWd2AAE","productName":"0000901251D36","sourceName":"ALOOB","vendorPrice":45},{"avaliableQty":0,"productCode":"test","productgroup":"OIL AND AIR FILTER GENUINE","productId":"01t6D00000GxEQrQAN","productName":"test","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 01901 FUEL","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBa7QAF","productName":"MF 1901","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 02051 DIESEL","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBa8QAF","productName":"MF 2051","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"QQQ-370","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBa9QAF","productName":"QQQ-370","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"QQQ-369","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaAQAV","productName":"QQQ-369","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"AIR CUPS GERMANI","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhdQAF","productName":"AIR CUPS GERM","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"QQQ-489","productgroup":"OTHER BRAND","productId":"01t6D00000GxBheQAF","productName":"QQQ-489","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"BULF RAD HADEED","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhfQAF","productName":"BULF RAD HADEED","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"THOUSEELA BIG","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhgQAF","productName":"THOUSEELA BIG","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"TO 28113-1G000","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhhQAF","productName":"TO 28113-1G000","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"COUPLER CONECTOR","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhiQAF","productName":"COUPLER CONECTOR","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"PIPR RANGE GER","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhjQAF","productName":"PIPR RANGE GER","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"THOUSEELA PLS","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhkQAF","productName":"THOUSEELA PLS","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"PLUG CHAVI TWN","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhlQAF","productName":"PLUG CHAVI TWN","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MT 17801-38030","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhmQAF","productName":"MENTOC 38030","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"AIR GUN ITALY","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhnQAF","productName":"AIR GUN ITALY","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST 95238383","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhoQAF","productName":"STONE 383","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"QQQ-459","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhpQAF","productName":"QQQ-459","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"AUTOMATIC CONNECTOR","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhqQAF","productName":"AUTOMATIC CONNECTOR","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"TOOLS AANI","productgroup":"OTHER BRAND","productId":"01t6D00000GxBhrQAF","productName":"TOOLS AANI","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST RF4F-13-Z40","productgroup":"STONE AIR FILTER","productId":"01t6D00000GxBhsQAF","productName":"STONE RF 4F","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST CY01","productgroup":"STONE AIR FILTER","productId":"01t6D00000GxBhtQAF","productName":"STONE CY01","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST FA 1883","productgroup":"STONE AIR FILTER","productId":"01t6D00000GxBhuQAF","productName":"STONE 1883","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 01802","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBa6QAF","productName":"MF 01802","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST AIR 17801-31090","productgroup":"STONE AIR FILTER","productId":"01t6D00000GxBhvQAF","productName":"STONE AIR  31090","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST 28113-D3100","productgroup":"STONE AIR FILTER","productId":"01t6D00000GxBhwQAF","productName":"STONE D3100","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"SM 16546-SO191","productgroup":"STONE AIR FILTER","productId":"01t6D00000GxBhxQAF","productName":"STOM SO191","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST 26320-3C300","productgroup":"STONE OIL FILTER","productId":"01t6D00000GxBhyQAF","productName":"STONE 3C300","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST 15208-W1191","productgroup":"STONE OIL FILTER","productId":"01t6D00000GxBhzQAF","productName":"STONE  1191","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST 11427512 300","productgroup":"STONE OIL FILTER","productId":"01t6D00000GxBi0QAF","productName":"STONE BMW 300","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST 135737","productgroup":"STONE OIL FILTER","productId":"01t6D00000GxBi1QAF","productName":"STONE 737","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"QQQ-106","productgroup":"STONE OIL FILTER","productId":"01t6D00000GxBi2QAF","productName":"QQQ-106","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"ST 8-981165071-0","productgroup":"STONE OIL FILTER","productId":"01t6D00000GxBi3QAF","productName":"STONE 071","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"QQQ-371","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaBQAV","productName":"QQQ-371","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 101 FUEL","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaCQAV","productName":"MF 101","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 102 FUEL","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaDQAV","productName":"MF 102","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 103 FUEL","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaEQAV","productName":"MF 103","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 104 FUEL","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaFQAV","productName":"MF 104","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 129 MAN","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaGQAV","productName":"MF 129","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 15208-1194","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaHQAV","productName":"MF 642","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 15208-31U00","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaIQAV","productName":"MF 00644","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 15208-H8991","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaJQAV","productName":"MF 643","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MF 15208-W1191","productgroup":"MUTLEK OIL FILTER","productId":"01t6D00000GxBaKQAV","productName":"MF 00641","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN FA 1695","productgroup":"CHINA AIR FILTER","productId":"01t6D00000GxBcOQAV","productName":"CHINA 1695","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN FA 1883","productgroup":"CHINA AIR FILTER","productId":"01t6D00000GxBcPQAV","productName":"CHINA 1883","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN FA 1884","productgroup":"CHINA AIR FILTER","productId":"01t6D00000GxBcQQAV","productName":"CHINA 1884","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN ME017242","productgroup":"CHINA AIR FILTER","productId":"01t6D00000GxBcRQAV","productName":"CHINA 17242","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN PE07-13-3A0A","productgroup":"CHINA AIR FILTER","productId":"01t6D00000GxBcSQAV","productName":"CHINA 3A0A","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"FN 17801-78110","productgroup":"CHINA AIR FILTER","productId":"01t6D00000GxBcTQAV","productName":"FILTON 78110","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"FT 105 CHINA","productgroup":"CHINA AIR FILTER","productId":"01t6D00000GxBcUQAV","productName":"FG 105","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MG 28113-22600","productgroup":"CHINA AIR FILTER","productId":"01t6D00000GxBcVQAV","productName":"MEGA 22600","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"MG 28113-3K010","productgroup":"CHINA AIR FILTER","productId":"01t6D00000GxBcWQAV","productName":"MEGA 3K010","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"TR 17801-25020","productgroup":"CHINA AIR FILTER","productId":"01t6D00000GxBcXQAV","productName":"TORITA 25020","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN 87139-06050","productgroup":"CHINA AC FILTER","productId":"01t6D00000GxBcYQAV","productName":"CHINA  06050","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN AC 87139-28010","productgroup":"CHINA AC FILTER","productId":"01t6D00000GxBcZQAV","productName":"CHAINA AC 28010","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN 87139-OK070","productgroup":"CHINA AC FILTER","productId":"01t6D00000GxBcaQAF","productName":"CHINA  OK070","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN 97133-2E210","productgroup":"CHINA AC FILTER","productId":"01t6D00000GxBcbQAF","productName":"CHINA  2E210","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN AC 97133-2H000","productgroup":"CHINA AC FILTER","productId":"01t6D00000GxBccQAF","productName":"CHINA AC 2H000","sourceName":"ALOOB"},{"avaliableQty":0,"productCode":"CN 97133-3SAA0","productgroup":"CHINA AC FILTER","productId":"01t6D00000GxBcdQAF","productName":"CHINA  3SAA0","sourceName":"ALOOOB"}];
        let sObjectList = component.get("v.AttList");
        if (sObjectList == null || sObjectList.length == 0) {
            //alert('hello');
            return null;  
        }  
        var columnEnd = '\t';
        var lineEnd =  '\n';   
        // Get the CSV header from the list.
        var keys = new Set();
        sObjectList.forEach(function(record){
            
            Object.keys(record).forEach(function(key){
                if(component.get("v.AttList")){ 
                    keys.add(key);
                }
                else{
                    if(key!="Id")
                        keys.add(key);
                }
            });
        });    
        
        keys = Array.from(keys);
        var keys1=  ['Datecreated','LogId','DayStartedTime','DayEndedTime','LeaveStartDate','LeaveEndDate'] ;
        var csvString = '';
        csvString += keys1.join(columnEnd);
        csvString += lineEnd;
        for(var i=0; i < sObjectList.length; i++){
            var counter = 0;
            for(var sTempkey in keys) {
                var skey = keys1[sTempkey];
                
                // add , after every value except the first.
                if(counter > 0){
                    csvString += columnEnd;
                }
                // If the column is undefined, leave it as blank in the CSV file.
                var value = sObjectList[i][skey] === undefined ? '' : sObjectList[i][skey];
                csvString += value;
                counter++;
            }
            csvString += lineEnd;
        }
        return csvString;
    },
    
})