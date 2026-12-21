import { LightningElement, api } from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';



export default class Pk_OpenEmployeeRecord extends NavigationMixin(LightningElement) {
    @api employeeList;

    columns = [
        {label: 'Id', fieldName: 'Id'},
        {label: 'Employee Name', fieldName: 'Name', type: 'text'},
        {label: 'Employee #', fieldName: 'Employee_Number__c', type: 'text'},
        {label: 'Birth Date', fieldName: 'Birth_Date__c', type: 'date'},
        {label: 'Salary', fieldName: 'Salary__c', type: 'currency'},
    ];

    connectedCallback() {
        console.log('Employee List:', this.employeeList);
    }       

    /*
    handleClickEmployeePage()
    {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {                
                objectApiName: 'PK_Employee__c',
                actionName: 'create'
            }
        });
    }
    */
}