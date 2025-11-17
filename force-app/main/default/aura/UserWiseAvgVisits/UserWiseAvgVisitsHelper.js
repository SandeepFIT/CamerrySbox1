({
    
    getColumnDefinitions: function(component, event, helper, ReportType, result) {
        var columns = [];
        var data = [];
        
        if (ReportType == '') {
            columns = [
                { label: 'User Name', fieldName: 'Owner_Name', type: 'text', wrapText: true },
                { label: 'Average Visits', fieldName: 'Average_Visits', type: 'number' }
            ];
            
            // Sort the result based on VisitCount (descending order)
            data = result.sort(function(a, b) {
                return b.Average_Visits - a.Average_Visits; // For ascending, change to a.VisitCount - b.VisitCount
            });
        }
        
        // Set the sorted data and columns to the component
        component.set('v.columns', columns);
        component.set('v.data', data);
        if (data.length == 0) {
            component.set('v.NoData', true); 
            component.set('v.contnt', true); 
        } 
        else
        {
            component.set('v.contnt', false); 
            component.set('v.NoData', false); 
        }
    },

    
    convertListToCSV : function(component){
       
        let sObjectList = component.get('v.data');
        
        if (sObjectList == null || sObjectList.length == 0){
            return null;
        }
        var columnEnd = '\t';
        var lineEnd =  '\n';
        
        // Get the CSV header from the list.
        var keys = new Set();
        sObjectList.forEach(function(record){
            Object.keys(record).forEach(function(key){
                if(sObjectList){
                    keys.add(key);
                }
                else{
                    if(key!="Id")
                        keys.add(key);
                }
            });
        });
        
        keys = Array.from(keys);
        
        var keys1=  ['Owner_Name','Average_Visits'];
        
        
        var csvString = '';
        csvString += keys1.join(columnEnd);
        csvString += lineEnd;
        for(var i=0; i < sObjectList.length; i++){
            var counter = 0;
            for(var sTempkey in keys) {
                var skey = keys1[sTempkey];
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
    
    showToast: function(title, message, type){
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title: title,
            message: message,
            type: type
        });
        toastEvent.fire();
    },
})