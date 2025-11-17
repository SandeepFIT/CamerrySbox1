/*
Created by - Abhinav Singh
Update by - Durga Prasad
Created Date - 20/11/2024
Last Modified - 06/02/2025
Comments - To maintin the user page
*/ 
import { LightningElement, track } from 'lwc';
import BAKERS_LOGO from '@salesforce/resourceUrl/CamerryLogo';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import FORM_FACTOR from '@salesforce/client/formFactor';
//import getLibraryFiles from '@salesforce/apex/commonController.getLibraryFiles';

/* Apex class calling */
import USER_RECORDS from '@salesforce/apex/userGuide.isAdminUser';
import ACTIVATE_DEACTIVATE from '@salesforce/apex/userGuide.isActivateDeactivate';
import RESET_PASS from '@salesforce/apex/userGuide.resetPasswords';

/*Datatable column*/

const actions = [
    { label: 'Edit Details', name: 'sedit_details' },
]; 

const columns = [

    {
		label: 'Name', fieldName: 'linkRecord', type: 'url',sortable: true,
		typeAttributes: {
			label: { fieldName: 'Name' },
			target: '_blank',
			tooltip: { fieldName: 'Name' }
		}
	},
    {
		label: 'RSM/ZSM', fieldName: 'Exp', type: 'url',sortable: true,
		typeAttributes: {
			label: { fieldName: 'RSM_ZSM_Name__c' },
			target: '_blank',
			tooltip: { fieldName: 'RSM_ZSM_Name__c' }
		}
	},
    { label: 'Employee Code', fieldName: 'Employee_Code__c', type: 'text',sortable: false,},
    { label: 'Email Id', fieldName: 'Email' ,type: 'email',sortable: true, },
    { label: 'Mobile no.', fieldName: 'MobilePhone', type: 'phone',sortable: true,},
    { label: 'Profile', fieldName: 'ProfileName__c' ,sortable: true,},
    {label: 'State', fieldName: 'State__c',sortable: true,},  
   
];

export default class UserGuide extends NavigationMixin(LightningElement) {
    
    logo = BAKERS_LOGO; //Static resource
    @track columns; //= columns;
    //Device
    isDesktop = false; isPhone = false;

    //User data
    isAdmin = false; activeUsers = []; deactiveUsers = []; allUserList = []; data = [];
    isHigherUser = false; isDetailsToShow = false;
    
    //Toggle button
    isToggled = true;  
    //toggle button enable or disable
    isActiveUsers  = true; isDeactiveUsers = true;
    //Licenses count
    totalLicenses = 0; usedLicenses = 0; pendingLicenses = 0;

    pageNumber = 0; searchUser='';
    saveUserIds = [];
    hideCheckBox = false;
    //actionButtonClass = 'action-button desktop'; 
    
    // Getter for dynamic class assignment for action buttons
    actionButtonClass; statsCardClass;
    
    //Sorting variables
    defaultSortDirection = 'asc';
    sortDirection = 'asc';
    sortedBy;
    isLoading=false;
 
    connectedCallback() {

        this.isDesktop = FORM_FACTOR === 'Large'? true : false;
        this.isPhone = FORM_FACTOR === 'Small'? true : false;
        if(FORM_FACTOR === 'Medium')
            this.isPhone = true;
        this.getUserDetails();
        this.disablePullToRefresh();
        this.actionButtonClass = this.isDesktop ? 'actions-section_Desktop' : 'actions-section_Phone';
        this.statsCardClass = this.isDesktop ? 'toggle-section_Dekstop' : 'toggle-section_Phone';
    }

     /*Disabling pull refresh*/
    disablePullToRefresh(){
        const disableRefresh = new CustomEvent("updateScrollSettings", {
            detail: { isPullToRefreshEnabled: false },
            bubbles: true,
            composed: true
        });
        this.dispatchEvent(disableRefresh);
    }

    getUserDetails(){
        this.isLoading = true;
        USER_RECORDS({
        })
        .then((result)=>{
            //console.log(result);
            //this.downloadURL = result.downloadURL;
            this.isAdmin = result.isAdmin;
            this.isHigherUser = result.isHigherProfile;
            if(result.isAdmin || result.isHigherProfile){
                this.settingDatas(result);
                this.isDetailsToShow = true;
            }
            if(result.isAdmin){
                this.columns = [
                    ...columns,
                    {
                        type: 'action',
                        typeAttributes: { rowActions: actions }
                    }
                ];
                this.hideCheckBox = false;
            }
            else if(result.isHigherProfile){
                this.columns = columns;
                this.hideCheckBox = true;
            }
            this.isLoading = false;
        })
        .catch((error)=>{
            this.isLoading = false;
            console.log(error);
        });
    }
    settingDatas(result){
        
        //Licenses 
        this.totalLicenses = result.totalLicenses != undefined ? result.totalLicenses : 0;
        this.usedLicenses = result.usedLicenses != undefined ? result.usedLicenses : 0;
        this.pendingLicenses = result.pendingLicenses != undefined ? result.pendingLicenses : 0;

        //users
        this.activeUsers = result.isActiveUsers;
        this.deactiveUsers = result.isDeactiveUsers;
        this.activeUsers = this.activeUsers.map(user => {
            user.linkRecord = '/' + user.Id;
            user.Exp = user.RSM_ZSM__r ? '/' + user.RSM_ZSM__r.Id : null;
            return user;
        });
        this.deactiveUsers = this.deactiveUsers.map(user => {
            user.linkRecord = '/' + user.Id;
            user.Exp = user.RSM_ZSM__r ? '/' + user.RSM_ZSM__r.Id : null;
            return user;
        });
       var userData =  this.isToggled ? this.activeUsers : this.deactiveUsers;
       this.addDataToTable(userData);
    }

    addDataToTable(data){
        this.data = [];
        let value = data.length > 10? 10 : data.length;
        for(let i=0 ; i < value ;i++){
            this.data.push(data[i]);
        }
        this.allUserList = data;
        this.pageNumber= value;
    }

    //Lazyloading datatable
    handleLoadMore(event){
      
        if((this.pageNumber+1) < this.allUserList.length){
            const { target } = event;
            target.isLoading = true;

            var newData =[];
            var fromPage = this.pageNumber;
            var toPage = this.pageNumber + 10;
            for(let i=fromPage ; i<toPage; i++ ){
                if(this.allUserList[i] != undefined){
                    newData.push(this.allUserList[i]);
                    this.pageNumber= i;
                }else{
                    break;
                }
            }
            this.data = [...this.data, ...newData];
            target.isLoading = false;
        }
    }
    settingIds(event){
        var selectedRows = event.detail.selectedRows;
        this.saveUserIds =  selectedRows;
        this.isActiveUsers = selectedRows.length !=0 ? false:true;
        this.isDeactiveUsers = selectedRows.length !=0 ? false : true;
        //alert(selectedRows);
    }

    //Searching users
    searchText(event){
        this.searchUser = event.target.value;
        //var userData = this.allUserList;
        var storeData = [];
        var userData =  this.isToggled ? this.activeUsers : this.deactiveUsers;
        for (let i = 0; i < userData.length; i++) {
            const user = userData[i];
            if ((user.Name && user.Name.toLowerCase().indexOf(this.searchUser.toLowerCase()) !== -1) ||
                 (user.RSM_ZSM_Name__c && user.RSM_ZSM_Name__c.toLowerCase().indexOf(this.searchUser.toLowerCase()) !== -1) ||
                (user.Employee_Code__c && user.Employee_Code__c.toLowerCase().indexOf(this.searchUser.toLowerCase()) !== -1) ||
                (user.Email && user.Email.toLowerCase().indexOf(this.searchUser.toLowerCase()) !== -1) ||
                (user.MobilePhone && user.MobilePhone.toLowerCase().indexOf(this.searchUser.toLowerCase()) !== -1) || 
				(user.State__c && user.State__c.toLowerCase().indexOf(this.searchUser.toLowerCase()) !== -1) ||
                (user.ProfileName__c && user.ProfileName__c.toLowerCase().indexOf(this.searchUser.toLowerCase()) !== -1)) {
                storeData.push(user);
            }
        }
        this.addDataToTable(storeData);
        
    }

    refreshUser(){
        this.searchUser = '';
        //this.isToggled = true;
        this.getUserDetails();
    }
    toggleButton(event){
        const isChecked = event.target.checked;
        this.isToggled = isChecked;
        this.data = [];
        this.searchUser = '';
        this.pageNumber= 10;
        // this.isActiveUsers = true;
        // this.isDeactiveUSers = true;
        if(isChecked){
            this.addDataToTable(this.activeUsers);    
        }else{
            this.addDataToTable(this.deactiveUsers);             
        }
    }

    //Generic toast msg
    showToast(variant, message) {
        const event = new ShowToastEvent({
            variant: variant,
            message: message
        });
        this.dispatchEvent(event);
    }
    handleDownloadGuide(){
        this.showToast('info','Feature coming soon');
    }
    navigateToRole(){
        window.open('/lightning/setup/Roles/home', '_blank');
    }
    navigateToUserNewPage(){
        const url = 'https://site-business-200--cambox.sandbox.my.salesforce-setup.com/lightning/setup/ManageUsers/page?address=%2F005%2Fe%3FretURL%3D%252F005%253FisUserEntityOverride%253D1%2526retURL%253D%25252Fsetup%25252Fhome%2526appLayout%253Dsetup%2526tour%253D%2526isdtp%253Dp1%2526sfdcIFrameOrigin%253Dhttps%25253A%25252F%25252Fsite-business-200--cambox.sandbox.my.salesforce-setup.com%2526sfdcIFrameHost%253Dweb%2526nonce%253Da46aa74734a0c7332cb2e9024b79503aef81465eb75f34964947e219b250287e%2526ltn_app_id%253D%2526clc%253D1%26isUserEntityOverride%3D1';
        window.open(url, '_blank');
    }
    deactivateUser(){
        this.settingUserActiveOrDeactive(false);
    }
    activateUser(){
        this.settingUserActiveOrDeactive(true);
    }
    settingUserActiveOrDeactive(changeStatus){
        var users = this.saveUserIds;
        var saveUSers = [];
        for(let i=0 ; i< users.length ; i++){
            saveUSers.push({
                'sobjectType':'User',
                'Id' : users[i].Id,
                'IsActive' : changeStatus
            });
        }
        this.ActivateOrDeactivateUsers(saveUSers);
    }

    ActivateOrDeactivateUsers(saveUSers){
        ACTIVATE_DEACTIVATE({
            userIds : saveUSers,
        }) 
        .then((result) =>{
            this.data = [];
            this.isDeactiveUsers = true;
            this.isActiveUsers = true;
            this.data = [...this.data, ...this.data];
            setTimeout(()=>{
                this.settingDatas(result);
            });
            //this.settingDatas(result);
           // this.getUserDetails();
        }) 
        .catch((error)=>{
            console.log(error);
            var message = error.body.pageErrors[0].statusCode;
            if(message == 'DEPENDENCY_EXISTS'){
                this.showToast('error','Field dependency with the selected user');
            }
            this.showToast('error',message);
        });
    }
    resetPasswords(){
        var userList = this.saveUserIds;
        var userIds = [];
        for(let i=0; i<userList.length ;i++){
            userIds.push({
                'sobjectType':'User',
                'Id' : userList[i].Id,
                'IsActive' : true
            });
        }
        RESET_PASS({
            userIds:userIds
        })
        .then(result =>{
            console.log(result);
            this.showToast('success','Password reset successfully');
        })
        .catch(error =>{
            console.log(error);
            this.showToast('error',error.body.message);
        })
    }
    handleRowAction(event){
        const actionName = event.detail.action.name;
        const rows = event.detail.row;
        const userId = rows.Id;
        if(actionName == 'sedit_details'){
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: userId,
                    actionName: 'edit'
                }
            });
        }
        else if(actionName == 'view_Details'){
            const setupUrl = `/lightning/setup/ManageUsers/home?page?address=%2F${userId}`;
            //const setupUrl = `/lightning/setup/ManageUsers/page?address=/005/${userId}`;
            window.open(setupUrl, '_blank');
        }
    }

    sortBy(field, reverse, primer) {
        const key = primer
            ? function (x) {
                  return primer(x[field]);
              }
            : function (x) {
                  return x[field];
              };

        return function (a, b) {
            a = key(a);
            b = key(b);
            return reverse * ((a > b) - (b > a));
        };
    }

    onHandleSort(event) {
        const { fieldName: sortedBy, sortDirection } = event.detail;
        const cloneData = [...this.data];

        cloneData.sort(this.sortBy(sortedBy, sortDirection === 'asc' ? 1 : -1));
        this.data = cloneData;
        this.sortDirection = sortDirection;
        this.sortedBy = sortedBy;
    }
}