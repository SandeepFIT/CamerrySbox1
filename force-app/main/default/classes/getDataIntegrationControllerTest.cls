@istest
public class getDataIntegrationControllerTest {
/*	@isTest
    public static void testmeth(){
        List<getDataIntegrationController.AccountData> accdatalist = new List<getDataIntegrationController.AccountData>();
        getDataIntegrationController.AccountData acData = new getDataIntegrationController.AccountData();
        acData.CardCode='123';
        acData.CardName='Name';
        acData.GroupCode = '234';
        acData.CustGroup = '234';
        acData.Phone1 = '9876543213';
        acData.Cellular = '2345234534';
        acData.E_Mail = 'samp@asd.com';
        acData.U_ZONE = 'zone';
        acData.U_LOCATION = 'kerala';
        acData.U_BRANCH = 'biology';
        
        accdatalist.add(acData);
        string reqBody ='{"Data":{"Accounts":'+JSON.serialize(accdatalist)+'}}';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/api/Account';
        req.requestBody=Blob.valueOf(reqBody);
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        RestContext.request = req;
        RestContext.response = res;
        getDataIntegrationController.doPost();
        
        
        List<getDataIntegrationController.ProductData> prdDatalist = new List<getDataIntegrationController.ProductData>();
        getDataIntegrationController.ProductData prData = new getDataIntegrationController.ProductData();
        
        prData.ItemName = 'sample';
        prData.FrgnName ='WERSD';
        prData.ItmsGrpCod = '87asdw';
        prData.ItmsGrpName = 'er2';
        prData.ChapterID ='iug6';
        prData.U_DIV ='234';
        prData.U_GR = 23;
        
        prdDatalist.add(prData);
        string reqBody1 ='{"Data":{"Products":'+JSON.serialize(prdDatalist)+'}}';
        RestRequest req1 = new RestRequest();
        RestResponse res1 = new RestResponse();
        req1.requestURI = '/services/apexrest/api/Products';
        req1.requestBody=Blob.valueOf(reqBody1);
        req1.httpMethod = 'POST';
        req1.addHeader('Content-Type', 'application/json');
        RestContext.request = req1;
        RestContext.response = res1;
        getDataIntegrationController.doPost();
        
            List<getDataIntegrationController.PricebookData> pbDatalist = new List<getDataIntegrationController.PricebookData>();
        getDataIntegrationController.PricebookData pbData = new getDataIntegrationController.PricebookData();
        
        pbData.ListName='Sample';
        pbData.ListNum = '32qw';
        
        
        
        
          List<getDataIntegrationController.PricebookItem> pbiDatalist = new List<getDataIntegrationController.PricebookItem>();
        getDataIntegrationController.PricebookItem pbiData = new getDataIntegrationController.PricebookItem();
        
        pbiData.PriceList = 'rwer';
        pbiData.ItemCode ='asd23';
        pbiData.Price =234;
        pbiDatalist.add(pbiData);
        
        pbData.PRICEBOOK_lIST = pbiDatalist;
        pbDatalist.add(pbData);
        string reqBody2 ='{"Data":{"Pricebook":'+JSON.serialize(pbDatalist)+'}}';
        RestRequest req2 = new RestRequest();
        RestResponse res2 = new RestResponse();
        req2.requestURI = '/services/apexrest/api/Pricebooks';
        req2.requestBody=Blob.valueOf(reqBody2);
        req2.httpMethod = 'POST';
        req2.addHeader('Content-Type', 'application/json');
        RestContext.request = req2;
        RestContext.response = res2;
        getDataIntegrationController.doPost();
        
        List<getDataIntegrationController.DiscountData> DisDatalist = new List<getDataIntegrationController.DiscountData>();
        getDataIntegrationController.DiscountData DisData = new getDataIntegrationController.DiscountData();
        DisData.DiscountType = 'reea';
        DisData.ObjCode = '234qw';
        DisData.AbsEntry = '12';
        
        List<getDataIntegrationController.DiscountItem> DisiDatalist = new List<getDataIntegrationController.DiscountItem>();
        getDataIntegrationController.DiscountItem DisiData = new getDataIntegrationController.DiscountItem();
        
        DisiData.AbsEntry = 'qwe';
        DisiData.DiscountItemCode = 'afs2';
        DisiData.ObjKey = 'q2we';
        DisiData.Discount = 32;
        
        DisiDatalist.add(DisiData);
        
        DisData.DISCOUNT_lIST=DisiDatalist;
        DisDatalist.add(DisData);
        string reqBody4 ='{"Data":{"Discount":'+JSON.serialize(DisDatalist)+'}}';
        RestRequest req4 = new RestRequest();
        RestResponse res4 = new RestResponse();
        req4.requestURI = '/services/apexrest/api/Discounts';
        req4.requestBody=Blob.valueOf(reqBody4);
        req4.httpMethod = 'POST';
        req4.addHeader('Content-Type', 'application/json');
        RestContext.request = req4;
        RestContext.response = res4;
        getDataIntegrationController.doPost();
        
        List<getDataIntegrationController.InvoiceData> INDatalist = new List<getDataIntegrationController.InvoiceData>();
        getDataIntegrationController.InvoiceData INData = new getDataIntegrationController.InvoiceData();
        
        INData.DocNum = '234';
        INData.CardCode = '234';
        INData.DocDate='05/04/2024';
        INData.DocDueDate ='09/04/2024';
        INData.VatSum = 234;
        INData.DocTotal = 234;
        INData.PaidToDate = 23;
        INData.DocStatus ='asd';
        INData.CANCELED ='asad';
        INData.Comments='asfa ad';
        INData.U_TRname = 'rtet';
        //INData.OrderNumber ='123';
        INData.OwnerCode ='42342';
        
        List<getDataIntegrationController.InvoiceItem> INiDatalist = new List<getDataIntegrationController.InvoiceItem>();
        getDataIntegrationController.InvoiceItem INiData = new getDataIntegrationController.InvoiceItem();
        
        
        INiData.InvoiceItemCode = 'wr12asda';
        INiData.ItemCode = 'wr12asda';
        INiData.Quantity =23;
        INiData.PriceBefDi = 65;
        INiData.DiscPrcnt =23;
        INiData.Price=43;
        INiData.WhsCode = 'wr12asda';
        INiData.TaxCode = 'wr12asda';
        INiData.VatPrcnt = 12;
        INiData.LineTotal = 46;
        INiData.VatSum = 22;
        INiDatalist.add(INiData);
        
        INData.INVIOCE_lIST=INiDatalist;
        INDatalist.add(INData);
        string reqBody5 ='{"Data":{"Invoices":'+JSON.serialize(INDatalist)+'}}';
        RestRequest req5 = new RestRequest();
        RestResponse res5 = new RestResponse();
        req5.requestURI = '/services/apexrest/api/Invoices';
        req5.requestBody=Blob.valueOf(reqBody5);
        req5.httpMethod = 'POST';
        req5.addHeader('Content-Type', 'application/json');
        RestContext.request = req5;
        RestContext.response = res5;
        getDataIntegrationController.doPost();
        /*
        List<getDataIntegrationController.CreditNoteData> CNDatalist = new List<getDataIntegrationController.CreditNoteData>();
        getDataIntegrationController.CreditNoteData CNData = new getDataIntegrationController.CreditNoteData();
        
        CNData.DocNum = '234';
        CNData.CardCode = '234';
        CNData.DocDate='05/04/2024';
        CNData.VatSum = 234;
        CNData.DocTotal = 234;
        CNData.PaidToDate = 23;
        CNData.DocStatus ='asd';
        CNData.CANCELED ='asad';
        CNData.Comments='asfa ad';
        
        List<getDataIntegrationController.creditItem> CNiDatalist = new List<getDataIntegrationController.creditItem>();
        getDataIntegrationController.creditItem CNiData = new getDataIntegrationController.creditItem();
        
        
        CNiData.CreditItemNumber = 'wr12asda';
        CNiData.ItemCode = 'wr12asda';
        CNiData.Quantity =23;
        CNiData.PriceBefDi = 65;
        CNiData.DiscPrcnt =23;
        CNiData.Price=43;
        CNiData.WhsCode = 'wr12asda';
        CNiData.TaxCode = 'wr12asda';
        CNiData.VatPrcnt = 12;
        CNiData.LineTotal = 46;
        CNiData.VatSum = 22;
        CNiDatalist.add(CNiData);
        
        CNData.creditItem_List=CNiDatalist;
        CNDatalist.add(CNData);
        string reqBody6 ='{"Data":{"CreditNotes":'+JSON.serialize(CNDatalist)+'}}';
        RestRequest req6 = new RestRequest();
        RestResponse res6 = new RestResponse();
        req6.requestURI = '/services/apexrest/api/CreditNotes';
        req6.requestBody=Blob.valueOf(reqBody5);
        req6.httpMethod = 'POST';
        req6.addHeader('Content-Type', 'application/json');
        RestContext.request = req6;
        RestContext.response = res6;
        getDataIntegrationController.doPost();
        
    }*/
}