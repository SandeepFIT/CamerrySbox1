import { LightningElement, track } from 'lwc';
import getUserDailyActivitySummary from '@salesforce/apex/DMSReportController.getUserDailyActivitySummary';
import getActiveUsers from '@salesforce/apex/DMSReportController.getAllActiveUsers';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class DmsReport extends LightningElement {
    @track userOptions = [];
    @track selectedUser;
    @track dateFrom;
    @track dateTo;
    @track reportData = [];
    @track isLoading = false;

    connectedCallback() {
        // Fetch users on load
        getActiveUsers()
            .then(result => {
                this.userOptions = result.map(u => ({
                    label: u.Name,
                    value: u.Id
                }));
            })
            .catch(error => {
                console.error(error);
            });
    }

    handleUserChange(event) {
        this.selectedUser = event.detail.value;
    }

    handleDateFromChange(event) {
        this.dateFrom = event.target.value;
    }

    handleDateToChange(event) {
        this.dateTo = event.target.value;
    }

    handleSearch() {
        if (!this.selectedUser) {
            this.showToast('Error', 'Please select a user', 'error');
            return;
        }

        this.isLoading = true;
        getUserDailyActivitySummary({
            userId: this.selectedUser,
            fromDate: this.dateFrom,
            toDate: this.dateTo
        })
            .then(result => {
                this.reportData = result;
                this.isLoading = false;
            })
            .catch(error => {
                this.isLoading = false;
                console.error(error);
                this.showToast('Error', 'Error fetching report', 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
