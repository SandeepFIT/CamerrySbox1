public class orderPDFRedirectController {
    public String recordId { get; set; }
    public String redirectUrl { get; set; }

    public orderPDFRedirectController() {
        // Get the record ID and redirect URL from URL parameters
        recordId = ApexPages.currentPage().getParameters().get('id');
        redirectUrl = ApexPages.currentPage().getParameters().get('redirectUrl');
    }
}