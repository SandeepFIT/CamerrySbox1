public class SendemailfromOrd {
    
       Public String tomail {get;set;}
    Public String ccmail {get;set;}
    Public String Subjectbody {get;set;} 
    Public String emailBody{get;set;}
    public String toadd {get;set;}
    public String[] ccAdd{get;set;}
    public string attname1{get;set;}
    public blob attbody1{get;set;}
    public boolean app{get;set;}
    Public Order__c empo {get;set;}
    public List<order_item__c> qli {get;set;}
    Public List<Messaging.Emailfileattachment> fileAttachments;
    public List<Attachment> newAttachments {get; set;}   
    public Attachment attach1{get;set;}
    Public Id qid;    
    Public User MyUser{get;set;}  
    

    public Order__c Account_ID {get;Set;}
    public Order__c pop{get;set;}

   
    public blob attbody{get;set;}

    public string attname{get;set;}

    public Attachment attach2{get;set;}
    public Attachment attach3{get;set;}
    public Attachment attach4{get;set;}
    public Attachment attach5{get;set;}
    public Attachment attach6{get;set;}
    public Attachment attach7{get;set;}
    public Attachment attach8{get;set;}
    public Attachment attach9{get;set;}
    public Attachment attach10{get;set;}
    public string phn{get;set;}
    public list<string> l1{get;set;}
    
 
    
    public SendemailfromOrd (ApexPages.StandardController controller) 
    {
     
        
        empo = [Select Id,name,Site__c,Account__c,order_Date__c,Account__r.Phone,Account__r.State__c,Grand_total__c,Account__r.PAN__c,Account__r.BillingState,Account__r.BillingCity,Account__r.BillingStreet,Account__r.BillingPostalCode,Account__r.Email_ID__c,Account__r.Name  from Order__c  Where id =: ApexPages.currentPage().getParameters().get('id')];
        qli = new List<order_item__c> ();
        qli = [Select Id,Product__r.HSN_Code__c,Tax_Amount__c,Product__r.Product_Category_Name__c,Product_Name__c,Product__r.Name,Quantity__c,Unit_Price__c,Total_Amount__c from order_item__c where order__c=:empo.id];

        MyUser  = [Select Name,Email,address,Country,street,postalcode,MobilePhone,City,state,Title From User Where User.id =: UserInfo.getUserId()];    
        l1=new list<string>();
 
        pop=[Select id,Name,Account__r.Name,Account__r.Mobile_Number__c,Account__r.id,Account__r.Email_ID__c From Order__c Where id =: ApexPages.currentPage().getParameters().get('id')];
        phn=pop.Account__r.Mobile_Number__c;
        qid=ApexPages.currentPage().getParameters().get('id');
        ccmail =MyUser.Email ;//+ ', @gmail.com'
        
        qid=ApexPages.currentPage().getParameters().get('id');
        toadd = pop.Account__r.Email_ID__c ;
        string acid = pop.Account__r.id;
        MyUser.Email  = MyUser.Email ;
        
        attach1 = new Attachment();
        attach2 = new Attachment();
        attach3 = new Attachment();
        attach4 = new Attachment();
        attach5 = new Attachment();
        attach6 = new Attachment();
        attach7 = new Attachment();
        attach8 = new Attachment();
        attach9 = new Attachment();
        attach10 = new Attachment();
        
        Account_ID = [Select id,Name,Account__r.Name,Account__r.id From Order__c Where id =: ApexPages.currentPage().getParameters().get('id')];
    
        Subjectbody = 'Order Request from Camerry';
      
        tomail=toadd;

            emailBody=('Dear&nbsp;'+'Sir/Madam,<br/><br/>'
                       +'Good Day! <br/><br/>'
                       +'We are sending you the Order Request, which is in line with your requirements. We look forward to receiving your valued order.<br/>'
                       +'I will be reachable at '+' '+myuser.MobilePhone +' ' +'or'+' '+myuser.email+'<br/>If you need any more assistance, feel free to ask!<br/><br/>'
                       +'Thank You!<br/>'
                       +MyUser.Name+'<br/>'
                     /*  +'<br/>'
                       +''+'<br/>'*/
                       +'<b>Camerry </b><br/>'
                       +'' +'<br/>'
                       +''+'<br/>'
                       
                       +''+'<br/>'); 
        
        
        for(string l:l1)
        {
            if(ccMail!=null)
                ccMail=ccMail+','+l;
            else
                ccMail=l;
        }
        
        
    }
    
    
    
    // public pagereference sendEmail()
      public pagereference sendEmail()
    {
System.debug('llllllllllllllllllllllll');
        app=false;

        qli=[Select Id,Product__r.HSN_Code__c,Tax_Amount__c,Product__r.Product_Category_Name__c,Product_Name__c,Product__r.Name,Quantity__c,Unit_Price__c,Total_Amount__c from order_item__c where order__c=:empo.id]; 
        
    
        Messaging.EmailFileAttachment ee1 = new Messaging.EmailFileAttachment();
      
        
        fileAttachments=new List<Messaging.Emailfileattachment>();
        newAttachments = new List<Attachment>();
        
        if(attbody1!=null){
            ee1.setFileName(attname1);
            ee1.setBody(attbody1);
            fileAttachments.add(ee1);
            attach1.body = attbody1;
            attach1.name = attname1;
            attach1.ParentID=qid;
            newAttachments.add(attach1);
            
        }
 
        
        insert newAttachments;

        
        Order__c poc = [Select id,Name,Account__r.Name,Account__r.id From Order__c Where id =: ApexPages.currentPage().getParameters().get('id')];
        //String s =  +String.Valueof(poc.Contact_Email__c);
  //      poc.Mail_sent__c=true;
        // poc.opportunity__r.STAGE__c='Proposal Sent';
//        update poc;
        string s2=String.Valueof(MyUser.Email);
        string[] val2 = tomail.split(',');
        // String[] val1 = ccmail.split(',');
        
        String[] val1 = ccmail.split(',');
        Messaging.SingleEmailMessage  mail = new Messaging.SingleEmailMessage();
        
        
        
        for(integer i=0;i<Val2.size();i++)
        {
            if(Val2[i].contains('@'))
            {
                System.debug('inside of for Val1 '+val1);
                mail.setToAddresses(Val2);
                System.debug('inside of for Val2 '+val2);
            }
        }
        
        for(integer i=0;i<val1.size();i++)
        {
            if(val1[i].contains('@'))
            {
                System.debug('inside of for Val1 '+val1);
                mail.setCcAddresses(val1);
            }
        }
        
        mail.setSenderDisplayName('Camerry');
        mail.setSubject('Order Request from Camerry');
        mail.setwhatid(poc.id);
        
        
        System.debug('setwhatid Val1 '+poc.id);
        
        
        mail.sethtmlBody(emailBody);    
        mail.setplaintextbody(emailBody);
        
        PageReference pdf =  Page.OrderPdf;
        pdf.getParameters().put('id',(String)poc.id);
        pdf.setRedirect(true);
        blob b;  
         System.debug('blob sa');
        try
        {
            
            b = pdf.getContent();
            
        }catch (VisualforceException e)
        {
            b = Blob.valueOf('Some Text');
        }
         System.debug('blob '+b);
        
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        efa.setFileName('Order Request from  Camerry| Order No '+empo.Name+'.PDF');
        
        efa.setBody(b);
        fileAttachments.add(efa);
        
        //mail.setFileAttachments(new Messaging.EmailFileAttachment[] {efa});  
        if(fileAttachments.size()>1) {
            mail.setFileAttachments(fileAttachments);
        }
        else {
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] {efa});
        }
        
        try
        {
            Messaging.SendEmailResult[] resultMail = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            system.debug(resultMail);
            
          ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, 'The email was sent successfully!'));
            
/*            if(poc.Quotation_sent_to_client_on__c==null||poc.Quotation_sent_to_client_on__c<system.today()){
                poc.Quotation_sent_to_client_on__c=System.today();	
                update poc;}*/
            
        }
        catch(System.EmailException ex){	
             ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Failed to send the email'));
       
        }  
        Datetime myDatetime = Datetime.now();
        String myDatetimeStr;
        
        Attachment attach = new Attachment();
        attach.Body=b;
    /*    if(empo.No_of_times__c == null){
            empo.No_of_times__c = 1; 
            update empo;
        }
        else{
            empo.No_of_times__c = empo.No_of_times__c+1;
            update empo;
        }*/
        attach.Name=('Order from  Camerry| PO No '+empo.Name+' - '+'v.PDF');//'+empo.No_of_times__c+'
        attach.ParentID=poc.id;
        insert attach;  
        
        
        
        return new Pagereference('/'+poc.id);
        
        
        
        
        
    }
}