public class orderPDFView {
    public id recid{get;set;}
    public order__c qu{get;set;}
    public list<wrape> wroppp{get;set;}
    public string renderas{get;set;}
    public list<order_item__c> quli{get;set;}
    public string dt{get;set;}
    //public decimal TotalwithoutGST{get;set;}
    public decimal gst{get;set;}
    public decimal GrandTotal{get;set;}
    public User ussrRole{get;set;}
    public decimal subtotal{get;set;}
    public decimal subtotalQuan{get;set;}
    public decimal BillAmount{get;set;}
    public Boolean download { get; set; }
    
    public string OrderNo{get;set;}
    public date OrderDate{get;set;}
    public string CustomerName{get;set;}
    public string CustomerState{get;set;}
    public string PanNumber{get;set;}
    public string ownerName{get;set;} 
    
    
    public orderPDFView(ApexPages.StandardController controller){
        
        wroppp=new list<wrape>();
        recid = ApexPages.currentPage().getParameters().get('id');
        
        String downloadParam = ApexPages.currentPage().getParameters().get('download');
        download = (downloadParam != null && downloadParam.toLowerCase() == 'true');
        
        if (download) {
            ApexPages.currentPage().getHeaders().put('Content-Disposition', 'attachment; filename="Order.pdf"');
        }
        
        qu=[Select Id,name,Site__c,Account__c,order_Date__c,Account__r.Phone,Account__r.State__c,Grand_total__c,Account__r.PAN__c,
            Account__r.BillingState,Account__r.BillingCity,Account__r.BillingStreet,Account__r.BillingPostalCode,Account__r.Email__c,
            Account__r.Name,Visit_for__c,lead__r.Name,lead__r.State__c,Owner_Name__c  from Order__c where id=:recid];
        quli=[Select Id,Product__r.HSN_Code__c,Tax_Amount__c,Product__r.Product_Category_Name__c,
               Product__r.Product_Code__c,Product_Name__c,Product__r.Name,Quantity__c,
              Unit_Price__c,Total_Amount__c from order_item__c where order__c=:recid];
        ussrRole=[Select Name,Username,MobilePhone,FirstName, Id, LastName, UserRoleId, UserRole.Name from User Where id=:userinfo.getUserId()];
        
        
        OrderNo = qu.Name;
        OrderDate =  qu.Order_Date__c ;
        CustomerName = qu.Visit_for__c == 'Lead'? qu.lead__r.Name : qu.Account__r.Name;
        CustomerState = qu.Visit_for__c == 'Lead'? qu.lead__r.State__c : qu.Account__r.State__c;
        PanNumber = qu.Account__r.PAN__c;
        ownerName = qu.Owner_Name__c;
        
        
        if(qu.Order_Date__c!=null){
            Datetime myDT = qu.Order_Date__c;
            dt = myDT.format('MMMM dd, yyyy');
        }
        else{
            dt ='';
        }
        
        renderas = 'pdf';
        subtotal=qu.Grand_total__c;
        subtotalQuan=0;
        integer i = 1;
        for(Order_item__c qq:quli)
        {
            wrape w=new wrape(qq);
            w.num = i++;
            w.pname=qq.Product_Name__c;
            w.pCode =  (qq.Product__c == null || qq.Product__r.Product_Code__c == null) ? '' : qq.Product__r.Product_Code__c;
            w.GST = (qq.Tax_Amount__c == null) ? 0 : qq.Tax_Amount__c.setScale(2, RoundingMode.HALF_UP);
            w.Unitprice = (qq.Unit_Price__c == null) ? 0 : qq.Unit_Price__c.setScale(2, RoundingMode.HALF_UP);
            w.price= (qq.Total_Amount__c == null) ? 0 :qq.Total_Amount__c.setScale(2, RoundingMode.HALF_UP);
            w.quantity= (qq.Quantity__c == null) ? 0 : qq.Quantity__c.setScale(2, RoundingMode.HALF_UP);
            w.description= (qq.Product__c == null || qq.Product__r.Name == null) ? '' : qq.Product__r.Name;
            w.HSN= (qq.Product__c == null || qq.Product__r.HSN_Code__c == null) ? '' : qq.Product__r.HSN_Code__c;
            w.pgroup= (qq.Product__c == null || qq.Product__r.Product_Category_Name__c == null) ? '' : qq.Product__r.Product_Category_Name__c;
            w.Grossvalue = w.quantity * w.Unitprice ;
            subtotalQuan += w.quantity.setScale(2, RoundingMode.HALF_UP);
            wroppp.add(w);
        }
     
    }
    
    public class wrape{
        
        public string pname{get;set;}
        public string pgroup{get;set;}
        public string pCode{get;set;}
        public string description{get;set;}
        public decimal size{get;set;}
        public decimal quantity{get;set;}
        public decimal Pcs{get;set;}
        public decimal price{get;set;}
        public decimal netrate{get;set;}
        public decimal Desprice{get;set;}
        public decimal Unitprice{get;set;}
        public string HSN{get;set;}
        public order_item__c li{get;set;}
        public decimal GST{get;set;}    
        public string uom{get;set;}
        public integer num{get;set;}
        public decimal subtotal{get;set;}
        public decimal SGST{get;set;}
        public decimal Grossvalue{get;set;}
        
        public wrape(order_item__c qq)
        {
            li=new order_item__c();
            li=qq;
            num=0;
        }
    }
    
    
    
}